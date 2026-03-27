class ServerMonitor < ApplicationRecord
  belongs_to :user
  has_many :ping_results, dependent: :nullify, foreign_key: :server_monitor_id

  validates :target_url, presence: true
  validates :target_url, uniqueness: { scope: :user_id }
  validates :interval_seconds, numericality: { only_integer: true, greater_than: 0 }

  scope :active, -> { where(active: true) }
  scope :inactive, -> { where(active: false) }

  def start!
    update!(active: true)
    MonitorPingJob.perform_later(self)
  end

  def stop!
    update!(active: false)
  end
end
