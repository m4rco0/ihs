#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

const char charset[] = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
#define CHARSET_SIZE (sizeof(charset) - 1)


typedef struct {
	uint8_t hash_alvo[8];
	char senha[5];
	int encontrou;
	int inicio;
	int fim;
} thread_arg_t;

static __thread uint32_t ri = 0;

void hsrand(uint32_t seed) {
	ri = seed;
}

uint8_t hrand() {
	uint8_t *p = (uint8_t *)(&ri);

	ri = (1103515245 * ri) + 12345;

	return p[0] ^ p[1] ^ p[2] ^ p[3];
}

// Função de hash MAO-64
void MAO_64(uint8_t* hash, const char *senha) {
	//declarando variaveis auxiliares
	uint32_t i, n = strlen(senha), nr = 32, seed = 0;

	for (i = 0; i < n; i++)
		seed = (seed << 8) | ((seed >> 24) ^ senha[i]);


	hsrand(seed);

		for(i = 0; i < nr; i++)
			hash[i & 0b111] = hash[i & 0b111] ^hrand();
}

void hex_to_bytes(const char *hex, uint8_t *bytes) {
	for (int i = 0; i < 8; i++) {
		sscanf(hex + 2 * i, "%02hhx", &bytes[i]);
	}
}
int main(int argc, char *argv[]) {
	if(argc <= 2) {
		printf("Poucos argumentos!\n");
		exit(1);
	}
	FILE *input = fopen(argv[1], "r");
	
	FILE *output = fopen(argv[2],"w");
if(input == NULL || output == NULL) {
		printf("Falha em ler os arquivos");
		exit(1);
	}
	uint32_t qts_hash;
	fscanf(input, "%d", &qts_hash);

	printf("%d\n", qts_hash);

	char linha[150];
	for(uint32_t i = 0; i < qts_hash; i++) {
		if (fscanf(input, "%s", linha) == 1) {

			char login[30];
			char hash[70];


			char *token = strtok(linha, ":");

			if (token != NULL) {
				strncpy(login,token, sizeof(login) - 1);
				login[sizeof(login) - 1] = '\0';
			}

			token = strtok(NULL, ":");
			if (token != NULL)  {
				strncpy(hash, token, sizeof(hash) - 1);
				hash[sizeof(hash) - 1] = '\0';
			}

			printf("%s:%s\n", login, hash);
		}
	}

	fclose(input);
	fclose(output);

	return 0;
}
