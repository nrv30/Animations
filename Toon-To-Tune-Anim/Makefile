CFLAGS = -g -I C:\\Users\\nirva\\software\\raylib\\src -I C:\\Users\\nirva\\software\\raylib\\src\\externals -L C:\\Users\\nirva\\software\\raylib\\src
LFLAGS = -lraylib -lopengl32 -lwinmm -lgdi32 

main: main.c phases.h phases.c
	gcc $(CFLAGS) timer.c main.c phases.c $(LFLAGS) -o main