#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "timeseries.h"

// Constants
// ---------

#define HELP "Usage: tempo SUBCOMMAND\n\
Displays information about a timeseries.\n\
\n\
SUBCOMMAND is mandatory and must take one of the following values:\n\
  describe: describes the timeseries\n\
  help: shows this message\n\
  interpolate: interpolates values at an interbal of 1 second \n\
  show: list the observations of the timeseries\n\
\n\
A timeseries is a text stream that must satisfy the following syntax:\n\
\n\
  1. The first line must contain a valid reference datetime with format\n\
       YYYY-mm-DDTHH:MM:SS\n\
     where YYYY are the 4 digits for the year,\n\
           mm are the 2 digits for the month,\n\
           DD are the 2 digits for the day,\n\
           HH are the 2 digits for the hour,\n\
           MM are the 2 digits for the minutes and\n\
           SS are the 2 digits for the seconds\n\
  2. Each of the remaining line must contain an observation, given with the\n\
     format\n\
       OFFSET VALUE\n\
     where OFFSET is a positive integer indicating the number of seconds offset\n\
                  with respect to the reference datetime and\n\
           VALUE is an integer\n"

// Help functions
// --------------

/**
 * Runs the 'describe' subcommand
 */
void run_describe(void) {
  struct Timeseries timeseries;
  timeseries_initialize_from_stdin(&timeseries);
  timeseries_print_stats(&timeseries);
  timeseries_delete(&timeseries);
}

/**
 * Runs the 'show' subcommand
 */
void run_show(void) {
  struct Timeseries timeseries;
  timeseries_initialize_from_stdin(&timeseries);
  timeseries_print_observations(&timeseries);
  timeseries_delete(&timeseries);
}

/**
 * Runs the 'interpolate' subcommand
 */
void run_interpolate(int step_seconds) {
    struct Timeseries timeseries;
    timeseries_initialize_from_stdin(&timeseries);
    interpolate_subcommand(&timeseries,step_seconds);
    timeseries_delete(&timeseries);
}
/**
 * Reports that an unrecognized subcommand has been provided
 *
 * @param subcommand  The provided subcommand
 */
void report_unrecognized_subcommand(const char* subcommand) {
  fprintf(stderr, "error: unrecognized subcommand '%s'", subcommand);
  exit(1);
}

/**
 * Parses the interpolate command arguments and returns the step in seconds
 * 
 * @param argc  The number of arguments
 * @param argv  The arguments array
 * @return      The step in seconds
 */
int parse_interpolate_args(int argc, char *argv[]) {
    int step_seconds = 1;  
    if (argc >= 3 && (strcmp(argv[2], "-s") == 0 || strcmp(argv[2], "--step") == 0)) {
        if (argc >= 4) {
            step_seconds = interpolate_step_option(argv[3]);
            if (step_seconds < 0) {
                fprintf(stderr, "error: invalid step format '%s' (expected: N[smh], e.g. 5s, 10m, 2h)\n", argv[3]);
                exit(2);
            }
        }
    } else if (argc >= 3) {
        fprintf(stderr, "error: unrecognized option '%s'\n", argv[2]);
        exit(1);
    }
    return step_seconds;
}

// Main
// ----

/**
 * Main function
 *
 * @param argc  The number of parsed arguments
 * @param argv  The arguments
 * @return      0 if usage is normal, 1 otherwise
 */
int main(int argc, char *argv[]) {
  if (argc >= 2) {
    const char* subcommand = argv[1];
    if (strcmp(subcommand, "describe") == 0)
      run_describe();
    else if (strcmp(subcommand, "help") == 0)
      printf(HELP);
    else if (strcmp(subcommand, "interpolate") == 0){
        int step_seconds = parse_interpolate_args(argc, argv);
        run_interpolate(step_seconds);
        return 0;
    }else if (strcmp(subcommand, "show") == 0)
      run_show();
    else
      report_unrecognized_subcommand(subcommand);
    return 0;
  }
  fprintf(stderr, "error: subcommand is mandatory\n");
  return 1;
}
