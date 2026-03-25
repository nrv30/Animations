#include "raylib.h"

#include "Timer.h"

#ifndef PHASES_H
#define PHASES_H

const extern int screen_width;
const extern int screen_height;
const extern float TAU;

// Function Pointers: https://stackoverflow.com/questions/840501/how-do-function-pointers-in-c-work
typedef struct Phase {
    void (*update)(void *data, Timer* timer);
    void (*draw)(void *data, Timer* timer);
    void (*init)(void* data);
    void *data;
    Timer timer;
} Phase;

typedef struct SizeData {
    int max_size;
    int min_size;
} SizeData;

typedef struct PosData {
    Vector2 initial_pos;
    Vector2 curr_pos;
    Vector2 final_pos;
} PosData;

typedef struct ColorData {
    Color initial_color;
    Color curr_color;
    Color final_color;
} ColorData;

typedef struct Box {
    Vector2 dimensions;
    PosData positions;
    ColorData colors;
} Box;


typedef struct GridData {
    int boxes_count;
    Box *boxes;
    int rows;
    int cols;
    float amplitude;
    SizeData size_data;
} GridData;

typedef struct CircleData {
    float* angles;
    Box* boxes;
    int boxes_count;
    float initial_x;
    float initial_y;
    float final_x;
    float final_y;
    float size;
    float radius;
} CircleData;

// init
void init_circle(void* data);
void init_rotate_circle(void* data);
void init_circle_to_boxes_grid(void* data);
void init_reverse_sine_wave(void* data);

// update
void update_boxes_grid(void* data, Timer* timer);
void update_sine(void* data, Timer* timer);
void update_sine(void* data, Timer* timer);
void update_lerp_to_circle(void* data, Timer* timer);
void update_rotate_circle(void* data, Timer* timer);
void update_circle_to_boxes_grid(void* data, Timer* timer);

// draw
void draw_lerp_big_to_small(void* data, Timer* timer);
void draw_lerp_big_to_small_last(void* data, Timer* timer);
void draw_lerp_small_to_big(void* data, Timer* timer);
void draw_boxes_grid(void* data, Timer* timer);
void draw_boxes_circle(void* data, Timer* timer);

#endif