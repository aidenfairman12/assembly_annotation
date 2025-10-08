#!/usr/bin/env bash

#SBATCH --time=6:00:00
#SBATCH --mem=8G
#SBATCH --cpus-per-task=2
#SBATCH --job-name=fastqc_rnaseq
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/fastqc_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/fastqc_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/fastqc_results
mkdir -p ${WORKDIR}/logs

# Check if output directory was created successfully
if [ ! -d "${WORKDIR}/fastqc_results" ]; then
    echo "Error: Could not create output directory"
    exit 1
fi

echo "Starting FastQC analysis..."
echo "Output directory: ${WORKDIR}/fastqc_results"

apptainer exec \
--bind $WORKDIR \
--bind /data/courses/assembly-annotation-course/raw_data \
/containers/apptainer/fastqc-0.12.1.sif \
fastqc \
--outdir ${WORKDIR}/fastqc_results \
--threads 2 \
${WORKDIR}/data/Co-4/ERR11437315.fastq.gz \
${WORKDIR}/data/RNAseq_Sha/ERR754081_1.fastq.gz \
${WORKDIR}/data/RNAseq_Sha/ERR754081_2.fastq.gz
