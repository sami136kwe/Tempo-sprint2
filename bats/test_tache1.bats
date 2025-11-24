load "bats-support/load"
load "bats-assert/load"

@test "subcommand describe with 1 valide argument" {
  echo "2025-11-14T07:59:19" > test_input.txt
  echo "0 0" >> test_input.txt
  run ../bin/tempo describe < test_input.txt
  assert_success
  rm -f test_input.txt
}

@test "subcommand describe with 2 arguments (invalide)" {
  run ../bin/tempo describe extra
  assert_failure
  [ "$output" = "error: too many arguments to 'describe' subcommand" ]
}

@test "subcommand describe with more than 3 arguments (invalide)" {
  run ../bin/tempo describe arg1 arg2
  assert_failure
  [ "$output" = "error: too many arguments to 'describe' subcommand" ]
}

@test "subcommand help with 1 argument (valide)" {
  run ../bin/tempo help
  assert_success
}

@test "subcommand help with 2 arguments (invalide)" {
  run ../bin/tempo help extra
  assert_failure
  [ "$output" = "error: too many arguments to 'help' subcommand" ]
}

@test "subcommand help with more than 3 arguments (invalide)" {
  run ../bin/tempo help arg1 arg2
  assert_failure
  [ "$output" = "error: too many arguments to 'help' subcommand" ]
}

@test "subcommand show with 1 argument (valide)" {
  echo "2025-11-14T07:59:19" > test_input.txt
  echo "0 0" >> test_input.txt
  echo "60 200" >> test_input.txt
  
  run ../bin/tempo show < test_input.txt
  assert_success
  
  rm -f test_input.txt
}

@test "subcommand show with 2 arguments (invalide)" {
  run ../bin/tempo show extra
  assert_failure
  [ "$output" = "error: too many arguments to 'show' subcommand" ]
}

@test "subcommand show with more than 3 arguments (invalide)" {
  run ../bin/tempo show arg1 arg2 arg3
  assert_failure
  [ "$output" = "error: too many arguments to 'show' subcommand" ]
}

@test "test with no subcommands (invalide)" {
  run ../bin/tempo
  assert_failure
  [ "$output" = "error: subcommand is mandatory" ]
}

@test "test with an invalide subcommand (invalid)" {
  run ../bin/tempo invalid
  assert_failure
  [ "$output" = "error: unrecognized subcommand 'invalid'" ]
}
