#include <stdlib.h>
#include <stdint.h>

uint64_t f(uint8_t a, char *b, uint32_t c, int64_t d, char e, uint16_t f, void *g) {
	return -2;
}

int main() {
	f(1, "abc", 2, 3, 'd', 4, NULL);
	return 0;
}
