class Api::V1::ConfigController < ApplicationController
  def index
    render json: {
      auth: {
        audience: Rails.application.config.stationary_sync[:auth][:audience],
        issuer: Rails.application.config.stationary_sync[:auth][:issuer]
      }
    }
  end
end
