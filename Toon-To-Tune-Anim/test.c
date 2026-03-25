#include <stdio.h>

void func() {
    int static counter = 0;
    printf("%d\n", counter);
}

int main(void) {
    int arr[3] = {1, 2, 3};
    for (int i = 0; i < 3; i++) {
        //printf("%d, ", (i+1)%3);
        arr[i] = arr[(i+1)%3];
    }

    for (int i = 0; i < 3; i++) {
        printf("%d, ", arr[i]);
    }
}