#!/usr/bin/env bash

#SBATCH --time=6:00:00
#SBATCH --mem=32G
#SBATCH --cpus-per-task=8
#SBATCH --job-name=meryl_db
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/meryl_db_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/meryl_db_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/merqury_results
mkdir -p ${WORKDIR}/logs

echo "Starting meryl database creation for HiFi reads..."
echo "Working directory: ${WORKDIR}"
echo "Input file: /data/courses/assembly-annotation-course/raw_data/Co-4/ERR11437315.fastq.gz"
echo "Output database: ${WORKDIR}/merqury_results/hifi_reads.meryl"

# Check if input file exists
if [ ! -f "/data/courses/assembly-annotation-course/raw_data/Co-4/ERR11437315.fastq.gz" ]; then
    echo "Error: HiFi reads file not found"
    exit 1
fi

# Create meryl database for HiFi reads
echo "Creating meryl database with k-mer size 21..."
echo "This may take several hours for large read files..."

apptainer exec \
--bind ${WORKDIR} \
--bind /data/courses/assembly-annotation-course/raw_data \
/containers/apptainer/merqury_1.3.sif \
meryl k=21 count output ${WORKDIR}/merqury_results/hifi_reads.meryl /data/courses/assembly-annotation-course/raw_data/Co-4/ERR11437315.fastq.gz

# Check if meryl database was created successfully
if [ -d "${WORKDIR}/merqury_results/hifi_reads.meryl" ]; then
    echo "Meryl database created successfully!"
    echo "Database location: ${WORKDIR}/merqury_results/hifi_reads.meryl"
    echo "Database size:"
    du -sh ${WORKDIR}/merqury_results/hifi_reads.meryl
else
    echo "Error: Meryl database creation failed"
    exit 1
fi

echo "Meryl database creation completed."
echo "You can now run Merqury analysis scripts."