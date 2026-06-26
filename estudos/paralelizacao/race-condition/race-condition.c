// posix threads
#include <pthread.h>
// escalonamento de execução
#include <sched.h>
#include <stdio.h>
#include <stdint.h>


#define N 4
void *consumer(void *p) {
	// conversão de tipo do parâmetro
	int32_t *v = (int32_t *)(p);

	// interando de 0 até N - 1
	for (uint32_t i = 0; i < N; i ++) {
		// liberando escalonamento
		while (*v <= 0) sched_yield();

		printf("Consumer = %i\n", (*v > 0 ) ? (--(*v)) : (*v));
	}

	return NULL;
}

void *producer(void *p) {
	// conversão de tipo do parâmetro
	int32_t * v = (int32_t *)(p);

	for (uint32_t i = 0; i < N; i++) {
		while(*v >= N) sched_yield();

		printf("Consumer = %i\n", (*v < N) ? (++(*v)) : (*v));
	}

	return NULL;
}

int main() {

	int32_t counter = 0;
	
	pthread_t consumers[N], producers[N];

	for (uint32_t i = 0; i < N; i++) {
		pthread_create(&consumers[i], NULL, consumer, (void *)(&counter));
		pthread_create(&producers[i], NULL, producer, (void *) (&counter));
	}

}
