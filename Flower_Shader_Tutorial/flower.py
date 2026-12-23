import time
from pyray import *
import numpy as np
import math

def draw_pixels(pixels):
    n = pixels.shape[0]
    for i in range(0, n):
        for j in range(0, n):
            alpha = int(255 - lerp(0, 255, pixels[i][j]))
            draw_rectangle(i*scale_factor, j*scale_factor, 10, 10, (0, 0, 255, alpha))

def pythag(p1, p2):
    return math.sqrt((p1[0]-p2[0])**2+(p1[1]-p2[1])**2)

def shader(row, col):
    return (
        min(1, max(0, 20 + 20 * (0.5 + 0.5 
        * math.cos(5 * math.atan2(col-50, row-50)))**0.3 
        - pythag((row, col), (50, 50))))
        + min(1, max(0, 19 - pythag((row, col), (50, 50))))
        - 2 * min(1, max(0, 2 - abs(4 - math.sqrt((abs(row-50)-6)**2+(col-45)**2))))
        * min(1, max(0, 46 - col))
        - 2 * min(1, max(0, 2 - abs(8 - math.sqrt((abs(row-50))**2+(col-50)**2))))
        * min(1, max(0, col - 50))
        ) / 2

def init_pixels(width, height, pixels):
    origin = (width/2, height/2)
    # max_val = pythag((0, 0), origin) 
    n = pixels.shape[0]
    for i in range(n):
        for j in range(n):
            pixels[i][j] = max(0.0, min(1.0, shader(i, j)))

def save_frame():
    ts = time.time()
    image = load_image_from_screen()
    export_image(image, f'{ts}.png')
    unload_image(image)

def debug_print(pixels):
    ts = time.time()
    with open(f'{ts}.txt', 'w') as f:
        for i in range(pixels.shape[0]):
            for j in range(pixels.shape[1]):
                f.write(f'{pixels[i][j]:.2f},')
            f.write ('\n')


if __name__ == "__main__":
    width, height = 100, 100
    scale_factor = 10
    pixels = np.zeros((width, height), dtype=np.float32)
    init_pixels(width, height, pixels)
    debug_print(pixels)

    # exit(1)
    counter = 0; 
    init_window(scale_factor*width, scale_factor*height, "Painting with Math")
    while not window_should_close():
        if (is_key_pressed(KEY_SPACE)):
            save_frame()
        begin_drawing()
        clear_background(RAYWHITE)
        draw_pixels(pixels)
        end_drawing()
        counter+=1
    close_window()
