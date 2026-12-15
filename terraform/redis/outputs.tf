# Values printed after apply, which other folders can read from this state.

# Private IP of Redis (used by cloudrun/)
output "host" {
  value = google_redis_instance.cache.host
}

# Port of Redis (used by cloudrun/)
output "port" {
  value = google_redis_instance.cache.port
}
