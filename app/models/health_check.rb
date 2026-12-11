# What /up checks before answering "healthy". Keep it fast and dependency-free:
# Kamal calls it every second during a deploy, and load balancers poll it.
class HealthCheck
  def self.database_ok?
    ActiveRecord::Base.connection.select_value("SELECT 1") == 1
  rescue StandardError
    false
  end
end
