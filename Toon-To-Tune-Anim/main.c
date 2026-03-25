#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
// #include <math.h>

#include "raylib.h"

#define STB_DS_IMPLEMENTATION
#include "stb_ds.h"

#include "phases.h"
#include "timer.h"
    
const int screen_width = 1280;
const int screen_height = 720;
const float TAU = PI*2;


const int fps = 30;
const float anim_length = 8.0f;
const float dt = 1.0f/fps;

// audio is 114 bpm
// 114 X 1/60 = 1.9 b/s = 1/1.9 s/b = 0.526 s/b  
// "every 0.526 seconds the beat hits"
const float beat_interval = 0.526f;

const char* usage = "pass \'1\' to save frames";

void save_frame(RenderTexture2D* canvas, int frames_count) {
    Image frame = LoadImageFromTexture(canvas->texture);
    ExportImage(frame, TextFormat("frame-%d.bmp", frames_count));
    UnloadImage(frame);
}

int main(int argc, char **argv) {    
    InitWindow(screen_width, screen_height, "Title");
    InitAudioDevice();

    bool should_save_frames = false;
    float time_elapsed = 0;
    int frames_count = 1;
    const int max_frames = anim_length*fps;

    SetTraceLogLevel(LOG_DEBUG);
    if (argc > 1) {
        int flag = atoi(argv[1]);
        if (flag != 0 && flag != 1) {
            TraceLog(LOG_ERROR, TextFormat("Invalid option \'%d\'", flag));
            TraceLog(LOG_ERROR, usage);
            return EXIT_FAILURE;
        } else {
            should_save_frames = flag;
        }
    }
    
    RenderTexture2D canvas = LoadRenderTexture(screen_width, screen_height);
    Music click_track = LoadMusicStream("./Click-Track/metronome-mp3.mp3");
    bool exit_window = false;

    SizeData phase1_data = {
        .max_size = 400,
        .min_size = 0,
    };

    SizeData phase2_data = {
        .max_size = 400,
        .min_size = 200,
    };

    Phase phase1 = {
        .update = NULL,
        .draw = draw_lerp_small_to_big,
        .data = &phase1_data,
        .init = NULL,
        .timer = {
            .length = beat_interval,
        },
    };

    Phase wait = {
        .update = NULL,
        .draw = NULL,
        .data = NULL,
        .init = NULL,
        .timer =  {
            .length = beat_interval,
        },
    };

    Phase phase2 = {
        .update = NULL,
        .draw = draw_lerp_big_to_small,
        .data = &phase2_data,
        .init = NULL,
        .timer = {
            .length = beat_interval,
        },
    };

    int boxes_count = 16;
    Box boxes[boxes_count]; // array of smaller boxes that come out of the box
    
    GridData grid_data = {
        .size_data.max_size = 400,
        .size_data.min_size = 200,
        .boxes = boxes,
        .boxes_count = boxes_count,
        .cols = 4,
        .rows = 4,  
        .amplitude = 20,
    };

    Phase phase_grid = {
        .update = update_boxes_grid,
        .draw = draw_boxes_grid,
        .data = &grid_data,
        .timer = {
            .length = beat_interval,
        },
    };

    Phase sine_wave = {
        .update = update_sine,
        .draw = draw_boxes_grid,
        .data = &grid_data,
        .init = NULL,
        .timer = {
            .length = beat_interval,
        },
    };

    Phase reverse_sine_wave = {
        .update = update_sine,
        .draw = draw_boxes_grid,
        .data = &grid_data,
        .init = init_reverse_sine_wave,
        .timer = {
            .length = beat_interval,
        },
    };

    static float angles[] = { // dividing TAU in 16th's
                      0,
                      TAU/16,
                      TAU/8,
                      3*TAU/16,
                      TAU/4,
                      5*TAU/16,
                      3*TAU/8,
                      7*TAU/16,
                      TAU/2,
                      9*TAU/16,
                      5*TAU/8,
                      11*TAU/16,
                      3*TAU/4,
                      13*TAU/16,
                      7*TAU/8,
                      15*TAU/16
    };

    CircleData circle_data = {
        .angles = angles,
        .boxes = boxes,
        .boxes_count = boxes_count,
        .radius = 200,
    };

    Phase phase_lerp_circle = {
        .update = update_lerp_to_circle,
        .draw = draw_boxes_circle,
        .data = &circle_data,
        .init = init_circle,
        .timer = {
            .length = beat_interval,
        },
    };

    Phase phase_rotate_circle = {
        .update = update_rotate_circle,
        .draw = draw_boxes_circle,
        .data = &circle_data,
        .init = init_rotate_circle,
        .timer = {
            .length = beat_interval,
        },
    };

    Phase lerp_to_boxes_grid = {
        .update = update_circle_to_boxes_grid,
        .draw = draw_boxes_grid,
        .data = &grid_data,
        .init = init_circle_to_boxes_grid,
        .timer = {
            .length = beat_interval
        },
    };

    Phase fade_out = {
        .update = NULL,
        .draw = draw_lerp_big_to_small_last,
        .data = &phase1_data,
        .init = NULL,
        .timer = {
            .length = beat_interval
        },
    };

    Phase* phases = NULL;
    arrput(phases, phase1);
    arrput(phases, wait);
    arrput(phases, phase2);
    arrput(phases, wait);
    arrput(phases, phase_grid);
    arrput(phases, sine_wave);
    arrput(phases, phase_lerp_circle);
    arrput(phases, wait);
    arrput(phases, phase_rotate_circle);
    arrput(phases, wait);
    arrput(phases, lerp_to_boxes_grid);
    arrput(phases, wait);
    arrput(phases, reverse_sine_wave);
    arrput(phases, wait);
    arrput(phases, fade_out);
    arrput(phases, wait);
    // fade to 0

    size_t head = 0; // index to the head of the stack


    PlayMusicStream(click_track);

    SetTargetFPS(fps);
    while (!exit_window && !WindowShouldClose()) {
        
        if (update_timer(&phases[head].timer, dt) == TIMER_DONE) {
            head++;
            if (head == arrlenu(phases)) { // stack of animation phases is empty
                goto cleanup;
            } 
            if (phases[head].init != NULL) {
                phases[head].init(phases[head].data);
            }
        }

        // update can be null for some phases
        if (phases[head].update != NULL) {
            phases[head].update(phases[head].data, &phases[head].timer);
        }

        UpdateMusicStream(click_track);

        BeginDrawing();

            BeginTextureMode(canvas);

                // if draw is null it's a wait phase
                if (phases[head].draw != NULL) {
                    ClearBackground(LIGHTGRAY);
                    phases[head].draw(phases[head].data, &phases[head].timer);
                }                    
            EndTextureMode();

            ClearBackground(BLACK);

            DrawTexture(canvas.texture, 0, 0, WHITE);

        EndDrawing();
        time_elapsed+=dt;

        if (should_save_frames) {
            save_frame(&canvas, frames_count);
        }
        frames_count++;
    }
    cleanup:
    UnloadMusicStream(click_track);
    CloseAudioDevice();
    CloseWindow();
    
    return EXIT_SUCCESS;
}
