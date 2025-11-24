#ifndef TIMESERIES_H
#define TIMESERIES_H

#include "datetime.h"

// Constants
// ---------

// The maximum size of a timeseries
#define MAX_SIZE 1000

// Types
// -----

// A timeseries
struct Timeseries {
  // The start datetime of the timeseries
  struct Datetime start_datetime;
  // The last datetime of the timeseries
  struct Datetime last_datetime;
  // The size of the timeseries
  unsigned int size;
  // The offsets of the observations
  int offsets[MAX_SIZE];
  // The observed values
  int values[MAX_SIZE];
};

// Functions
// ---------

/**
 * Initializes an empty timeseries
 */
void timeseries_initialize_from_stdin(struct Timeseries* timeseries);

/**
 * Deletes a timeseries
 *
 * @param timeseries  The timeseries to delete
 */
void timeseries_delete(struct Timeseries* timeseries);

/**
 * Returns the minimum value of the timeseries
 *
 * Note: If the timeseries is empty, returns INT_MAX.
 *
 * @param timeseries  The queried timeseries
 * @return            The minimum value
 */
int timeseries_min_value(const struct Timeseries* timeseries);

/**
 * Returns the maximum value of the timeseries
 *
 * Note: If the timeseries is empty, returns INT_MIN.
 *
 * @param timeseries  The queried timeseries
 * @return            The maximum value
 */
int timeseries_max_value(const struct Timeseries* timeseries);

/**
 * Returns the duration in seconds of the timeseries
 *
 * Note: If the timeseries is empty, returns 0.
 *
 * @param timeseries  The queried timeseries
 * @return            The duration
 */
unsigned int timeseries_duration(const struct Timeseries* timeseries);

/**
 * Returns the amplitude of the timeseries
 *
 * Note: If the timeseries is empty, returns 0.
 *
 * @param timeseries  The queried timeseries
 * @return            The amplitude
 */
unsigned int timeseries_amplitude(const struct Timeseries* timeseries);

/**
 * Prints the statistics of a timeseries to stdout
 *
 * @param timeseries  The timeseries to print
 */
void timeseries_print_stats(const struct Timeseries* timeseries);

/**
 * Prints the observations of a timeseries to stdout
 *
 * @param timeseries  The timeseries to print
 */
void timeseries_print_observations(const struct Timeseries* timeseries);


/**
 * Interpolates and prints a timeseries with 1-second intervals
 *The interpolation formula is:
 *   y = (y0 * (x1 - x) + y1 * (x - x0)) / (x1 - x0)
 * where:
 *   - x0 and x1 are consecutive offsets
 *   - y0 and y1 are their corresponding values
 *   - x is each second between x0 and x1 (inclusive)
 *
 * @param timeseries  The timeseries to interpolate
 * @param step_seconds  The step size in seconds
 */
void interpolate_subcommand(const struct Timeseries* timeseries, int step_seconds);

/**
 * Converts a time step string to seconds
 * 
 * The expected format is a positive integer followed by a single character unit:
 *   - 's' for seconds ("30s")
 *   - 'm' for minutes ("2m" = 120 seconds)
 *   - 'h' for hours   ("1h" = 3600 seconds)
 *
 * If the format is invalid or the number is not positive, returns -1.
 *
 * @param step_str  The step string (format: "5s", "10m", "2h")
 * @return          The number of seconds, or -1 if invalid format
 */
int interpolate_step_option(const char* step_str);


#endif



