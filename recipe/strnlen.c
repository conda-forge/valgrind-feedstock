/* The bytes after the terminator are undefined, but strnlen must not use them. */
#define _GNU_SOURCE
#include <stdlib.h>
#include <string.h>

int main(void) {
  for (size_t off = 0; off < 16; off++) {
    char *p = malloc(256);
    memcpy(p + off, "hello", 6);
    if (strnlen(p + off, 200) != 5)
      return 2;
    free(p);
  }
  return 0;
}
