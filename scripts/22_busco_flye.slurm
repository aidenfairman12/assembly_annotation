#!/usr/bin/env bash

#SBATCH --time=4:00:00
#SBATCH --mem=16G
#SBATCH --cpus-per-task=8
#SBATCH --job-name=busco_flye
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/busco_flye_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/busco_flye_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course
BUSCO_DATASETS=/data/users/afairman/busco_datasets

# Create output directories
mkdir -p ${WORKDIR}/busco_results
mkdir -p ${WORKDIR}/logs

# Check if output directory was created successfully
if [ ! -d "${WORKDIR}/busco_results" ]; then
    echo "Error: Could not create output directory"
    exit 1
fi

echo "Starting BUSCO quality assessment for Flye assembly (local datasets)..."
echo "Output directory: ${WORKDIR}/busco_results"
echo "BUSCO datasets: ${BUSCO_DATASETS}"

# Check if Flye assembly exists
if [ ! -f "${WORKDIR}/flye_results/assembly.fasta" ]; then
    echo "Error: Flye assembly file not found at ${WORKDIR}/flye_results/assembly.fasta"
    exit 1
fi

# Check if local brassicales dataset exists
if [ ! -d "${BUSCO_DATASETS}/lineages/brassicales_odb10" ]; then
    echo "Error: Local brassicales dataset not found at ${BUSCO_DATASETS}/lineages/brassicales_odb10"
    exit 1
fi

echo "Running BUSCO with local brassicales_odb10 lineage on Flye assembly..."
echo "Input file: ${WORKDIR}/flye_results/assembly.fasta"
echo "Local lineage: ${BUSCO_DATASETS}/lineages/brassicales_odb10"

# Run BUSCO assessment using local brassicales lineage
apptainer exec \
--bind $WORKDIR \
--bind $BUSCO_DATASETS \
/containers/apptainer/busco_5.7.1.sif \
busco \
--in ${WORKDIR}/flye_results/assembly.fasta \
--out busco_flye_local_brassicales \
--out_path ${WORKDIR}/busco_results \
--mode genome \
--lineage_dataset brassicales_odb10 \
--download_path $BUSCO_DATASETS \
--offline \
--cpu 8 \
--force

echo "BUSCO assessment for Flye (local) completed."
echo "Results saved in: ${WORKDIR}/busco_results/busco_flye_local_brassicales/"
echo ""
echo "BUSCO Summary for Flye:"
SUMMARY_FILE=$(find ${WORKDIR}/busco_results/busco_flye_local_brassicales/ -name "short_summary.txt" | head -1)
if [ -f "$SUMMARY_FILE" ]; then
    cat "$SUMMARY_FILE"
else
    echo "Summary file not found - check for errors above"
fi