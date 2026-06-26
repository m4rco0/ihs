#include <stdint.h>
#include <stdio.h>
struct S 
{
	unsigned int b: 3;
};

int main()
{
	struct S s;
	++(s.b);
	printf("%d\n", s.b);

	++(s.b);
	printf("%d\n", s.b);

}
