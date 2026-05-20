#!/bin/bash

# Set paths to input read files and output directory
R1_READS="path/to/R1.fastq"
R2_READS="path/to/R2.fastq"
OUTPUT_DIR="assembly_output"
THREADS=16
MEMORY=500  # memory in GB for SPAdes

# Create output subdirectories
mkdir -p ${OUTPUT_DIR}/{merged_reads,dna_assembly,rna_assembly}

# 1. Merge overlapping reads using BBMerge
echo "=== MERGING READS ==="
bbmerge.sh in1=${R1_READS} in2=${R2_READS} \
    out=${OUTPUT_DIR}/merged_reads/merged.fq \
    outu1=${OUTPUT_DIR}/merged_reads/unmerged1.fq \
    outu2=${OUTPUT_DIR}/merged_reads/unmerged2.fq \
    threads=${THREADS}

# 2. Perform DNA genome assembly with SPAdes
echo "=== ASSEMBLING GENOME ==="
spades.py -1 ${OUTPUT_DIR}/merged_reads/unmerged1.fq \
          -2 ${OUTPUT_DIR}/merged_reads/unmerged2.fq \
          -s ${OUTPUT_DIR}/merged_reads/merged.fq \
          -o ${OUTPUT_DIR}/dna_assembly \
          -t ${THREADS} -m ${MEMORY} --isolate

# 3. Perform RNA transcriptome assembly with RNA SPAdes
echo "=== ASSEMBLING TRANSCRIPTOME ==="
rnaspades.py -1 ${OUTPUT_DIR}/merged_reads/unmerged1.fq \
             -2 ${OUTPUT_DIR}/merged_reads/unmerged2.fq \
             -s ${OUTPUT_DIR}/merged_reads/merged.fq \
             -o ${OUTPUT_DIR}/rna_assembly \
             -t ${THREADS} -m ${MEMORY}

# Final message
echo "=== PREPROCESSING & ASSEMBLY COMPLETE ==="
echo "Output files:"
echo "- DNA assembly: ${OUTPUT_DIR}/dna_assembly/contigs.fasta"
echo "- RNA assembly: ${OUTPUT_DIR}/rna_assembly/transcripts.fasta"
