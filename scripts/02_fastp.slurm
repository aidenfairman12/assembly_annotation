#!/usr/bin/env bash

#SBATCH --time=4:00:00
#SBATCH --mem=12G
#SBATCH --cpus-per-task=4
#SBATCH --job-name=fastp_rnaseq
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/fastp_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/fastp_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/fastp_results
mkdir -p ${WORKDIR}/logs

# Check if output directory was created successfully
if [ ! -d "${WORKDIR}/fastp_results" ]; then
    echo "Error: Could not create output directory"
    exit 1
fi

echo "Starting fastp analysis..."
echo "Output directory: ${WORKDIR}/fastp_results"

# Process paired-end RNAseq reads (ERR754081) - filter and trim
echo "Processing paired-end RNAseq reads..."
apptainer exec \
--bind $WORKDIR \
--bind /data/courses/assembly-annotation-course/raw_data \
/containers/apptainer/fastp_0.24.1.sif \
fastp \
--in1 ${WORKDIR}/data/RNAseq_Sha/ERR754081_1.fastq.gz \
--in2 ${WORKDIR}/data/RNAseq_Sha/ERR754081_2.fastq.gz \
--out1 ${WORKDIR}/fastp_results/ERR754081_1_trimmed.fastq.gz \
--out2 ${WORKDIR}/fastp_results/ERR754081_2_trimmed.fastq.gz \
--html ${WORKDIR}/fastp_results/ERR754081_fastp_report.html \
--json ${WORKDIR}/fastp_results/ERR754081_fastp_report.json \
--thread 4 \
--qualified_quality_phred 20 \
--unqualified_percent_limit 30 \
--length_required 50

echo "Fastp paired-end processing completed."

# Process PacBio reads (ERR11437315) - get total number of bases only
echo "Processing PacBio reads for base count..."
apptainer exec \
--bind $WORKDIR \
--bind /data/courses/assembly-annotation-course/raw_data \
/containers/apptainer/fastp_0.24.1.sif \
fastp \
--in1 ${WORKDIR}/data/Co-4/ERR11437315.fastq.gz \
--out1 ${WORKDIR}/fastp_results/ERR11437315_processed.fastq.gz \
--html ${WORKDIR}/fastp_results/ERR11437315_fastp_report.html \
--json ${WORKDIR}/fastp_results/ERR11437315_fastp_report.json \
--thread 4 \
--disable_adapter_trimming \
--disable_quality_filtering \
--disable_length_filtering

echo "Fastp PacBio processing completed."
echo "Check the HTML reports for detailed statistics including total bases."