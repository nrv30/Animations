#include "raylib.h"
#include "raymath.h"
#include "phases.h"

void init_circle(void* data) {
    CircleData* circle_data = (CircleData*) data;

    for (int i = 0; i < circle_data->boxes_count; i++) {
        circle_data->boxes[i].positions.initial_pos = circle_data->boxes[i].positions.curr_pos;
        circle_data->boxes[i].positions.final_pos = 
            (Vector2) {
            circle_data->radius*cosf(circle_data->angles[i]) + screen_width*0.5, 
            circle_data->radius*sinf(circle_data->angles[i]) + screen_height*0.5,
            };
    }
}

void init_rotate_circle(void* data) {
    CircleData* circle_data = (CircleData*) data;

    for (int i = 0; i < circle_data->boxes_count; i++) {
        circle_data->boxes[i].colors.initial_color = circle_data->boxes[i].colors.curr_color;
        Vector3 color_as_hsv = ColorToHSV(circle_data->boxes[i].colors.curr_color);
        color_as_hsv.x = fmodf(color_as_hsv.x + 180, 360.0f);
        circle_data->boxes[i].colors.final_color = ColorFromHSV(color_as_hsv.x, color_as_hsv.y, color_as_hsv.z);
    }
}

void init_circle_to_boxes_grid(void* data) {
    GridData* grid_data = (GridData*) data;

    for (int i = 0; i < grid_data->boxes_count; i++) {
        grid_data->boxes[i].positions.initial_pos.x = grid_data->boxes[i].positions.curr_pos.x;
        grid_data->boxes[i].positions.initial_pos.y = grid_data->boxes[i].positions.curr_pos.y;
        int row = i / grid_data->rows;
        int col = i % grid_data->cols;
        float centered_x = screen_width*0.5-grid_data->size_data.max_size *0.5;
        float centered_y = screen_height*0.5-grid_data->size_data.max_size *0.5;

        float x = row / (float) grid_data->rows;
        float y = col / (float) grid_data->cols;
        grid_data->boxes[i].positions.final_pos.x = x * grid_data->size_data.max_size + centered_x;
        grid_data->boxes[i].positions.final_pos.y = y * grid_data->size_data.max_size + centered_y;
    }

}

void init_reverse_sine_wave(void* data) {
    GridData* grid_data = (GridData*) data;
    grid_data->amplitude *= -1;
}

void update_boxes_grid(void* data, Timer* timer) {
    GridData* grid_data = (GridData*) data;
    float t = timer->curr_time / timer->length;

    float size = Lerp(grid_data->size_data.min_size, grid_data->size_data.max_size, t);
    for (int i = 0; i < grid_data->boxes_count; i++) {
        int row = i / grid_data->rows;
        int col = i % grid_data->cols;
        float centered_x = screen_width*0.5-size*0.5;
        float centered_y = screen_height*0.5-size*0.5;

        float x = row / (float) grid_data->rows;
        float y = col / (float) grid_data->cols;
        grid_data->boxes[i].positions.curr_pos.x = x * size + centered_x;
        grid_data->boxes[i].positions.curr_pos.y = y * size + centered_y;
        grid_data->boxes[i].dimensions.x = size / 16;
        grid_data->boxes[i].dimensions.y = size / 16;

        grid_data->boxes[i].colors.curr_color = (Color) {
                                                         255 * x, 
                                                         255 * y, 
                                                         255, 255
                                                        };
    }
}

void update_sine(void* data, Timer* timer) {
    GridData* grid_data = (GridData*) data;
    float t = timer->curr_time / timer->length;

    for (int i = 0; i < grid_data->boxes_count; i++) {
        float x = (float)i / (grid_data->boxes_count - 1);
        float offset_y = sinf(x+t*TAU)*grid_data->amplitude;
        grid_data->boxes[i].positions.curr_pos.y += offset_y;
    }
}

