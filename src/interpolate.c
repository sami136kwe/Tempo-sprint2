#include <stdio.h>
#include <math.h>
#include "timeseries.h"


void initialize_function_interpolate( const struct Timeseries* t) {
   
 
    /*
        // 0 10  (x0,y0)
        // 5 20  (x1,y1)

        y - y0      10 - 0
        ------ =    ------- = 2
        x - x0      5 - 0
        pour chaque seconde (le offset) le value augmente de 2 

            y0(x1-x) + y1 ( x - x0)         
        y = ------------------------ =
                    x1-x0

                                                                            y0(x1-x) + y1 ( x - x0) 
        for each seconde (x) starting at the offset x0 y-> value = y = ------------------------ 
                                                                                    x1-x0
    */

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
        
        // double slope = (double)(y1 - y0) / (double)(x1 - x0);
        
        int current_seconds = x0;
        while ( current_seconds <= x1){
             // y = (y0(x1 - x) + y1(x - x0)) / (x1 - x0)
            double interpolated = (double)(y0 * (x1 - current_seconds) + 
                                           y1 * (current_seconds - x0)) 
                                 /(double)(x1 - x0);
            int intermediate_value = (int)interpolated;  

            per_second.offsets[0] = current_seconds;
            per_second.values[0] = intermediate_value;
            
            timeseries_print_observations(&per_second);
            ++current_seconds;
        }
    }
    
    datetime_delete(&per_second.start_datetime);
    
}



// /**
//  * Convertit un pas de temps en secondes
//  * Format: "5s" ou "10m" ou "2h"
// */
// int interpolate_step_option(const char* step_str) {
//     int number = 0;
//     char key = '\0';
    
//     int read = sscanf(step_str, "%d%c", &number, &key);
//     if (read != 2) {
//         return -1;
//         for (int i=0; i <number;++i){
//             return -1;

//         }
//     }
    
//     if (number <= 0) {
//         return -1;
//     }
    
//     // Convertir selon l'unité
//     if (key == 's') {
//         return number;
//     } else if (key == 'm') {
//         return number * 60;
//     } else if (key == 'h') {
//         return number * 3600;
//     }
    
//     return -1;
// }
   
