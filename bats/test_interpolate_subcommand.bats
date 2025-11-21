# test/interpolate.bats
#!/usr/bin/env bats

load "bats-support/load"
load "bats-assert/load"

# --- Config & helpers --------------------------------------------------------

BIN="../bin/tempo"
TMP="ts.tmp"

setup() {
  rm -f "$TMP"
  touch "$TMP"
  [ -x "$BIN" ] || skip "binary $BIN not found or not executable"
}

teardown() {
  rm -f "$TMP"
}

# Write a time series quickly:
# mkts "2025-01-01T00:00:00" \
#      "0 10" "5 20" "10 15"
mkts() {
  : > "$TMP"
  printf "%s\n" "$1" >> "$TMP"
  shift
  for line in "$@"; do
    printf "%s\n" "$line" >> "$TMP"
  done
}

# Check there is no duplicated timestamp in $output
assert_no_duplicate_timestamps() {
  declare -A seen
  local ts
  for line in "${lines[@]}"; do
    ts="${line% *}"
    if [[ -n "${seen[$ts]}" ]]; then
      echo "duplicated timestamp: $ts"
      return 1
    fi
    seen[$ts]=1
  done
}

# --- Tests -------------------------------------------------------------------

@test "tempo interpolate prints nothing for an empty series" {
  mkts "2025-01-01T00:00:00"
  run "$BIN" interpolate < "$TMP"
  assert_success
  refute_output
}

@test "tempo interpolate prints nothing for a single observation" {
  mkts "2025-01-01T00:00:00" "0 123"
  run "$BIN" interpolate < "$TMP"
  assert_success
  refute_output
}

@test "tempo interpolate matches the specification example with truncation" {
  mkts "2025-09-01T09:00:00" \
       "0 10" "5 20" "10 15"
  run "$BIN" interpolate < "$TMP"
  assert_success

  assert_line --index 0  "2025-09-01T09:00:00 10"
  assert_line --index 1  "2025-09-01T09:00:01 12"
  assert_line --index 2  "2025-09-01T09:00:02 14"
  assert_line --index 3  "2025-09-01T09:00:03 16"
  assert_line --index 4  "2025-09-01T09:00:04 18"
  assert_line --index 5  "2025-09-01T09:00:05 20"
  assert_line --index 6  "2025-09-01T09:00:06 19"
  assert_line --index 7  "2025-09-01T09:00:07 18"
  assert_line --index 8  "2025-09-01T09:00:08 17"
  assert_line --index 9  "2025-09-01T09:00:09 16"
  assert_line --index 10 "2025-09-01T09:00:10 15"
  [ "${#lines[@]}" -eq 11 ]

  assert_no_duplicate_timestamps
}

@test "tempo interpolate handles an ascending slope from 100 to 200 over 10 seconds" {
  mkts "2025-01-01T00:00:00" "0 100" "10 200"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0  "2025-01-01T00:00:00 100"
  assert_line --index 5  "2025-01-01T00:00:05 150"
  assert_line --index 10 "2025-01-01T00:00:10 200"
  [ "${#lines[@]}" -eq 11 ]
  assert_no_duplicate_timestamps
}

@test "tempo interpolate handles a descending slope from 100 to 50 over 10 seconds" {
  mkts "2025-01-01T00:00:00" "0 100" "10 50"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0  "2025-01-01T00:00:00 100"
  assert_line --index 5  "2025-01-01T00:00:05 75"
  assert_line --index 10 "2025-01-01T00:00:10 50"
  assert_no_duplicate_timestamps
}

@test "tempo interpolate truncates fractional results toward zero" {
  mkts "2025-01-01T00:00:00" "0 10" "3 20"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0 "2025-01-01T00:00:00 10"
  assert_line --index 1 "2025-01-01T00:00:01 13"
  assert_line --index 2 "2025-01-01T00:00:02 16"
  assert_line --index 3 "2025-01-01T00:00:03 20"
}

