class Api::V1::JourneysController < ApplicationController
  before_action :require_auth!

  before_action :set_journey, only: [ :show, :update, :destroy ]

  def index
    render json: @user.journeys.not_soft_deleted.as_json(
      include: [ parts: { only: [ :line, :station ] } ],
      only: [ :timestamp, :uuid, :description ]
    )
  end

  def create
    @journey = Journey.new(journey_params)
    if @journey.save
      render json: {}, status: :created
    else
      render json: @journey.errors.full_messages, status: :unprocessable_entity
    end
  end

  def show
    render json: @journey.as_json(
      include: [ parts: { only: [ :line, :station ] } ],
      only: [ :timestamp, :uuid, :description ]
    )
  end

  def update
    if @journey.update(journey_params)
      render json: {}, status: :accepted
    else
      render json: @journey.errors.full_messages, status: :unprocessable_entity
    end
  end

  def destroy
    if @journey.soft_delete
      head :no_content
    else
      render json: @journey.errors.full_messages, status: :unprocessable_entity
    end
  end

  def sync
    ActiveRecord::Base.transaction do
      sync_params[:deleted_uuids].each do |uuid|
        next if uuid.blank?
        @user.journeys.find_by(uuid: uuid)&.soft_delete!
      end

      sync_params[:journeys].each do |journey|
        next if journey.blank?

        existing = @user.journeys.find_by(uuid: journey[:uuid])
        attrs = journey.to_h
        # Remove the part attributes from the journey so they can be conditionally added back if they've changed
        # If we don't remove them, Rails will add them again when calling existing.update
        incoming_parts = attrs.delete(:parts_attributes)

        if existing
          current_parts = existing.parts.order(:id).pluck(:line, :station)
          new_parts = incoming_parts.map { |part| [ part[:line], part[:station] ] }

          # If the journey parts have changed, replace the existing ones with the incoming ones
          if current_parts != new_parts
            existing.parts.destroy_all
            attrs[:parts_attributes] = incoming_parts
          end

          existing.update!(attrs)
        else
          attrs[:parts_attributes] = incoming_parts
          @user.journeys.create!(attrs)
        end
      end
    end

    render json: @user.journeys.not_soft_deleted.as_json(
      include: [ parts: { only: [ :line, :station ] } ],
      only: [ :timestamp, :uuid, :description ]
    )
  end

  private

  def journey_params
    params.expect(journey: [ :timestamp, :uuid, :description, parts_attributes: [ [ :line, :station ] ] ])
  end

  def sync_params
    deleted_uuids, journeys = params.expect(deleted_uuids: [], journeys: [ [ :timestamp, :uuid, :description, parts_attributes: [ [ :line, :station ] ] ] ])

    { deleted_uuids:, journeys: }
  end

  def set_journey
    @journey = Journey.find_by(uuid: params[:id])
  end
end
