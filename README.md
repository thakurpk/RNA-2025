# Splice Site Diversity and Abundance of Noncanonical Introns in Diplonemids

This repository hosts the specialized computational pipelines, shell automation workflows, and R phylogenomics scripts utilized in our publication investigating noncanonical splicing mechanics in Euglenozoa.

## 📖 Official Publication Citation
> Thakur PK, Butenko A, Karásek F, Svobodová M, Faktorová D, Pavlisková H, Varga V, Horák A, Lukeš J, Staněk D. **Splice site diversity and abundance of noncanonical introns in diplonemids (Diplonemea, Euglenozoa).** *RNA*. 2025 Nov 17;31(12):1826-1840.  
> **DOI:** [10.1261/rna.080641.125](https://doi.org/10.1261/rna.080641.125) | **PMID:** 41027712 | **PMCID:** PMC12621601

---

## 📂 Repository Architecture

* **`genome_assembly_annotation/`**
  * `01_preprocess_assembly.sh`: Quality control and pre-processing pipeline for diplonemid genomic assemblies.
  * `02_annotation_comparison.sh`: Comparative alignment parsing scripts across variant annotations.
  * `03_splice_analysis.sh`: Targeted extraction of splicing coordinate footprints.
  * `Intron_identification_workflow.pdf`: Visual algorithmic schematic mapping the target logic.
* **`secondary_structure/`**
  * `base-pairing-probability.R`: Processes base-pairing probability (BPP) matrices to evaluate target fold structures around atypical junctions.
* **`phylogenomics/`**
  * `3_splice_site_pwm_tree.R`: Generates position weight matrix (PWM) tree evaluations for 3' boundary variations.
  * `5_splice_site_pwm_tree.R`: Generates position weight matrix (PWM) tree evaluations for 5' boundary variations.
* **`paper/`**
  * Contains copy of abstract specifications and structural publication print layout (`RNA_2025_Thakur.pdf`).
