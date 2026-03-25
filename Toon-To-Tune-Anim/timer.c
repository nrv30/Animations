#include "timer.h"

TIMER_STATUS update_timer(Timer* timer, float dt) {
        timer->curr_time += dt;
        if (timer->curr_time >= timer->length)
            return TIMER_DONE;
        return TIMER_NOT_DONE;
}