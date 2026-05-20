Base Pairing Probability (BPP) Analysis Pipeline:

This pipeline helps you analyze RNA secondary structure data by calculating the Base Pairing Probability (BPP) across multiple datasets. It reads your input files with RNA sequences and their predicted structures, calculates how much of each sequence is base paired, combines results from all datasets, runs statistical tests to compare them, and creates a clear boxplot visualization.

Input Files
- Files must be tab-separated (*.tsv), without headers, and have two columns:
  1. Sequence or structure ID
  2. A combined string containing the RNA sequence, the secondary structure in dot-bracket notation, and the folding energy—for example:
  NM_001004487_1467-1574   GCGGGACUCAACACCCAGCG...  ((((((....))))))  (-18.90)
- File names should follow this pattern: combined_XXXX_concat_ss.tsv (e.g., combined_1601_concat_ss.tsv).

Output Files:

- bpp_line_boxplot_filtered.pdf — Boxplot showing BPP distributions by dataset
- all_datasets_combined_bpp.tsv — Table with sequences, BPP values, and dataset labels
- bpp_summary_statistics.tsv — Summary stats (mean, median, SD, count) for each dataset
- tukey_hsd_results.tsv — Pairwise Tukey HSD test results (only if ANOVA shows significance)

Requirements
- R (version 4.0 or above recommended)
- R packages: stringr, ggplot2, dplyr, tidyr

If any packages are missing, install them in R using:
install.packages(c("stringr", "ggplot2", "dplyr", "tidyr"))