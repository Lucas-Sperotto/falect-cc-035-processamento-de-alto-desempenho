#!/usr/bin/env bash
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build/mpi_cuda"
PROCESSES="${PROCESSES:-4}"
if ! [[ "$PROCESSES" =~ ^[1-9][0-9]*$ ]] || (( PROCESSES > 64 )); then
    echo "PROCESSES deve estar entre 1 e 64." >&2
    exit 2
fi
mkdir -p "$BUILD/mpi" "$BUILD/cuda" || exit 1

tem() { command -v "$1" >/dev/null 2>&1; }

run_mpi() {
    local src name version
    local -a launcher=(mpirun)
    if ! tem mpicc || ! tem mpirun; then
        echo "MPI indisponivel. No Ubuntu: sudo apt install openmpi-bin libopenmpi-dev"
        return 1
    fi
    version="$(mpirun --version 2>&1)" || return 1
    printf '%s\n' "$version"
    if [[ "$version" == *"Open MPI"* || "$version" == *"OpenRTE"* ]]; then
        launcher+=(--oversubscribe)
    fi
    for src in "$ROOT"/src/mpi/*.c; do
        name="$(basename "$src" .c)"
        echo "Compilando $name"
        mpicc -std=c11 -O2 -Wall -Wextra "$src" -o "$BUILD/mpi/$name" || return 1
    done
    for name in 01_hello_mpi 02_comunicacao 03_reducao; do
        echo "--- $name ($PROCESSES processos) ---"
        "${launcher[@]}" -np "$PROCESSES" "$BUILD/mpi/$name" || return 1
    done
    if (( PROCESSES != 1 )); then
        echo "--- 03_reducao (1 processo, referencia) ---"
        "${launcher[@]}" -np 1 "$BUILD/mpi/03_reducao" || return 1
    fi
}

run_cuda() {
    local src name status
    local -a flags=(-O2)
    if tem nvidia-smi; then
        nvidia-smi || echo "AVISO: nvidia-smi falhou; verificacao CUDA continua."
    else
        echo "nvidia-smi nao encontrado."
    fi
    if ! tem nvcc; then
        echo "CUDA nao executado: compilador nvcc ausente."
        return 77
    fi
    nvcc --version || return 1
    if [[ -n "${CUDA_ARCH:-}" ]]; then
        if ! [[ "$CUDA_ARCH" =~ ^sm_[0-9]+[af]?$ ]]; then
            echo "CUDA_ARCH invalido (exemplo: sm_86)." >&2
            return 1
        fi
        flags+=("-arch=$CUDA_ARCH")
    fi
    for src in "$ROOT"/src/cuda/*.cu; do
        name="$(basename "$src" .cu)"
        echo "Compilando $name"
        nvcc "${flags[@]}" "$src" -o "$BUILD/cuda/$name" || return 1
    done
    "$BUILD/cuda/01_info_gpu"
    status=$?
    if (( status != 0 )); then return "$status"; fi
    "$BUILD/cuda/02_soma_vetores"
    status=$?
    if (( status == 77 )); then
        echo "GPU tornou-se indisponivel apos o diagnostico."
        return 1
    fi
    return "$status"
}

echo "=== FALECT-CC-035 - EAD 03: MPI e CUDA ==="
date -Iseconds
uname -sr
echo "Processos MPI: $PROCESSES"
echo "=== MPI ==="
run_mpi
mpi_status=$?
echo "=== CUDA ==="
run_cuda
cuda_status=$?
echo "=== RESUMO ==="
if (( mpi_status == 0 )); then echo "MPI_STATUS=OK"; else echo "MPI_STATUS=FALHA"; fi
case "$cuda_status" in
    0) echo "CUDA_STATUS=OK" ;;
    77) echo "CUDA_STATUS=NAO_EXECUTADO (ambiente indisponivel)" ;;
    *) echo "CUDA_STATUS=FALHA" ;;
esac
if (( mpi_status != 0 || (cuda_status != 0 && cuda_status != 77) )); then exit 1; fi
exit 0
