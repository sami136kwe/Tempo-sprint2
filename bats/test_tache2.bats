#!/usr/bin/env bats

load "bats-support/load"
load "bats-assert/load"

@test "time series with 5 observations" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 100" >> test.txt
    echo "10 200" >> test.txt
    echo "20 300" >> test.txt
    echo "30 400" >> test.txt
    echo "40 500" >> test.txt
    
    run ../bin/tempo describe < test.txt
    
    assert_success
    assert_output --partial "Size: 5"
    rm -f test.txt
}

@test "time series with 10 observations = capacity" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 100" >> test.txt
    echo "1 101" >> test.txt
    echo "2 102" >> test.txt
    echo "3 103" >> test.txt
    echo "4 104" >> test.txt
    echo "5 105" >> test.txt
    echo "6 106" >> test.txt
    echo "7 107" >> test.txt
    echo "8 108" >> test.txt
    echo "9 109" >> test.txt
    
    run ../bin/tempo describe < test.txt
    
    assert_success
    assert_output --partial "Size: 10"
    rm -f test.txt
}

@test "time serie test first realloc with 15 observations > capicity" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 100" >> test.txt
    echo "1 101" >> test.txt
    echo "2 102" >> test.txt
    echo "3 103" >> test.txt
    echo "4 104" >> test.txt
    echo "5 105" >> test.txt
    echo "6 106" >> test.txt
    echo "7 107" >> test.txt
    echo "8 108" >> test.txt
    echo "9 109" >> test.txt
    echo "10 110" >> test.txt
    echo "11 111" >> test.txt
    echo "12 112" >> test.txt
    echo "13 113" >> test.txt
    echo "14 114" >> test.txt
    
    run ../bin/tempo describe < test.txt
    
    assert_success
    assert_output --partial "Size: 15"
    rm -f test.txt
}

@test "time serie test multiple reallocs with 25 observations > capacity * 2" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 100" >> test.txt
    echo "1 101" >> test.txt
    echo "2 102" >> test.txt
    echo "3 103" >> test.txt
    echo "4 104" >> test.txt
    echo "5 105" >> test.txt
    echo "6 106" >> test.txt
    echo "7 107" >> test.txt
    echo "8 108" >> test.txt
    echo "9 109" >> test.txt
    echo "10 110" >> test.txt
    echo "11 111" >> test.txt
    echo "12 112" >> test.txt
    echo "13 113" >> test.txt
    echo "14 114" >> test.txt
    echo "15 115" >> test.txt
    echo "16 116" >> test.txt
    echo "17 117" >> test.txt
    echo "18 118" >> test.txt
    echo "19 119" >> test.txt
    echo "20 120" >> test.txt
    echo "21 121" >> test.txt
    echo "22 122" >> test.txt
    echo "23 123" >> test.txt
    echo "24 124" >> test.txt
    
    run ../bin/tempo describe < test.txt
    
    assert_success
    assert_output --partial "Size: 25"
    rm -f test.txt
}

@test "time serie test descending insertion with 12 observations" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "11 111" >> test.txt
    echo "10 110" >> test.txt
    echo "9 109" >> test.txt
    echo "8 108" >> test.txt
    echo "7 107" >> test.txt
    echo "6 106" >> test.txt
    echo "5 105" >> test.txt
    echo "4 104" >> test.txt
    echo "3 103" >> test.txt
    echo "2 102" >> test.txt
    echo "1 101" >> test.txt
    echo "0 100" >> test.txt
    
    run ../bin/tempo describe < test.txt
    
    assert_success
    assert_output --partial "Size: 12"
    rm -f test.txt
}

@test "time serie test when timestamps in random order insertion with 10 observations" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "50 100" >> test.txt
    echo "10 200" >> test.txt
    echo "30 300" >> test.txt
    echo "70 400" >> test.txt
    echo "20 500" >> test.txt
    echo "60 600" >> test.txt
    echo "40 700" >> test.txt
    echo "80 800" >> test.txt
    echo "0 900" >> test.txt
    echo "90 1000" >> test.txt
    
    run ../bin/tempo describe < test.txt
    
    assert_success
    assert_output --partial "Size: 10"
    rm -f test.txt
}

