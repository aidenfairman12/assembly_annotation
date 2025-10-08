#!/usr/bin/env bash

#SBATCH --time=10:00:00
#SBATCH --mem=40G
#SBATCH --cpus-per-task=4
#SBATCH --job-name=jellyfish_kmer
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/jellyfish_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/jellyfish_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/jellyfish_results
mkdir -p ${WORKDIR}/logs

# Check if output directory was created successfully
if [ ! -d "${WORKDIR}/jellyfish_results" ]; then
    echo "Error: Could not create output directory"
    exit 1
fi

echo "Starting jellyfish k-mer counting..."
echo "Output directory: ${WORKDIR}/jellyfish_results"

# Count k-mers using jellyfish count
# Using process substitution with zcat to handle compressed files
# Use fastp-trimmed reads for paired-end data, raw PacBio reads for long reads
echo "Counting 21-mers in fastp-processed paired-end reads and raw PacBio reads..."
apptainer exec \
--bind $WORKDIR \
--bind /data/courses/assembly-annotation-course/raw_data \
/containers/apptainer/jellyfish-2.2.6--0.sif \
jellyfish count \
-C \
-m 21 \
-s 5G \
-t 4 \
-o ${WORKDIR}/jellyfish_results/reads.jf \
<(zcat ${WORKDIR}/fastp_results/ERR754081_1_trimmed.fastq.gz) \
<(zcat ${WORKDIR}/fastp_results/ERR754081_2_trimmed.fastq.gz) \
<(zcat ${WORKDIR}/data/Co-4/ERR11437315.fastq.gz)

echo "K-mer counting completed."

# Create histogram from k-mer counts
echo "Creating k-mer histogram..."
apptainer exec \
--bind $WORKDIR \
--bind /data/courses/assembly-annotation-course/raw_data \
/containers/apptainer/jellyfish-2.2.6--0.sif \
jellyfish histo \
${WORKDIR}/jellyfish_results/reads.jf \
> ${WORKDIR}/jellyfish_results/reads_kmer_histogram.txt

echo "K-mer histogram created: ${WORKDIR}/jellyfish_results/reads_kmer_histogram.txt"

# Display some statistics
echo "Jellyfish k-mer analysis completed."
echo "Files created:"
echo "  - K-mer database: ${WORKDIR}/jellyfish_results/reads.jf"
echo "  - Histogram: ${WORKDIR}/jellyfish_results/reads_kmer_histogram.txt"
echo ""
echo "First 10 lines of histogram:"
head -10 ${WORKDIR}/jellyfish_results/reads_kmer_histogram.txt