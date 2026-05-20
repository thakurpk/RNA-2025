# Load the required packages
library(Biostrings)
library(ape)

# Function to read sequences from a file, remove the 19th and 20th nucleotides, and print the head
read_sequences <- function(filename) {
  sequences <- read.table(filename, sep = "\t", header = FALSE, stringsAsFactors = FALSE)
  sequences$V2 <- paste0(substr(sequences$V2, 1, 18), substr(sequences$V2, 21, nchar(sequences$V2)))
  cat("Head of sequences after removing 19th and 20th nucleotides:\n")
  cat(head(sequences$V2), "\n")
  return(sequences$V2)
}

# Function to create a PWM from a set of sequences
create_pwm <- function(sequences) {
  # Create a DNAStringSet from the sequences
  dna_strings <- DNAStringSet(sequences)
  
  # Create a PWM from the DNAStringSet
  pwm <- PWM(dna_strings)
  
  return(pwm)
}

# Define filenames and corresponding group names
file_info <- list(
  canonical_1601 = "canonical_3ss_1601.tab",
  non_canonical_1601 = "non_canonical_3ss_1601.tab",
  canonical_1604 = "canonical_3ss_1604.tab",
  non_canonical_1604 = "non_canonical_3ss_1604.tab",
  canonical_1608 = "canonical_3ss_1608.tab",
  non_canonical_1608 = "non_canonical_3ss_1608.tab",
  canonical_1610 = "canonical_3ss_1610.tab",
  non_canonical_1610 = "non_canonical_3ss_1610.tab",
  canonical_1618 = "canonical_3ss_1618.tab",
  non_canonical_1618 = "non_canonical_3ss_1618.tab",
  canonical_1621 = "canonical_3ss_1621.tab",
  non_canonical_1621 = "non_canonical_3ss_1621.tab",
  canonical_dp = "canonical_3ss_dp.tab"  # Add new file
)

# Initialize an empty list to store the PWMs
pwm_list <- list()

# Create PWMs for each group of sequences and store them in the pwm_list
for (group_name in names(file_info)) {
  sequences_filename <- file_info[[group_name]]
  sequences <- read_sequences(sequences_filename)
  pwm_list[[group_name]] <- create_pwm(sequences)
}

# Function to create a phylogenetic tree based on PWMs with node names from file names
create_phylogenetic_tree <- function(pwm_list) {
  # Compute a distance matrix based on the PWMs
  dist_matrix <- matrix(0, nrow = length(pwm_list), ncol = length(pwm_list))
  for (i in 1:length(pwm_list)) {
    for (j in 1:length(pwm_list)) {
      if (i != j) {
        dist_matrix[i, j] <- sum(abs(pwm_list[[i]] - pwm_list[[j]]))
      }
    }
  }
  
  # Perform hierarchical clustering using UPGMA (Unweighted Pair Group Method with Arithmetic Mean)
  tree <- hclust(as.dist(dist_matrix), method = "average")
  
  # Convert the hierarchical clustering result into a phylogenetic tree with node names
  phylo_tree <- as.phylo(tree)
  phylo_tree$tip.label <- names(pwm_list)  # Set node names to file names
  
  return(phylo_tree)
}

# Create the phylogenetic tree
phylogenetic_tree <- create_phylogenetic_tree(pwm_list)

# Plot the phylogenetic tree
plot(phylogenetic_tree, cex = 0.8, main = "Phylogenetic Tree")
write.tree(phylogenetic_tree, file = "phylogenetic_tree_1.newick")
