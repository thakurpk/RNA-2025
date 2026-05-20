#!/bin/bash

# Set paths to input annotation and genome files
ANNOTATION_DIR="annotation_output/comparison"
ASSEMBLY_DIR="assembly_output/dna_assembly"
OUTPUT_DIR="splice_sites"

# Create output directory
mkdir -p ${OUTPUT_DIR}

# 1. Extract splice site coordinates
echo "=== EXTRACTING SPLICE SITE COORDINATES ==="

# Extract 5' splice sites (3bp exonic + 6bp intronic)
awk 'BEGIN{OFS="\t"} $3=="intron" {
    if($7=="+") {
        start = $4 - 4  # Convert to 0-based, -3bp exonic
        end = $4 + 5    # +6bp intronic
    } else {
        start = $5 - 6  # -6bp intronic
        end = $5 + 3    # +3bp exonic
    }
    print $1, start, end, $9, ".", $7
}' ${ANNOTATION_DIR}/intron_annotated.gff3 > ${OUTPUT_DIR}/5ss.bed

# Extract 3' splice sites (20bp intronic + 3bp exonic)
awk 'BEGIN{OFS="\t"} $3=="intron" {
    if($7=="+") {
        start = $5 - 21  # -20bp intronic
        end = $5 + 2     # +3bp exonic
    } else {
        start = $4 - 3   # -3bp exonic
        end = $4 + 20    # +20bp intronic
    }
    print $1, start, end, $9, ".", $7
}' ${ANNOTATION_DIR}/intron_annotated.gff3 > ${OUTPUT_DIR}/3ss.bed

# 2. Extract sequences from genome
echo "=== EXTRACTING SEQUENCES ==="

bedtools getfasta -fi ${ASSEMBLY_DIR}/contigs.fasta \
                  -bed ${OUTPUT_DIR}/5ss.bed \
                  -fo ${OUTPUT_DIR}/5ss.fa \
                  -s

bedtools getfasta -fi ${ASSEMBLY_DIR}/contigs.fasta \
                  -bed ${OUTPUT_DIR}/3ss.bed \
                  -fo ${OUTPUT_DIR}/3ss.fa \
                  -s

# 3. Generate sequence logos using WebLogo
echo "=== GENERATING SEQUENCE LOGOS ==="

weblogo -f ${OUTPUT_DIR}/5ss.fa -o ${OUTPUT_DIR}/5ss_logo.pdf -A dna -F pdf
weblogo -f ${OUTPUT_DIR}/3ss.fa -o ${OUTPUT_DIR}/3ss_logo.pdf -A dna -F pdf

# Completion message
echo "=== SPLICE SITE ANALYSIS COMPLETE ==="
echo "Output files:"
echo "- 5'SS logo: ${OUTPUT_DIR}/5ss_logo.pdf"
echo "- 3'SS logo: ${OUTPUT_DIR}/3ss_logo.pdf"
