class RootController < ApplicationController
  skip_before_action :require_auth!

  def index
    name = <<~'EOF'
 ____  _        _   _                                ____
/ ___|| |_ __ _| |_(_) ___  _ __   __ _ _ __ _   _  / ___| _   _ _ __   ___
\___ \| __/ _` | __| |/ _ \| '_ \ / _` | '__| | | | \___ \| | | | '_ \ / __|
 ___) | || (_| | |_| | (_) | | | | (_| | |  | |_| |  ___) | |_| | | | | (__
|____/ \__\__,_|\__|_|\___/|_| |_|\__,_|_|   \__, | |____/ \__, |_| |_|\___|
                                             |___/         |___/
    EOF

    render plain: <<~"EOF"
      #{name}

      Stationary Sync lets you backup and sync your Stationary data between devices.
      https://github.com/TangledWiresOfficial/stationary-sync

      Version: #{StationarySync::VERSION} (#{StationarySync::GIT_HASH})
    EOF
  end
end
