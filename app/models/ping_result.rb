class PingResult < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :server_monitor, optional: true

  validates :target_url, presence: true

  attribute :status, :boolean, default: false
end
