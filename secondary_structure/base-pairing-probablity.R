# Load necessary libraries
library(stringr)
library(ggplot2)
library(dplyr)
library(tidyr)

# Function to process a single file and calculate BPP
process_file <- function(filename) {
  # Read tab-separated file: 2 columns without header (id, combined sequence+structure+energy)
  data <- read.table(filename, sep="\t", header=FALSE, stringsAsFactors=FALSE, col.names = c("id", "combined"))
  
  # Parse the combined column using regex: sequence (letters and '-') + structure (dots and parentheses) + energy in parentheses
  parsed <- str_match(data$combined, "^([A-Za-z-]+)([().]+)\\s+\\(\\s*(-?\\d+\\.?\\d*)\\)$")
  
  # Create data frame with separated fields
  df <- data.frame(
    id = data$id,
    seq = parsed[,2],
    ss = parsed[,3],
    energy = as.numeric(parsed[,4]),
    stringsAsFactors = FALSE
  )
  
  # Calculate Base Pairing Probability (BPP)
  df <- df %>%
    mutate(
      clean_seq = str_replace_all(seq, "-", ""),     # remove hyphens if any
      total_bases = nchar(clean_seq),
      unpaired_bases = str_count(ss, "\\."),
      bpp = (total_bases - unpaired_bases) / total_bases
    ) %>%
    select(-clean_seq, -total_bases, -unpaired_bases)
  
  return(df)
}

# List of input files (adjust file names as needed)
file_list <- c(
  "combined_1601_concat_ss.tsv",
  "combined_1604_concat_ss.tsv",
  "combined_1608_concat_ss.tsv",
  "combined_1610_concat_ss.tsv",
  "combined_1618_concat_ss.tsv",
  "combined_1621_concat_ss.tsv"
)

# Dataset metadata: numeric ID, label, and colors for plots
dataset_mapping <- data.frame(
  file = file_list,
  dataset_num = sub("combined_|_concat_ss\\.tsv", "", file_list),
  label = c('d1601', 'e1604', 'f1608', 'a1610', 'c1618', 'b1621'),
  color = c('#008176', '#666666', '#ff860d', '#c1272d', '#eecc16', '#0000a7'),
  stringsAsFactors = FALSE
)

# Process all files and store results with dataset metadata
all_results <- lapply(file_list, process_file)

# Name results by dataset_num for easier access
names(all_results) <- dataset_mapping$dataset_num

# Combine all datasets into one data frame with label and color
combined_data <- bind_rows(lapply(names(all_results), function(ds_num) {
  df <- all_results[[ds_num]]
  df %>% 
    mutate(
      dataset_num = ds_num,
      dataset_label = factor(dataset_mapping$label[dataset_mapping$dataset_num == ds_num],
                             levels = c('a1610', 'b1621', 'c1618', 'd1601', 'e1604', 'f1608')),
      dataset_color = dataset_mapping$color[dataset_mapping$dataset_num == ds_num]
    )
}))

# Plot Base Pairing Probability by dataset label (colored boxplot)
bpp_plot <- ggplot(combined_data, aes(x = dataset_label, y = bpp, color = dataset_label)) +
  geom_boxplot(
    notch = TRUE,
    size = 0.8,
    fill = NA,
    outlier.color = "black",
    fatten = 2,
    outlier.shape = NA
  ) +
  scale_color_manual(values = setNames(dataset_mapping$color, dataset_mapping$label)) +
  coord_cartesian(ylim = c(0, 1)) +  # BPP between 0 and 1
  theme_classic() +
  labs(x = "Dataset", y = "Base Pairing Probability (BPP)") +
  theme(
    legend.position = "none",
    axis.text.x = element_text(angle = 45, hjust = 1, size = 12),
    panel.border = element_rect(color = "black", fill = NA, size = 0.5)
  )

# Display the plot
print(bpp_plot)

# Save plot to PDF file
ggsave("bpp_line_boxplot_filtered.pdf", plot = bpp_plot, width = 8, height = 6, dpi = 300)

# Perform ANOVA test for differences between datasets
anova_result <- aov(bpp ~ dataset_label, data = combined_data)
anova_summary <- summary(anova_result)
print(anova_summary)

# If ANOVA is significant, perform Tukey's HSD test and save results
if (anova_summary[[1]]$`Pr(>F)`[1] < 0.05) {
  tukey_results <- TukeyHSD(anova_result)
  write.table(tukey_results$dataset_label, "tukey_hsd_results.tsv", sep = "\t", quote = FALSE, row.names = TRUE, col.names = NA)
}

# Save combined dataset with BPP values
write.table(combined_data, "all_datasets_combined_bpp.tsv", sep = "\t", quote = FALSE, row.names = FALSE)

# Calculate summary statistics per dataset
summary_stats <- combined_data %>%
  group_by(dataset_label) %>%
  summarise(
    mean_bpp = mean(bpp, na.rm = TRUE),
    median_bpp = median(bpp, na.rm = TRUE),
    sd_bpp = sd(bpp, na.rm = TRUE),
    n = n()
  )

# Save summary statistics to TSV
write.table(summary_stats, "bpp_summary_statistics.tsv", sep = "\t", quote = FALSE, row.names = FALSE)

