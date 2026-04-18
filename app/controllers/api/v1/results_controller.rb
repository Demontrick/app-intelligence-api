module Api
  module V1
    class ResultsController < ApplicationController

      # GET /api/v1/results/:app_id
      def show
        app_id = params[:id]

        result = AppResult.where(app_id: app_id).first

        if result.nil?
          return render json: { error: 'Result not found' }, status: 404
        end

        render json: {
          app_id: result.app_id,
          anomaly_insights: result.anomaly_insights,
          sentiment_insights: result.sentiment_insights,
          competitive_insights: result.competitive_insights
        }
      end

    end
  end
end
