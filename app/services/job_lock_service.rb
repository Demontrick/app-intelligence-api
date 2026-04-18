class JobLockService
  LOCK_EXPIRY = 86400 # 24 hours

  def self.acquire(app_id, worker_type)
    key = "lock:#{worker_type}:#{app_id}"
    redis = Redis.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379"))
    
    # SET NX = only set if not exists (idempotent — Sensor Tower's exact pain point)
    result = redis.set(key, 1, nx: true, ex: LOCK_EXPIRY)
    result == true
  end

  def self.release(app_id, worker_type)
    key = "lock:#{worker_type}:#{app_id}"
    redis = Redis.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379"))
    redis.del(key)
  end
end