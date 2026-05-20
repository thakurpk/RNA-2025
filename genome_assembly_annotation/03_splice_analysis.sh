#!/bin/bash

# Configuration
INPUT_DIR="assembly_output" 
REFERENCE_GFF="path/to/reference.gtf"
GENOME_FASTA="${INPUT_DIR}/dna_assembly/contigs.fasta"
OUTPUT_DIR="annotation_output"
THREADS=16
GMAP_DB_NAME="diplonema_db"

# Create directories
mkdir -p ${OUTPUT_DIR}/{gmap,guided,denovo,comparison,filtered}

# 1. GMAP Annotation
echo "=== RUNNING GMAP ANNOTATION ==="
gmap_build -D ${OUTPUT_DIR}/gmap -d ${GMAP_DB_NAME} ${GENOME_FASTA}
gmap -D ${OUTPUT_DIR}/gmap -d ${GMAP_DB_NAME} -f 2 -n 0 --canonical-mode=0 \
    ${INPUT_DIR}/rna_assembly/transcripts.fasta > ${OUTPUT_DIR}/gmap/annotation.gff3

# 2. Comparative Transcript Assembly
echo "=== COMPARATIVE TRANSCRIPT ASSEMBLY ==="

# Common STAR parameters
STAR_COMMON_PARAMS="--alignIntronMin 12 --alignIntronMax 10000 --outFilterMismatchNoverReadLmax 0.02 --scoreGapNoncan -4 --scoreGapATAC -4 --twopassMode Basic"

# Guided assembly
echo "=== BUILDING STAR INDEX FOR GUIDED ASSEMBLY ==="
STAR --runThreadN ${THREADS} \
    --runMode genomeGenerate \
    --genomeDir ${OUTPUT_DIR}/guided/star_index \
    --genomeFastaFiles ${GENOME_FASTA} \
    --sjdbGTFfile ${REFERENCE_GFF} \
    --genomeSAindexNbases 11 \
    --sjdbOverhang 100

echo "=== RUNNING STAR ALIGNMENT FOR GUIDED ASSEMBLY ==="
STAR --runThreadN ${THREADS} \
    --genomeDir ${OUTPUT_DIR}/guided/star_index \
    --readFilesIn ${INPUT_DIR}/merged_reads/unmerged1.fq ${INPUT_DIR}/merged_reads/unmerged2.fq \
    --outSAMtype BAM SortedByCoordinate \
    --outFileNamePrefix ${OUTPUT_DIR}/guided/aligned_ \
    ${STAR_COMMON_PARAMS}

stringtie ${OUTPUT_DIR}/guided/aligned_Aligned.sortedByCoord.out.bam \
    -G ${REFERENCE_GFF} -j 3 -c 3 -o ${OUTPUT_DIR}/guided/stringtie_guided.gtf

# De novo assembly
echo "=== BUILDING STAR INDEX FOR DE NOVO ASSEMBLY ==="
STAR --runThreadN ${THREADS} \
    --runMode genomeGenerate \
    --genomeDir ${OUTPUT_DIR}/denovo/star_index \
    --genomeFastaFiles ${GENOME_FASTA} \
    --genomeSAindexNbases 11

echo "=== RUNNING STAR ALIGNMENT FOR DE NOVO ASSEMBLY ==="
STAR --runThreadN ${THREADS} \
    --genomeDir ${OUTPUT_DIR}/denovo/star_index \
    --readFilesIn ${INPUT_DIR}/merged_reads/unmerged1.fq ${INPUT_DIR}/merged_reads/unmerged2.fq \
    --outSAMtype BAM SortedByCoordinate \
    --outFileNamePrefix ${OUTPUT_DIR}/denovo/aligned_ \
    ${STAR_COMMON_PARAMS}

stringtie ${OUTPUT_DIR}/denovo/aligned_Aligned.sortedByCoord.out.bam \
    -o ${OUTPUT_DIR}/denovo/stringtie_denovo.gtf

# 3. Transcript Comparison
echo "=== TRANSCRIPT COMPARISON ==="
gffcompare -r ${OUTPUT_DIR}/guided/stringtie_guided.gtf -R -C \
    -o ${OUTPUT_DIR}/comparison/gffcmp \
    ${OUTPUT_DIR}/denovo/stringtie_denovo.gtf \
    --strict-match

# 4. Intron Annotation
echo "=== ADDING INTRON FEATURES ==="
agat_sp_add_introns.pl \
    --gff ${OUTPUT_DIR}/comparison/gffcmp.annotated.gtf \
    --output ${OUTPUT_DIR}/comparison/intron_annotated.gff3

echo "=== ANNOTATION & COMPARISON COMPLETE ==="
echo "Output files:"
echo "- Intron annotations: ${OUTPUT_DIR}/comparison/intron_annotated.gff3"
