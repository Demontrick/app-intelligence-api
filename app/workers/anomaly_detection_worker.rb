class AnomalyDetectionWorker
  include Sidekiq::Worker
  include Sidekiq::Throttled::Worker

  sidekiq_options queue: :critical, retry: 5

  sidekiq_throttle(concurrency: { limit: 10 })

  def perform(app_id, job_id)
    return unless JobLockService.acquire(app_id, "anomaly")

    prompt = <<~PROMPT
      You are a mobile app analytics engine.
      Analyze app ID: #{app_id}
      Detect anomalies in install or revenue patterns.
      Return: trend status, spike detection, risk level.
    PROMPT

    insight = ClaudeService.analyze(prompt)

    result = AppResult.find_or_initialize_by(app_id: app_id)
    result.anomaly = insight
    result.status = "completed"
    result.save!

  rescue => e
    Rails.logger.error("AnomalyDetectionWorker failed for #{app_id}: #{e.message}")
    raise
  ensure
    JobLockService.release(app_id, "anomaly")
  end
end