class CompetitiveSummaryWorker
  include Sidekiq::Worker
  include Sidekiq::Throttled::Worker

  sidekiq_options queue: :bulk, retry: 5

  sidekiq_throttle(
    concurrency: { limit: 10 }
  )

  def perform(app_id, job_id)
    unless JobLockService.acquire(app_id, "competitive")
      Rails.logger.info("Skipping duplicate competitive job for #{app_id}")
      return
    end

    prompt = <<~PROMPT
      You are a mobile app competitive intelligence engine.
      Analyze app ID: #{app_id}
      Provide: market position, top 3 competitors, key differentiators.
      Be concise. 3 bullet points max.
    PROMPT

    insight = ClaudeService.analyze(prompt)

    AppResult.find_or_create_by(app_id: app_id).tap do |result|
      result.competitive_summary = insight
      result.status = "completed"
      result.save!
    end

  rescue => e
    Rails.logger.error("CompetitiveSummaryWorker failed for #{app_id}: #{e.message}")
    raise
  ensure
    JobLockService.release(app_id, "competitive")
  end
end