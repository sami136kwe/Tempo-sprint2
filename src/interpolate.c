// interpolate.c (remplace la fonction par cette version)
#include <stdio.h>
#include <math.h>
#include "timeseries.h"

void interpolate_subcommand(const struct Timeseries* t) {
    if (!t || t->size <= 1) {
        return;
    }

    struct Timeseries one;
    one.start_datetime = datetime_copy(&t->start_datetime);
    one.size = 1;

    for (unsigned int i = 0; i + 1 < t->size; ++i) {
        const int x0 = t->offsets[i];
        const int x1 = t->offsets[i + 1];
        const int y0 = t->values[i];
        const int y1 = t->values[i + 1];

        const int dx = x1 - x0;
        if (dx == 0) {
            continue;
        }

        int current_seconds = (i == 0) ? x0 : (x0 + 1);
        while (current_seconds <= x1) {
            // y = (y0*(x1-x) + y1*(x-x0)) / (x1-x0)
            const double num =
                (double)y0 * (double)(x1 - current_seconds) +
                (double)y1 * (double)(current_seconds - x0);
            const double y = num / (double)dx;
            const int value = (int)y; 

            one.offsets[0] = current_seconds;
            one.values[0]  = value;
            timeseries_print_observations(&one);

            ++current_seconds;
        }
    }

    datetime_delete(&one.start_datetime);
}
