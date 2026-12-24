#include <stdio.h>
#include <stdint.h>
#include <string.h>

#include "../../include/memory.h"

uint64_t vortek_get_physical_memory(void)
{
    FILE *file = fopen("/proc/meminfo", "r");
    if (!file) return 0;

    char line[256];
    uint64_t total_kb = 0;

    while (fgets(line, sizeof(line), file))
    {
        if (strncmp(line, "MemTotal:", 9) == 0)
        {
            sscanf(line + 9, "%llu", (unsigned long long *)&total_kb);
            break;
        }
    }

    fclose(file);
    return total_kb * 1024ULL;
}

uint64_t vortek_get_available_memory(void)
{
    FILE *file = fopen("/proc/meminfo", "r");
    if (!file) return 0;

    char line[256];
    uint64_t available_kb = 0;

    while (fgets(line, sizeof(line), file))
    {
        if (strncmp(line, "MemAvailable:", 13) == 0)
        {
            sscanf(line + 13, "%llu",
                   (unsigned long long *)&available_kb);
            break;
        }
    }

    fclose(file);
    return available_kb * 1024ULL;
}

uint64_t vortek_get_reported_memory(void)
{
    return VORTEK_GB_TO_BYTES(VORTEK_MEMORY_TARGET_GB);
}
