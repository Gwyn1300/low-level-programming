#include <stdio.h>
#include <math.h>

int main(void) {
    float e = 0.000001f;
    
    float u_k = 1.0f;
    float s = 1.0f;
    float x;
    int k = 1;

    scanf("%f", &x);


    while (1) {
        u_k = u_k * x / k;

        if (fabsf(u_k) < e){ 
            if (fabsf(x) <= k / 2.0f) {
                break;
            }
        }
        s += u_k;
        k++;
    }

    printf("%.7f\n", s);
    return 0;
}