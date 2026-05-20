Splice Site Sequence Analysis
=============================

This script extracts 5′ and 3′ splice site sequences from annotated introns and generates sequence logos using WebLogo.

Requirements:
-------------
- Bash (Linux)
- BEDTools
- WebLogo (CLI)

Input Files:
------------
- annotation_output/comparison/intron_annotated.gff3 – GFF3 file containing annotated introns
- assembly_output/dna_assembly/contigs.fasta – Genome FASTA file

Usage:
------
sh 03_splice_analysis.sh

Steps Performed:
----------------
1. Extract 5′ Splice Site Coordinates
   - From intron GFF3, extract regions with 3 bp of exon + 6 bp of intron

2. Extract 3′ Splice Site Coordinates
   - From intron GFF3, extract regions with 20 bp of intron + 3 bp of exon

3. Extract Sequences Using BEDTools
   - Use BEDTools `getfasta` to retrieve sequences from genome FASTA

4. Generate Sequence Logos
   - Create WebLogos for 5′ and 3′ splice site sequences (PDF output)

Output:
-------
- splice_sites/5ss.fa – Extracted 5′SS sequences
- splice_sites/3ss.fa – Extracted 3′SS sequences
- splice_sites/5ss_logo.pdf – WebLogo for 5′SS
- splice_sites/3ss_logo.pdf – WebLogo for 3′SS

Example:
--------
sh 03_splice_analysis.sh

Notes:
------
- Make sure WebLogo is installed and in your PATH.
- BEDTools should be version ≥2.27.
