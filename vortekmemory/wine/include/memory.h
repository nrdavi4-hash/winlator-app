#ifndef VORTEK_MEMORY_H
#define VORTEK_MEMORY_H

#include <stdint.h>

#define VORTEK_MEMORY_VERSION "1.0"
#define VORTEK_MEMORY_TARGET_GB 24ULL

#define VORTEK_GB_TO_BYTES(gb) \
    ((uint64_t)(gb) * 1024ULL * 1024ULL * 1024ULL)

uint64_t vortek_get_physical_memory(void);
uint64_t vortek_get_available_memory(void);
uint64_t vortek_get_reported_memory(void);

#endif
