
#include <jni.h>
#include <cstdint>
#include <cstdlib>
#include <cstring>

#define VORTEK_MEMORY_VERSION "1.0"
#define VORTEK_MEMORY_TARGET_GB 16ULL

struct VortekMemoryInfo {
    uint64_t physicalMemory;
    uint64_t reportedMemory;
    uint64_t availableMemory;
};

extern "C"
JNIEXPORT jstring JNICALL
Java_com_winlator_core_VortekMemory_getVersion(
        JNIEnv* env,
        jobject /* this */) {

    return env->NewStringUTF(VORTEK_MEMORY_VERSION);
}

extern "C"
JNIEXPORT jlong JNICALL
Java_com_winlator_core_VortekMemory_getTargetMemory(
        JNIEnv* env,
        jobject /* this */) {

    return static_cast<jlong>(
        VORTEK_MEMORY_TARGET_GB * 1024ULL * 1024ULL * 1024ULL
    );
}
