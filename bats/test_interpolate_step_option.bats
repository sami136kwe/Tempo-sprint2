#!/usr/bin/env bats

load "bats-support/load"
load "bats-assert/load"

@test "interpolate -s 2s uses a 2-second step (example from specification)" {
    echo "2025-09-01T09:00:00" > test.txt
    echo "0 10" >> test.txt
    echo "5 20" >> test.txt
    echo "10 15" >> test.txt

    run ../bin/tempo interpolate -s 2s < test.txt

    assert_success
    assert_line --index 0 "2025-09-01T09:00:00 10"
    assert_line --index 1 "2025-09-01T09:00:02 14"
    assert_line --index 2 "2025-09-01T09:00:04 18"
    assert_line --index 3 "2025-09-01T09:00:06 19"
    assert_line --index 4 "2025-09-01T09:00:08 17"
    assert_line --index 5 "2025-09-01T09:00:10 15"

    rm -f test.txt
}

@test "interpolate --step 2s gives the same result as -s 2s" {
    echo "2025-09-01T09:00:00" > test.txt
    echo "0 10" >> test.txt
    echo "5 20" >> test.txt
    echo "10 15" >> test.txt

    run ../bin/tempo interpolate --step 2s < test.txt

    assert_success
    assert_line --index 0 "2025-09-01T09:00:00 10"
    assert_line --index 1 "2025-09-01T09:00:02 14"
    assert_line --index 2 "2025-09-01T09:00:04 18"
    assert_line --index 3 "2025-09-01T09:00:06 19"
    assert_line --index 4 "2025-09-01T09:00:08 17"
    assert_line --index 5 "2025-09-01T09:00:10 15"

    rm -f test.txt
}

@test "interpolate -s 1s gives the same result as the default step" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 10" >> test.txt
    echo "3 20" >> test.txt

    run ../bin/tempo interpolate -s 1s < test.txt

    assert_success
    assert_line --index 0 "2025-01-01T00:00:00 10"
    assert_line --index 1 "2025-01-01T00:00:01 13"
    assert_line --index 2 "2025-01-01T00:00:02 16"
    assert_line --index 3 "2025-01-01T00:00:03 20"

    rm -f test.txt
}

@test "interpolate -s abc (invalid step) displays an error" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 10" >> test.txt
    echo "10 20" >> test.txt

    run ../bin/tempo interpolate -s abc < test.txt

    [ "$status" -eq 2 ]
    assert_line --partial "error: invalid step format"

    rm -f test.txt
}

@test "interpolate with unknown option -x displays an error" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 10" >> test.txt
    echo "10 20" >> test.txt

    run ../bin/tempo interpolate -x 2s < test.txt

    [ "$status" -eq 1 ]
    assert_line --partial "error: unrecognized option"

    rm -f test.txt
}

@test "interpolate -s 10m uses a step in minutes" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 0" >> test.txt
    echo "1800 90" >> test.txt  # 1800 s = 30 minutes

    run ../bin/tempo interpolate -s 10m < test.txt

    assert_success
    assert_line --index 0 "2025-01-01T00:00:00 0"
    assert_line --index 1 "2025-01-01T00:10:00 30"
    assert_line --index 2 "2025-01-01T00:20:00 60"
    assert_line --index 3 "2025-01-01T00:30:00 90"

    rm -f test.txt
}

@test "interpolate -s 1h uses a step in hours" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 0" >> test.txt
    echo "7200 20" >> test.txt  # 7200 s = 2 hours

    run ../bin/tempo interpolate -s 1h < test.txt

    assert_success
    assert_line --index 0 "2025-01-01T00:00:00 0"
    assert_line --index 1 "2025-01-01T01:00:00 10"
    assert_line --index 2 "2025-01-01T02:00:00 20"

    rm -f test.txt
}

@test "interpolate -s 5s with offsets 0 7 20 (non-aligned step)" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 0" >> test.txt
    echo "7 70" >> test.txt
    echo "20 200" >> test.txt

    run ../bin/tempo interpolate -s 5s < test.txt

    assert_success
    # Step pattern: 0, 5, 10, 15, 20
    assert_line --index 0 "2025-01-01T00:00:00 0"
    assert_line --index 1 "2025-01-01T00:00:05 50"
    assert_line --index 2 "2025-01-01T00:00:10 100"
    assert_line --index 3 "2025-01-01T00:00:15 150"
    assert_line --index 4 "2025-01-01T00:00:20 200"

    rm -f test.txt
}

@test "interpolate -s 5s with a first offset at 10" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "10 100" >> test.txt
    echo "20 200" >> test.txt

    run ../bin/tempo interpolate -s 5s < test.txt

    assert_success
    # Step pattern starts at first observation: 10, 15, 20
    assert_line --index 0 "2025-01-01T00:00:10 100"
    assert_line --index 1 "2025-01-01T00:00:15 150"
    assert_line --index 2 "2025-01-01T00:00:20 200"

    rm -f test.txt
}

@test "interpolation with '-s' without value keeps the default step (1 second)" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 10" >> test.txt
    echo "3 20" >> test.txt

    run ../bin/tempo interpolate -s < test.txt

    assert_success
    assert_line --index 0 "2025-01-01T00:00:00 10"
    assert_line --index 1 "2025-01-01T00:00:01 13"
    assert_line --index 2 "2025-01-01T00:00:02 16"
    assert_line --index 3 "2025-01-01T00:00:03 20"

    rm -f test.txt
}

@test "interpolate -s 0s (null step) should give an error" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 10" >> test.txt
    echo "10 20" >> test.txt

    run ../bin/tempo interpolate -s 0s < test.txt

    [ "$status" -eq 2 ]
    assert_line --partial "error: invalid step format"

    rm -f test.txt
}

@test "interpolate -s -5s (negative step) should give an error" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 10" >> test.txt
    echo "10 20" >> test.txt

    run ../bin/tempo interpolate -s -5s < test.txt

    [ "$status" -eq 2 ]
    assert_line --partial "error: invalid step format"

    rm -f test.txt
}

@test "interpolate -s 5s with an empty series should display nothing" {
    echo "2025-01-01T00:00:00" > test.txt

    run ../bin/tempo interpolate -s 5s < test.txt

    assert_success
    [ -z "$output" ]

    rm -f test.txt
}