#include <stdio.h>
#include <stdint.h>
uint64_t fatorial_i(uint32_t n) {
	uint64_t i, r = 1;
	for (i = 2; i <= n; i++) 	r = r * i;
	return r;
}

uint64_t fatorial_r(uint32_t n) {
	if (n <= 1) 	return 1;
	else 	return n * fatorial_r(n - 1);
}


int main() {
	uint64_t fi, fr, i;
	for (i = 0; i < 1000000; i++) {
		fi = fatorial_i(15);
		fr = fatorial_r(15);
	}

	printf("fi = %lu fr = %lu\n", fi, fr);
	return 0;
}
