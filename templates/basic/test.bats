load lib/greeting.sh

@test "greeting" {
  run greeting
  [ "$status" -eq 0 ]
  [ "$output" = "Hello from sampleapp!" ]
}
