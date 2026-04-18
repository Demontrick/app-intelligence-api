class ClaudeService
  CLAUDE_API_URL = "https://api.anthropic.com/v1/messages"
  MODEL = "claude-sonnet-4-20250514"

  def self.analyze(prompt)
    conn = Faraday.new(url: CLAUDE_API_URL) do |f|
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
    end

    response = conn.post do |req|
      req.headers["x-api-key"] = ENV.fetch("ANTHROPIC_API_KEY")
      req.headers["anthropic-version"] = "2023-06-01"
      req.headers["content-type"] = "application/json"
      req.body = {
        model: MODEL,
        max_tokens: 300,
        messages: [
          { role: "user", content: prompt }
        ]
      }
    end

    response.body.dig("content", 0, "text") || "No insight generated"
  rescue => e
    Rails.logger.error("Claude API error: #{e.message}")
    "Analysis unavailable"
  end
end