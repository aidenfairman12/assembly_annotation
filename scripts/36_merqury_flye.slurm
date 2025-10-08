#!/usr/bin/env bash

#SBATCH --time=2:00:00
#SBATCH --mem=16G
#SBATCH --cpus-per-task=4
#SBATCH --job-name=merqury_flye
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/merqury_flye_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/merqury_flye_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directory for this analysis
mkdir -p ${WORKDIR}/merqury_results/flye_analysis
mkdir -p ${WORKDIR}/logs

echo "Starting Merqury analysis for Flye assembly..."
echo "Working directory: ${WORKDIR}"
echo "Meryl database: ${WORKDIR}/merqury_results/hifi_reads.meryl"
echo "Assembly: ${WORKDIR}/flye_results/assembly.fasta"
echo "Output directory: ${WORKDIR}/merqury_results/flye_analysis"

# Check if meryl database exists
if [ ! -d "${WORKDIR}/merqury_results/hifi_reads.meryl" ]; then
    echo "Error: Meryl database not found. Please run 35_meryl_db.slurm first."
    exit 1
fi

# Check if Flye assembly exists
if [ ! -f "${WORKDIR}/flye_results/assembly.fasta" ]; then
    echo "Error: Flye assembly not found at ${WORKDIR}/flye_results/assembly.fasta"
    exit 1
fi

# Change to output directory (Merqury creates files in current directory)
cd ${WORKDIR}/merqury_results/flye_analysis

echo "Running Merqury analysis..."
echo "Command: merqury.sh ${WORKDIR}/merqury_results/hifi_reads.meryl ${WORKDIR}/flye_results/assembly.fasta flye"

# Run Merqury analysis
apptainer exec \
--bind ${WORKDIR} \
--pwd ${WORKDIR}/merqury_results/flye_analysis \
/containers/apptainer/merqury_1.3.sif \
bash -c "export MERQURY=/usr/local/share/merqury && merqury.sh ${WORKDIR}/merqury_results/hifi_reads.meryl ${WORKDIR}/flye_results/assembly.fasta flye"

# Check if analysis completed successfully
if [ -f "flye.qv" ] && [ -f "flye.completeness.stats" ]; then
    echo "Merqury analysis completed successfully!"
    echo "Results summary:"
    echo "=================="
    echo "Quality Value (QV):"
    cat flye.qv
    echo ""
    echo "Completeness statistics:"
    cat flye.completeness.stats
    echo ""
    echo "All results saved in: ${WORKDIR}/merqury_results/flye_analysis/"
    echo "Key files:"
    echo "  - flye.qv: Assembly quality value"
    echo "  - flye.completeness.stats: Assembly completeness"
    echo "  - flye.*.png: K-mer plots"
    echo "  - flye.stats: Detailed statistics"
else
    echo "Error: Merqury analysis may have failed"
    echo "Check the error logs and output files"
    ls -la
fi

echo "Merqury analysis for Flye assembly completed."