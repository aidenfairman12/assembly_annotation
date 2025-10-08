#!/usr/bin/env bash

#SBATCH --time=2:00:00
#SBATCH --mem=8G
#SBATCH --cpus-per-task=4
#SBATCH --job-name=quast_hifiasm_noref
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/quast_hifiasm_noref_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/quast_hifiasm_noref_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/quast_results
mkdir -p ${WORKDIR}/logs

# Check if output directory was created successfully
if [ ! -d "${WORKDIR}/quast_results" ]; then
    echo "Error: Could not create output directory"
    exit 1
fi

echo "Starting QUAST assessment for Hifiasm assembly (without reference)..."
echo "Output directory: ${WORKDIR}/quast_results"

# Check if Hifiasm assembly exists
if [ ! -f "${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa" ]; then
    echo "Error: Hifiasm assembly file not found at ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa"
    exit 1
fi

echo "Running QUAST without reference on Hifiasm assembly..."
echo "Input file: ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa"

# Run QUAST assessment without reference
echo "About to run QUAST command..."
echo "Container path: /containers/apptainer/quast_5.2.0.sif"
echo "Command will be:"
echo "quast.py --output-dir ${WORKDIR}/quast_results/hifiasm_no_reference --threads 4 --eukaryote --large --est-ref-size 135000000 --labels Hifiasm_Assembly ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa"

apptainer exec \
--bind $WORKDIR \
/containers/apptainer/quast_5.2.0.sif \
quast.py \
--output-dir ${WORKDIR}/quast_results/hifiasm_no_reference \
--threads 4 \
--eukaryote \
--large \
--est-ref-size 135000000 \
--labels "Hifiasm_Assembly" \
${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa

# Check if QUAST actually created output
if [ -d "${WORKDIR}/quast_results/hifiasm_no_reference" ] && [ -f "${WORKDIR}/quast_results/hifiasm_no_reference/report.html" ]; then
    echo "QUAST output confirmed: report.html exists"
else
    echo "ERROR: QUAST did not create expected output files"
    ls -la ${WORKDIR}/quast_results/
fi

echo "QUAST assessment for Hifiasm (no reference) completed."
echo "Results saved in: ${WORKDIR}/quast_results/hifiasm_no_reference/"
echo "View the report: ${WORKDIR}/quast_results/hifiasm_no_reference/report.html"