void update_lerp_to_circle(void* data, Timer* timer) {
    CircleData* circle_data = (CircleData*) data;
    float t = timer->curr_time / timer->length;

    for (int i = 0; i < circle_data->boxes_count; i++) {
        circle_data->boxes[i].positions.curr_pos.x = Lerp(circle_data->boxes[i].positions.initial_pos.x, 
                                                          circle_data->boxes[i].positions.final_pos.x, 
                                                          t);
                                           
        circle_data->boxes[i].positions.curr_pos.y = Lerp(circle_data->boxes[i].positions.initial_pos.y, 
                                                          circle_data->boxes[i].positions.final_pos.y, 
                                                          t);
    }
}

void update_rotate_circle(void* data, Timer* timer) {
    CircleData* circle_data = (CircleData*) data;
    float t = timer->curr_time / timer->length;
    float offset = t*PI;

    for (int i = 0; i < circle_data->boxes_count; i++) {
        circle_data->boxes[i].positions.curr_pos = (Vector2) {
            circle_data->radius*cosf(circle_data->angles[i]+offset) + screen_width*0.5, 
            circle_data->radius*sinf(circle_data->angles[i]+offset) + screen_height*0.5,
            };
        Vector3 curr_color = ColorToHSV(circle_data->boxes[i].colors.curr_color);
        float initial_hue = ColorToHSV(circle_data->boxes[i].colors.initial_color).x;
        float final_hue = ColorToHSV(circle_data->boxes[i].colors.final_color).x;

         circle_data->boxes[i].colors.curr_color = ColorFromHSV(Lerp(initial_hue, final_hue, t), 
                                                                curr_color.y,
                                                                curr_color.z);
                                    
        // circle_data->boxes[i].colors.curr_color = ColorFromHSV(color.x, color.y, color.z);
    }
}

void update_circle_to_boxes_grid(void* data, Timer* timer) {
    GridData* grid_data = (GridData*) data;
    float t = timer->curr_time / timer->length;

    for (int i = 0; i < grid_data->boxes_count; i++) {
        grid_data->boxes[i].positions.curr_pos = Vector2Lerp(grid_data->boxes[i].positions.initial_pos, grid_data->boxes[i].positions.final_pos, t);
    }
}

void draw_lerp_small_to_big(void* data, Timer* timer) {
    SizeData* size_data = (SizeData*) data;
    float t = timer->curr_time / timer->length;

    int size = Lerp(size_data->min_size, size_data->max_size, t);
    DrawRectangle(screen_width*0.5-size*0.5, screen_height*0.5-size*0.5, size, size, 
                  (Color) {255 * (1 - t), 
                           255 * t, 
                           255, 255});
}

void draw_lerp_big_to_small(void* data, Timer* timer) {
    SizeData* size_data = (SizeData*) data;
    float t = timer->curr_time / timer->length;

    int size = Lerp(size_data->max_size, size_data->min_size, t);
    DrawRectangle(screen_width*0.5-size*0.5, screen_height*0.5-size*0.5, size, size, 
                  (Color) {255 * t, 
                           255 * (1 - t), 
                           255, 255});
}

void draw_lerp_big_to_small_last(void* data, Timer* timer) {
    SizeData* size_data = (SizeData*) data;
    float t = timer->curr_time / timer->length;

    int size = Lerp(size_data->max_size, size_data->min_size, t);
    DrawRectangle(screen_width*0.5-size*0.5, screen_height*0.5-size*0.5, size, size, 
                  (Color) {255 * t, 
                           255 * (1 - t), 
                           0, 255});
}

void draw_boxes_grid(void* data, Timer* timer) {
    GridData* grid_data = (GridData*) data;
    for (int i = 0; i < grid_data->boxes_count; i++) {
        DrawRectangle(grid_data->boxes[i].positions.curr_pos.x, grid_data->boxes[i].positions.curr_pos.y,
                      grid_data->boxes[i].dimensions.x, grid_data->boxes[i].dimensions.y, grid_data->boxes[i].colors.curr_color);
    }
}

void draw_boxes_circle(void* data, Timer* timer) {
    CircleData* circle_data = (CircleData*) data;
    for (int i = 0; i < circle_data->boxes_count; i++) {
        DrawRectangle(circle_data->boxes[i].positions.curr_pos.x, circle_data->boxes[i].positions.curr_pos.y,
                      circle_data->boxes[i].dimensions.x, circle_data->boxes[i].dimensions.y, circle_data->boxes[i].colors.curr_color);
    }
}
