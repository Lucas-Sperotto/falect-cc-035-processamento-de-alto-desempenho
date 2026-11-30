#pragma once
#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>

inline void cuda_check(cudaError_t status, const char *operation) {
    if (status != cudaSuccess) {
        std::fprintf(stderr, "CUDA: %s: %s\n", operation, cudaGetErrorString(status));
        std::exit(EXIT_FAILURE);
    }
}
#define CUDA_CHECK(call) cuda_check((call), #call)

inline int cuda_device_status(int *count) {
    *count = 0;
    cudaError_t status = cudaGetDeviceCount(count);
    if (status == cudaErrorNoDevice || status == cudaErrorInsufficientDriver ||
        (status == cudaSuccess && *count == 0)) {
        std::fprintf(stderr, "CUDA indisponivel: %s; dispositivos: %d\n",
                     status == cudaSuccess ? "nenhum dispositivo visivel" :
                     cudaGetErrorString(status), *count);
        return 77;
    }
    CUDA_CHECK(status);
    return 0;
}
