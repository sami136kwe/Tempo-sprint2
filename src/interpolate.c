#include <stdio.h>
#include <math.h>
#include "timeseries.h"


int interpolate_step_option(const char* step_str) {
    int number;
    char unit;
    int read_options = sscanf(step_str, "%d%c", &number, &unit);

    if (read_options != 2 || number <= 0 ) {
        return -1; 
    }
    if (unit == 's') {
        return number;
    } else if (unit == 'm') {
        return number * 60;
    } else if (unit == 'h') {
        return number * 3600;
    } else {
        return -1; 
    }
}

void interpolate_subcommand(const struct Timeseries* t, int step_seconds) {
    if (t->size <= 1) {
        return;
    }
    struct Timeseries per_second;
    per_second.start_datetime = datetime_copy(&t->start_datetime);
    per_second.size = 1;
    int next_output_time = t->offsets[0];
    int final_offset = t->offsets[t->size - 1];
    for (unsigned int i = 0; i + 1 < t->size; ++i) {
        int x0 = t->offsets[i];
        int x1 = t->offsets[i + 1];
        int y0 = t->values[i];
        int y1 = t->values[i + 1];
        const int dx = x1 - x0;

        if (dx == 0) {
            continue; // division by zero safeguard
        }
        while (next_output_time < x1) {
            // y = y0 + (y1 - y0) * (x - x0) / (x1 - x0)
            double interpolated = (double)(y0 * (x1 - next_output_time) + 
                                          y1 * (next_output_time - x0)) 
                                / (double)(dx);
            
            int intermediate_value = (int)interpolated;
            
            per_second.offsets[0] = next_output_time;
            per_second.values[0] = intermediate_value;
            timeseries_print_observations(&per_second);
            
            next_output_time += step_seconds; 
        }
    }
    per_second.offsets[0] = final_offset;
    per_second.values[0] = t->values[t->size - 1];
    timeseries_print_observations(&per_second);
    datetime_delete(&per_second.start_datetime);
}

