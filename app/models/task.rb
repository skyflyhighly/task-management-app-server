class Task < ApplicationRecord
  # Validations
  validates :title, presence: true, length: { minimum: 1, maximum: 255 }
  validates :description, length: { maximum: 5000 }, allow_blank: true
  validates :completed, inclusion: { in: [ true, false ] }

  # Scopes
  scope :completed, -> { where(completed: true) }
  scope :pending, -> { where(completed: false) }
  scope :recent, -> { order(created_at: :desc) }

  # Instance methods
  def complete!
    update!(completed: true)
  end

  def pending!
    update!(completed: false)
  end

  def status
    completed? ? "completed" : "pending"
  end
end
