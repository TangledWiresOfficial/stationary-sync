require "net/http"

module Utils
  module Auth
    # This will only work in tests
    mattr_accessor :test_data, instance_accessor: false

    def self.decode_token(token)
      return test_data if test_data && Rails.env.test?

      decoded = JWT.decode(
        token,
        nil,
        true,

        algorithm: "RS256",
        jwks: fetch_keys,

        verify_iss: true,
        iss: Rails.application.config.stationary_sync[:auth][:issuer],

        verify_aud: true,
        aud: Rails.application.config.stationary_sync[:auth][:audience],

        verify_expiration: true
      )

      decoded.first
    rescue JWT::VerificationError => e # This can happen if the signing keys have changed
      puts e
      puts "Refreshing JWKS"
      Rails.cache.delete("jwks")
      nil
    rescue => e
      puts e
      nil
    end

    private

    def self.fetch_keys
      Rails.cache.fetch("jwks", expires_in: 2.hours) do
        openid_config = JSON.parse(Net::HTTP.get(URI(Rails.application.config.stationary_sync[:auth][:issuer] + "/.well-known/openid-configuration")), symbolize_names: true)
        JSON.parse(Net::HTTP.get(URI(openid_config[:jwks_uri])), symbolize_names: true)
      end
    end
  end
end
