class SentimentAnalysisWorker
  include Sidekiq::Worker
  include Sidekiq::Throttled::Worker

  sidekiq_options queue: :default, retry: 5

  sidekiq_throttle(
    concurrency: { limit: 10 }
  )

  def perform(app_id, job_id)
    unless JobLockService.acquire(app_id, "sentiment")
      Rails.logger.info("Skipping duplicate sentiment job for #{app_id}")
      return
    end

    prompt = <<~PROMPT
      You are a mobile app review analyst.
      Analyze user sentiment for app ID: #{app_id}
      Summarize: overall sentiment, top complaints, top praise.
      Be concise. 3 bullet points max.
    PROMPT

    insight = ClaudeService.analyze(prompt)

    AppResult.find_or_create_by(app_id: app_id).tap do |result|
      result.sentiment = insight
      result.status = "processing"
      result.save!
    end

  rescue => e
    Rails.logger.error("SentimentAnalysisWorker failed for #{app_id}: #{e.message}")
    raise
  ensure
    JobLockService.release(app_id, "sentiment")
  end
end