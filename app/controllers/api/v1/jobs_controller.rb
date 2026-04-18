module Api
  module V1
    class JobsController < ApplicationController

      # POST /api/v1/jobs
      def create
        app_ids = params[:app_ids]

        return render json: { error: 'app_ids must be an array' }, status: 400 unless app_ids.is_a?(Array)

        job_id = SecureRandom.uuid

        app_ids.each do |app_id|
          AnomalyDetectionWorker.perform_async(app_id, job_id)
          SentimentAnalysisWorker.perform_async(app_id, job_id)
          CompetitiveSummaryWorker.perform_async(app_id, job_id)
        end

        render json: { job_id: job_id, status: 'queued' }
      end

      # GET /api/v1/jobs/:id/status
      def status
        job_id = params[:id]

        redis = Redis.new

        queue_depth = {
          anomaly: redis.llen("queue:anomaly_detection"),
          sentiment: redis.llen("queue:sentiment_analysis"),
          competitive: redis.llen("queue:competitive_summary")
        }

        render json: {
          job_id: job_id,
          queue_depth: queue_depth
        }
      end

    end
  end
end
