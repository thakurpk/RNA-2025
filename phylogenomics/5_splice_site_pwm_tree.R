# Load required packages
library(Biostrings)
library(ape)

# Function to read 5'ss sequences and remove the 4th and 5th bases (donor dinucleotide)
read_5ss_sequences <- function(filename) {
  sequences <- read.table(filename, sep = "\t", header = FALSE, stringsAsFactors = FALSE)
  
  # Remove the 4th and 5th nucleotides (positions 4-5 out of 12)
  # Sequence: 3 exonic (1-3), donor dinucleotide (4-5), 7 intronic (6-12)
  sequences$V2 <- paste0(substr(sequences$V2, 1, 3), substr(sequences$V2, 6, nchar(sequences$V2)))
  
  cat("Head of sequences after removing 4th and 5th nucleotides:\n")
  cat(head(sequences$V2), "\n")
  
  return(sequences$V2)
}

# Function to create a PWM
create_pwm <- function(sequences) {
  dna_strings <- DNAStringSet(sequences)
  pwm <- PWM(dna_strings)
  return(pwm)
}

# Define input files (5'ss sequences with 3 exonic + 9 intronic bases)
file_info <- list(
  canonical_1601 = "canonical_5ss_1601.tab",
  non_canonical_1601 = "non_canonical_5ss_1601.tab",
  canonical_1604 = "canonical_5ss_1604.tab",
  non_canonical_1604 = "non_canonical_5ss_1604.tab",
  canonical_1608 = "canonical_5ss_1608.tab",
  non_canonical_1608 = "non_canonical_5ss_1608.tab",
  canonical_1610 = "canonical_5ss_1610.tab",
  non_canonical_1610 = "non_canonical_5ss_1610.tab",
  canonical_1618 = "canonical_5ss_1618.tab",
  non_canonical_1618 = "non_canonical_5ss_1618.tab",
  canonical_1621 = "canonical_5ss_1621.tab",
  non_canonical_1621 = "non_canonical_5ss_1621.tab",
  canonical_dp     = "canonical_5ss_dp.tab"
)

# Store PWMs
pwm_list <- list()

# Process each file
for (group_name in names(file_info)) {
  file <- file_info[[group_name]]
  seqs <- read_5ss_sequences(file)
  pwm_list[[group_name]] <- create_pwm(seqs)
}

# Function to create a phylogenetic tree from PWMs
create_phylogenetic_tree <- function(pwm_list) {
  n <- length(pwm_list)
  dist_matrix <- matrix(0, nrow = n, ncol = n)
  
  for (i in 1:n) {
    for (j in 1:n) {
      if (i != j) {
        dist_matrix[i, j] <- sum(abs(pwm_list[[i]] - pwm_list[[j]]))
      }
    }
  }
  
  tree <- hclust(as.dist(dist_matrix), method = "average")
  phylo_tree <- as.phylo(tree)
  phylo_tree$tip.label <- names(pwm_list)
  return(phylo_tree)
}

# Generate and plot tree
phylogenetic_tree <- create_phylogenetic_tree(pwm_list)
plot(phylogenetic_tree, cex = 0.8, main = "5' Splice Site Phylogenetic Tree (w/o donor dinucleotide)")
write.tree(phylogenetic_tree, file = "phylogenetic_tree_5ss.newick")