@test "tempo interpolate preserves constant values for a zero slope" {
  mkts "2025-01-01T00:00:00" "0 100" "5 100"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0 "2025-01-01T00:00:00 100"
  assert_line --index 3 "2025-01-01T00:00:03 100"
  assert_line --index 5 "2025-01-01T00:00:05 100"
  [ "${#lines[@]}" -eq 6 ]
  assert_no_duplicate_timestamps
}

@test "tempo interpolate prints each observed second when observations are 1 second apart" {
  mkts "2025-01-01T00:00:00" "0 10" "1 20" "2 30"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0 "2025-01-01T00:00:00 10"
  assert_line --index 1 "2025-01-01T00:00:01 20"
  assert_line --index 2 "2025-01-01T00:00:02 30"
  [ "${#lines[@]}" -eq 3 ]
  assert_no_duplicate_timestamps
}

@test "tempo interpolate supports negative values" {
  mkts "2025-01-01T00:00:00" "0 -10" "5 -20"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0 "2025-01-01T00:00:00 -10"
  assert_line --index 2 "2025-01-01T00:00:02 -14"
  assert_line --index 5 "2025-01-01T00:00:05 -20"
  assert_no_duplicate_timestamps
}

@test "tempo interpolate crosses zero correctly from negative to positive" {
  mkts "2025-01-01T00:00:00" "0 -10" "10 10"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0  "2025-01-01T00:00:00 -10"
  assert_line --index 5  "2025-01-01T00:00:05 0"
  assert_line --index 10 "2025-01-01T00:00:10 10"
  assert_no_duplicate_timestamps
}

@test "tempo interpolate handles multiple segments without duplicating boundaries" {
  mkts "2025-01-01T00:00:00" \
       "0 0" "10 100" "20 100" "30 50"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0  "2025-01-01T00:00:00 0"
  assert_line --index 5  "2025-01-01T00:00:05 50"
  assert_line --index 10 "2025-01-01T00:00:10 100"
  assert_line --index 15 "2025-01-01T00:00:15 100"
  assert_line --index 20 "2025-01-01T00:00:20 100"
  assert_line --index 25 "2025-01-01T00:00:25 75"
  assert_line --index 30 "2025-01-01T00:00:30 50"
  [ "${#lines[@]}" -eq 31 ]
  assert_no_duplicate_timestamps
}

@test "tempo interpolate handles large gaps of 100 seconds" {
  mkts "2025-01-01T00:00:00" "0 0" "100 100"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0   "2025-01-01T00:00:00 0"
  assert_line --index 50  "2025-01-01T00:00:50 50"
  assert_line --index 100 "2025-01-01T00:01:40 100"
  [ "${#lines[@]}" -eq 101 ]
  assert_no_duplicate_timestamps
}

@test "tempo interpolate rolls over midnight correctly" {
  mkts "2025-12-31T23:59:55" "0 100" "5 150"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0 "2025-12-31T23:59:55 100"
  assert_line --index 5 "2026-01-01T00:00:00 150"
  assert_no_duplicate_timestamps
}

@test "tempo interpolate works with a non-zero starting offset" {
  mkts "2025-01-01T00:00:00" "10 100" "20 200"
  run "$BIN" interpolate < "$TMP"
  assert_success
  assert_line --index 0  "2025-01-01T00:00:10 100"
  assert_line --index 5  "2025-01-01T00:00:15 150"
  assert_line --index 10 "2025-01-01T00:00:20 200"
  [ "${#lines[@]}" -eq 11 ]
  assert_no_duplicate_timestamps
}

@test "tempo describe continues to work" {
  mkts "2025-01-01T00:00:00" "0 100" "10 200"
  run "$BIN" describe < "$TMP"
  assert_success
  assert_output --partial "Size: 2"
}

@test "tempo show continues to work" {
  mkts "2025-01-01T00:00:00" "0 100" "10 200"
  run "$BIN" show < "$TMP"
  assert_success
  assert_line --index 0 "2025-01-01T00:00:00 100"
  assert_line --index 1 "2025-01-01T00:00:10 200"
  [ "${#lines[@]}" -eq 2 ]
}
