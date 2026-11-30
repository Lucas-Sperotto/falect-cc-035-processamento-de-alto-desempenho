#include "cuda_utils.cuh"
#include <vector>

__global__ void soma(const int *a, const int *b, int *c, int n) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n)
        c[i] = a[i] + b[i];
}

int main() {
    int count;
    int status = cuda_device_status(&count);
    if (status != 0) return status;
    CUDA_CHECK(cudaSetDevice(0));
    const int n = 100003;
    const size_t bytes = n * sizeof(int);
    std::vector<int> a(n), b(n), c(n);
    for (int i = 0; i < n; ++i) {
        a[i] = i;
        b[i] = 2 * i;
    }
    int *da = nullptr, *db = nullptr, *dc = nullptr;
    CUDA_CHECK(cudaMalloc(&da, bytes));
    CUDA_CHECK(cudaMalloc(&db, bytes));
    CUDA_CHECK(cudaMalloc(&dc, bytes));
    CUDA_CHECK(cudaMemcpy(da, a.data(), bytes, cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(db, b.data(), bytes, cudaMemcpyHostToDevice));
    const int threads = 256;
    const int blocks = (n + threads - 1) / threads;
    soma<<<blocks, threads>>>(da, db, dc, n);
    CUDA_CHECK(cudaGetLastError());
    CUDA_CHECK(cudaDeviceSynchronize());
    CUDA_CHECK(cudaMemcpy(c.data(), dc, bytes, cudaMemcpyDeviceToHost));
    int errors = 0;
    for (int i = 0; i < n; ++i)
        if (c[i] != a[i] + b[i]) ++errors;
    std::printf("N: %d; blocos: %d; threads/bloco: %d\n", n, blocks, threads);
    std::printf("C[0]: %d; C[%d]: %d; erros: %d\n", c[0], n-1, c[n-1], errors);
    CUDA_CHECK(cudaFree(da));
    CUDA_CHECK(cudaFree(db));
    CUDA_CHECK(cudaFree(dc));
    std::printf("Validacao CUDA: %s\n", errors == 0 ? "OK" : "FALHA");
    return errors == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
