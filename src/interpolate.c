#include <stdio.h>
#include <math.h>
#include "timeseries.h"

/**
 * Convertit un pas de temps en secondes
 * 
 * @param step_str  La chaîne représentant le pas (format: "5s", "10m", "2h")
 * @return          Le nombre de secondes, ou -1 si format invalide
 */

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

void interpolate_subcommand(const struct Timeseries* t, int step_seconds){
   if (t->size == 0) {
        return;
    }
    struct Timeseries per_second;
    per_second.start_datetime = datetime_copy(&t->start_datetime);
    per_second.size = 1;
    for (unsigned int i = 0; i + 1 < t->size; ++i) {
        int x0 = t->offsets[i];
        int x1 = t->offsets[i + 1];
        int y0 = t->values[i];
        int y1 = t->values[i + 1];
        const int dx = x1 - x0;
        if (dx == 0) {
            continue; // division by zero safeguard
        }
        int current_seconds = (i == 0) ? x0 : (x0 + step_seconds);
        while (current_seconds <= x1) {
            // y = (y0(x1 - x) + y1(x - x0)) / (x1 - x0)
            double interpolated = (double)(y0 * (x1 - current_seconds) + 
                                          y1 * (current_seconds - x0)) 
                                 / (double)(x1 - x0);
            int intermediate_value = (int)interpolated;  
            
            per_second.offsets[0] = current_seconds;
            per_second.values[0] = intermediate_value;
            timeseries_print_observations(&per_second);
            current_seconds += step_seconds; 
        }
        per_second.offsets[0] = x1;
        per_second.values[0] = y1;
        timeseries_print_observations(&per_second);
    }
    datetime_delete(&per_second.start_datetime);
}
