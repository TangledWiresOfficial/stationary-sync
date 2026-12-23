module StationarySync
  module Config
    def self.load
      from_file = load_from_file
      from_env = load_from_env

      from_file.deep_merge(from_env) do |_, old, new|
        new || old
      end
    end

    def self.load_from_file
      if Rails.root.join("config/stationary_sync.yml").file?
        Rails.application.config_for(:stationary_sync)
      else
        {}
      end
    end

    def self.load_from_env
      {
        auth: {
          audience: ENV["STATIONARY_SYNC_AUTH_AUDIENCE"],
          issuer: ENV["STATIONARY_SYNC_AUTH_ISSUER"]
        },
        trusted_proxies: ENV["STATIONARY_SYNC_TRUSTED_PROXIES"]&.split(",")
      }
    end
  end
end
