# GET /up — used by kamal-proxy to decide when a new container may receive
# traffic. Inherits from ActionController::Base, not ApplicationController,
# so authentication, locales and browser checks never get in the way.
class HealthController < ActionController::Base
  def show
    if HealthCheck.database_ok?
      render(
        json: {
          status: "ok"
        }
      )

      return
    end

    render(
      json: {
        status: "unavailable",
        database: false
      },
      status: :service_unavailable
    )
  end
end
