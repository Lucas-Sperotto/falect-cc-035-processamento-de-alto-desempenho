# EAD 03 — Programação Paralela com MPI e CUDA (5 horas)

## Objetivos

Executar exemplos de comunicação entre processos com MPI e de processamento em GPU com CUDA, compreender os modelos de memória e verificar os resultados.

## Execução

Atualize o fork da disciplina de acordo com a política de GitHub. Preserve a branch da EAD 02. Na raiz da cópia local atualizada, em Linux/WSL2:

```bash
set -o pipefail
PROCESSES=4 bash scripts/run_mpi_cuda.sh 2>&1 | tee resultado-ead03.txt
```

O script compila todos os exemplos, executa MPI com quatro processos e repete a redução com um processo. CUDA é executado quando o ambiente estiver disponível. O resultado contém as validações e os estados MPI_STATUS e CUDA_STATUS. Não execute como root. Para MPI no Ubuntu, caso necessário: `sudo apt install openmpi-bin libopenmpi-dev`.

Para CUDA, utilize uma GPU NVIDIA compatível, driver e CUDA Toolkit (nvcc). No WSL2 o driver NVIDIA deve estar instalado no Windows; não instale um driver Linux de GPU dentro do WSL. Se a arquitetura padrão do compilador não for compatível com sua GPU, consulte a documentação NVIDIA e informe CUDA_ARCH (exemplo: sm_86 somente para GPU compatível). Não altere drivers apenas para esta entrega sem orientação.

## Atividades

1. Execute o script e preserve a saída integral em resultado-ead03.txt.
2. Comente os três códigos C em src/mpi/ e os dois códigos .cu e o cabeçalho .cuh em src/cuda/, explicando as instruções, comunicação, redução, organização de blocos e threads, transferências de memória e validação.
3. Em respostas-ead03.txt, explique:
   - O que são rank e communicator? Qual a diferença entre processo MPI e thread OpenMP?
   - Como funciona a comunicação em anel? Por que MPI_Sendrecv é usado?
   - Como os intervalos de trabalho e as somas locais produzem a soma global? Compare os tempos de um e quatro processos, sem afirmar ganho universal com uma única medição.
   - Qual a diferença entre host e device? Explique cudaMalloc, cudaMemcpy, kernel, blocos, threads e teste de limite.
   - O que os resultados demonstram? Se CUDA não foi executado, explique a limitação registrada, o resultado esperado do código (identificado como previsão) e a diferença entre CUDA e MPI.
4. Se CUDA não estiver disponível, não invente saída: entregue o diagnóstico real e a análise conceitual dos códigos. Falta de GPU compatível não reduz a nota. Se houver falha de compilação ou execução, registre o erro e procure orientação.

## Entrega

Envie pelo SIGAA um único ZIP contendo os diretórios src/mpi/ e src/cuda/ com os códigos comentados, resultado-ead03.txt e respostas-ead03.txt. Não inclua .git, build, executáveis, senhas ou dados pessoais desnecessários. Os registros de execução devem permanecer fora do GitHub público.

## Critérios sugeridos (10 pontos)

- Execução MPI e evidências: 3,0.
- CUDA: execução e validação ou análise conceitual justificada em caso de ambiente indisponível: 2,0.
- Comentários técnicos dos códigos: 3,0.
- Interpretação dos resultados e organização da entrega: 2,0.

Prazos e notas oficiais são definidos no SIGAA.
