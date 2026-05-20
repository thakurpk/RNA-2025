Transcriptome-guided and De Novo Annotation of Diplonema Genome
=================================================================

This pipeline performs transcript-guided and de novo transcriptome annotation using GMAP, STAR, StringTie, and GFFCompare.

Requirements:
-------------
- Bash (Linux)
- GMAP
- STAR
- StringTie
- GFFCompare
- AGAT (`agat_sp_add_introns.pl`)

Directory Structure:
--------------------
assembly_output/
├── dna_assembly/
│   └── contigs.fasta
├── rna_assembly/
│   └── transcripts.fasta
└── merged_reads/
    ├── unmerged1.fq
    └── unmerged2.fq

annotation_output/ 

Usage:
------
sh 02_annotation.sh

Steps Performed:
----------------
1. GMAP Annotation
   - Build GMAP index using genome contigs
   - Align transcriptome (`transcripts.fasta`) to genome to produce GFF3 annotation

2. Guided Transcript Assembly (STAR + StringTie)
   - Build STAR genome index using genome and reference GTF
   - Align merged RNA-seq reads
   - Assemble transcripts using StringTie with guidance from the reference

3. De Novo Transcript Assembly (STAR + StringTie)
   - Build STAR index without reference GTF
   - Align reads and assemble transcripts using StringTie

4. Transcript Comparison
   - Use GFFCompare to compare de novo vs guided transcript models

5. Intron Annotation
   - Add intron features to final GTF using AGAT

Output:
-------
- annotation_output/gmap/annotation.gff3 – GMAP alignment output
- annotation_output/guided/stringtie_guided.gtf – Guided transcript annotation
- annotation_output/denovo/stringtie_denovo.gtf – De novo transcript annotation
- annotation_output/comparison/gffcmp.* – Transcript comparison results
- annotation_output/comparison/intron_annotated.gff3 – Final intron-annotated GFF3
