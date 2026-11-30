#include "cuda_utils.cuh"

int main() {
    int count;
    int status = cuda_device_status(&count);
    if (status != 0) return status;
    std::printf("GPUs CUDA visiveis: %d\n", count);
    for (int i = 0; i < count; ++i) {
        cudaDeviceProp prop;
        CUDA_CHECK(cudaGetDeviceProperties(&prop, i));
        std::printf("GPU %d: %s\n", i, prop.name);
        std::printf("Compute capability: %d.%d\n", prop.major, prop.minor);
        std::printf("Memoria global: %zu bytes\n", prop.totalGlobalMem);
        std::printf("Multiprocessadores: %d; warp: %d; max threads/bloco: %d\n",
                    prop.multiProcessorCount, prop.warpSize, prop.maxThreadsPerBlock);
    }
    return EXIT_SUCCESS;
}
