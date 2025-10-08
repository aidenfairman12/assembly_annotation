#!/usr/bin/env bash

#SBATCH --time=4:00:00
#SBATCH --mem=16G
#SBATCH --cpus-per-task=8
#SBATCH --job-name=busco_hifiasm
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/busco_hifiasm_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/busco_hifiasm_%j.err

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

echo "Starting BUSCO quality assessment for Hifiasm assembly (local datasets)..."
echo "Output directory: ${WORKDIR}/busco_results"
echo "BUSCO datasets: ${BUSCO_DATASETS}"

# Check if Hifiasm assembly exists
if [ ! -f "${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa" ]; then
    echo "Error: Hifiasm assembly file not found at ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa"
    exit 1
fi

# Verify BUSCO dataset exists
DATASET_PATH="${BUSCO_DATASETS}/lineages/brassicales_odb10"
if [ ! -d "$DATASET_PATH" ]; then
    echo "Error: BUSCO dataset not found at $DATASET_PATH"
    echo "Please ensure brassicales_odb10 dataset is available"
    exit 1
fi

echo "Running BUSCO with local brassicales_odb10 lineage on Hifiasm assembly..."
echo "Input file: ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa"
echo "Local lineage: ${BUSCO_DATASETS}/brassicales_odb10"

# Run BUSCO assessment using local brassicales lineage
apptainer exec \
--bind $WORKDIR \
--bind $BUSCO_DATASETS \
/containers/apptainer/busco_5.7.1.sif \
busco \
--in ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa \
--out busco_hifiasm_local_brassicales \
--out_path ${WORKDIR}/busco_results \
--mode genome \
--lineage_dataset ${BUSCO_DATASETS}/brassicales_odb10 \
--offline \
--cpu 8 \
--force

echo "BUSCO assessment for Hifiasm (local) completed."
echo "Results saved in: ${WORKDIR}/busco_results/busco_hifiasm_local_brassicales/"
echo ""
echo "BUSCO Summary for Hifiasm:"
SUMMARY_FILE=$(find ${WORKDIR}/busco_results/busco_hifiasm_local_brassicales/ -name "short_summary.txt" | head -1)
if [ -f "$SUMMARY_FILE" ]; then
    cat "$SUMMARY_FILE"
else
    echo "Summary file not found - check for errors above"
fi