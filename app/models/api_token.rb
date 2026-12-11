# A personal access token for the JSON API.
# The raw token is shown once, at creation; only its digest is stored.
class ApiToken < ApplicationRecord
  PREFIX = "listo_".freeze

  belongs_to :user

  normalizes :name, with: ->(name) { name.squish }
  validates :name, presence: true, length: { maximum: 50 }

  attr_reader :raw_token

  before_validation :generate_token, on: :create

  def self.digest(raw_token)
    OpenSSL::Digest::SHA256.hexdigest(raw_token.to_s)
  end

  # Returns the token's record, or nil. Looking up by digest means the
  # comparison happens in the database index, not character by character in Ruby.
  def self.authenticate(raw_token)
    return if raw_token.blank? || !raw_token.start_with?(PREFIX)

    find_by(token_digest: digest(raw_token))&.tap(&:record_use)
  end

  # Avoid one UPDATE per request: record usage at most once a minute.
  def record_use
    update_column(:last_used_at, Time.current) if last_used_at.nil? || last_used_at < 1.minute.ago
  end

  private

  def generate_token
    @raw_token = PREFIX + SecureRandom.base58(32)

    self.token_digest = self.class.digest(@raw_token)
  end
end
