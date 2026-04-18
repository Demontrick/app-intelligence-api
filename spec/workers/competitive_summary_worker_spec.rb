require "rails_helper"

RSpec.describe CompetitiveSummaryWorker, type: :worker do
  let(:app_id) { "test_app" }
  let(:job_id) { "job_123" }

  describe "CompetitiveSummaryWorker" do

    it "does not process duplicate jobs" do
      allow(JobLockService).to receive(:acquire).and_return(false)
      expect(ClaudeService).not_to receive(:analyze)

      described_class.new.perform(app_id, job_id)
    end

    it "processes job and saves result" do
      allow(JobLockService).to receive(:acquire).and_return(true)
      allow(ClaudeService).to receive(:analyze).and_return("test insight")

      result = instance_double(AppResult)

      expect(AppResult)
        .to receive(:find_or_create_by)
        .with(app_id: app_id)
        .and_return(result)

      expect(result).to receive(:competitive_summary=).with("test insight")
     expect(result).to receive(:status=).with("completed")
expect(result).to receive(:save!)

      described_class.new.perform(app_id, job_id)
    end

  end
end