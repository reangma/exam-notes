// lec03_05: CPU 벡터합

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NUM_DATA 1024

int main(void)
{
    int *a, *b, *c;
    int memsize = sizeof(int) * NUM_DATA;

    a = (int *)malloc(memsize);
    b = (int *)malloc(memsize);
    c = (int *)malloc(memsize);

    memset(a, 0, memsize);
    memset(b, 0, memsize);
    memset(c, 0, memsize);

    for (int i = 0; i < NUM_DATA; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }

    for (int i = 0; i < NUM_DATA; i++)
        c[i] = a[i] + b[i];

    free(a); free(b); free(c);
    return 0;
}
