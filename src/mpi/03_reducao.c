#include <mpi.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    const long long n = 10000003LL;
    int rank, size, ok = 0;
    long long local = 0, total = 0;
    double max_time = 0.0;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    long long first = n * rank / size + 1;
    long long last = n * (rank + 1) / size;
    MPI_Barrier(MPI_COMM_WORLD);
    double start = MPI_Wtime();
    for (long long i = first; i <= last; ++i)
        local += i;
    MPI_Reduce(&local, &total, 1, MPI_LONG_LONG_INT, MPI_SUM, 0, MPI_COMM_WORLD);
    double elapsed = MPI_Wtime() - start;
    MPI_Reduce(&elapsed, &max_time, 1, MPI_DOUBLE, MPI_MAX, 0, MPI_COMM_WORLD);
    printf("Processo %d: intervalo [%lld, %lld], soma local = %lld\n",
           rank, first, last, local);
    if (rank == 0) {
        long long expected = n * (n + 1) / 2;
        ok = total == expected;
        printf("Processos: %d; N: %lld; soma: %lld; esperada: %lld\n",
               size, n, total, expected);
        printf("Tempo maximo (calculo + reducao): %.9f s\n", max_time);
        printf("Validacao da reducao: %s\n", ok ? "OK" : "FALHA");
    }
    MPI_Bcast(&ok, 1, MPI_INT, 0, MPI_COMM_WORLD);
    MPI_Finalize();
    return ok ? EXIT_SUCCESS : EXIT_FAILURE;
}
