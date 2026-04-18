class AppResult
  include Mongoid::Document
  include Mongoid::Timestamps

  # Fields
  field :app_id, type: String

  field :anomaly, type: String
  field :sentiment, type: String
  field :competitive_summary, type: String

  field :status, type: String, default: "pending"

  # Indexes
  index({ app_id: 1 }, { unique: true })
end