#include <mpi.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    int rank, size, received = -1, ok, all_ok;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    int next = (rank + 1) % size;
    int prev = (rank + size - 1) % size;
    int sent = rank;
    MPI_Sendrecv(&sent, 1, MPI_INT, next, 0,
                 &received, 1, MPI_INT, prev, 0,
                 MPI_COMM_WORLD, MPI_STATUS_IGNORE);
    ok = received == prev;
    printf("Processo %d: enviou %d para %d; recebeu %d de %d\n",
           rank, sent, next, received, prev);
    MPI_Allreduce(&ok, &all_ok, 1, MPI_INT, MPI_MIN, MPI_COMM_WORLD);
    if (rank == 0)
        printf("Validacao da comunicacao: %s\n", all_ok ? "OK" : "FALHA");
    MPI_Finalize();
    return all_ok ? EXIT_SUCCESS : EXIT_FAILURE;
}
