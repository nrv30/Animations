#ifndef TIMER_H
#define TIMER_H

typedef struct Timer {
    float length;
    float curr_time;
} Timer;

typedef enum TIMER_STATUS {
    TIMER_DONE,
    TIMER_NOT_DONE,
} TIMER_STATUS;


TIMER_STATUS update_timer(Timer* timer, float dt);

#endif