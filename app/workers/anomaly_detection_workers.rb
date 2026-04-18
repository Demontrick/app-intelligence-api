class AnomalyDetectionWorker
  include Sidekiq::Worker
  include Sidekiq::Throttled::Worker

  sidekiq_options queue: :critical, retry: 5

  sidekiq_throttle(
    concurrency: { limit: 10 }
  )

  def perform(app_id, job_id)
    # Idempotency lock — solves Sensor Tower's documented pain point
    unless JobLockService.acquire(app_id, "anomaly")
      Rails.logger.info("Skipping duplicate anomaly job for #{app_id}")
      return
    end

    prompt = <<~PROMPT
      You are a mobile app analytics engine.
      Analyze app ID: #{app_id}
      Detect any anomalies in install or revenue patterns.
      Be concise. Return: trend status, spike detection, risk level.
    PROMPT

    insight = ClaudeService.analyze(prompt)

    AppResult.find_or_create_by(app_id: app_id).tap do |result|
      result.anomaly = insight
      result.status = "processing"
      result.save!
    end

  rescue => e
    Rails.logger.error("AnomalyDetectionWorker failed for #{app_id}: #{e.message}")
    raise # triggers Sidekiq retry with backoff
  ensure
    JobLockService.release(app_id, "anomaly")
  end
end