@test "time serie if the offset is replaced not added after realloc on Duplicate values" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 100" >> test.txt
    echo "1 101" >> test.txt
    echo "2 102" >> test.txt
    echo "3 103" >> test.txt
    echo "4 104" >> test.txt
    echo "5 105" >> test.txt
    echo "6 106" >> test.txt
    echo "7 107" >> test.txt
    echo "8 108" >> test.txt
    echo "9 109" >> test.txt
    echo "10 110" >> test.txt
    echo "5 999" >> test.txt
    
    run ../bin/tempo describe < test.txt
    
    assert_success
    assert_output --partial "Size: 11"
    rm -f test.txt
}

@test "time serie with an empty time series" {
    echo "2025-01-01T00:00:00" > test.txt
    
    run ../bin/tempo describe < test.txt
    
    assert_success
    assert_output --partial "Size: 0"
    rm -f test.txt
}

@test "time series test show command after realloc with 12 observations" {
    echo "2025-01-01T00:00:00" > test.txt
    echo "0 0" >> test.txt
    echo "1 1" >> test.txt
    echo "2 2" >> test.txt
    echo "3 3" >> test.txt
    echo "4 4" >> test.txt
    echo "5 5" >> test.txt
    echo "6 6" >> test.txt
    echo "7 7" >> test.txt
    echo "8 8" >> test.txt
    echo "9 9" >> test.txt
    echo "10 10" >> test.txt
    echo "11 11" >> test.txt
    
    run ../bin/tempo show < test.txt
    
    assert_success
    assert_line --index 0 "2025-01-01T00:00:00 0"
    assert_line --index 11 "2025-01-01T00:00:11 11"
    rm -f test.txt
}

@test "check no memory leaks valgrind with 15 observations" {
    echo "2024-01-01T00:00:00" > test.txt
    echo "0 100" >> test.txt
    echo "1 101" >> test.txt
    echo "2 102" >> test.txt
    echo "3 103" >> test.txt
    echo "4 104" >> test.txt
    echo "5 105" >> test.txt
    echo "6 106" >> test.txt
    echo "7 107" >> test.txt
    echo "8 108" >> test.txt
    echo "9 109" >> test.txt
    echo "10 110" >> test.txt
    echo "11 111" >> test.txt
    echo "12 112" >> test.txt
    echo "13 113" >> test.txt
    echo "14 114" >> test.txt

    run valgrind --leak-check=yes ../bin/tempo describe < test.txt

    assert_success
    rm -f test.txt
}

@test "check no memory leaks valgrind with 50 observations" {
    echo "2024-01-01T00:00:00" > test.txt
    echo "0 100" >> test.txt
    echo "1 101" >> test.txt
    echo "2 102" >> test.txt
    echo "3 103" >> test.txt
    echo "4 104" >> test.txt
    echo "5 105" >> test.txt
    echo "6 106" >> test.txt
    echo "7 107" >> test.txt
    echo "8 108" >> test.txt
    echo "9 109" >> test.txt
    echo "10 110" >> test.txt
    echo "11 111" >> test.txt
    echo "12 112" >> test.txt
    echo "13 113" >> test.txt
    echo "14 114" >> test.txt
    echo "15 115" >> test.txt
    echo "16 116" >> test.txt
    echo "17 117" >> test.txt
    echo "18 118" >> test.txt
    echo "19 119" >> test.txt
    echo "20 120" >> test.txt
    echo "21 121" >> test.txt
    echo "22 122" >> test.txt
    echo "23 123" >> test.txt
    echo "24 124" >> test.txt
    echo "25 125" >> test.txt
    echo "26 126" >> test.txt
    echo "27 127" >> test.txt
    echo "28 128" >> test.txt
    echo "29 129" >> test.txt
    echo "30 130" >> test.txt
    echo "31 131" >> test.txt
    echo "32 132" >> test.txt
    echo "33 133" >> test.txt
    echo "34 134" >> test.txt
    echo "35 135" >> test.txt
    echo "36 136" >> test.txt
    echo "37 137" >> test.txt
    echo "38 138" >> test.txt
    echo "39 139" >> test.txt
    echo "40 140" >> test.txt
    echo "41 141" >> test.txt
    echo "42 142" >> test.txt
    echo "43 143" >> test.txt
    echo "44 144" >> test.txt
    echo "45 145" >> test.txt
    echo "46 146" >> test.txt
    echo "47 147" >> test.txt
    echo "48 148" >> test.txt
    echo "49 149" >> test.txt

    run valgrind --leak-check=yes ../bin/tempo describe < test.txt

    assert_success
    rm -f test.txt
}

