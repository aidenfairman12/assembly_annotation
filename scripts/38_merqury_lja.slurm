#!/usr/bin/env bash

#SBATCH --time=2:00:00
#SBATCH --mem=16G
#SBATCH --cpus-per-task=4
#SBATCH --job-name=merqury_lja
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/merqury/merqury_lja_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/merqury/merqury_lja_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directory for this analysis
mkdir -p ${WORKDIR}/merqury_results/lja_analysis
mkdir -p ${WORKDIR}/logs

echo "Starting Merqury analysis for LJA assembly..."
echo "Working directory: ${WORKDIR}"
echo "Meryl database: ${WORKDIR}/merqury_results/hifi_reads.meryl"
echo "Assembly: ${WORKDIR}/lja_results_v2/assembly/assembly.fasta"
echo "Output directory: ${WORKDIR}/merqury_results/lja_analysis"

# Check if meryl database exists
if [ ! -d "${WORKDIR}/merqury_results/hifi_reads.meryl" ]; then
    echo "Error: Meryl database not found. Please run 35_meryl_db.slurm first."
    exit 1
fi

# Check if LJA assembly exists
if [ ! -f "${WORKDIR}/lja_results_v2/assembly/assembly.fasta" ]; then
    echo "Error: LJA assembly not found at ${WORKDIR}/lja_results_v2/assembly/assembly.fasta"
    exit 1
fi

# Change to output directory (Merqury creates files in current directory)
cd ${WORKDIR}/merqury_results/lja_analysis

echo "Running Merqury analysis..."
echo "Command: merqury.sh ${WORKDIR}/merqury_results/hifi_reads.meryl ${WORKDIR}/lja_results_v2/assembly/assembly.fasta lja"

# Run Merqury analysis
apptainer exec \
--bind ${WORKDIR},${WORKDIR}/lja_results_v2 \
--pwd ${WORKDIR}/merqury_results/lja_analysis \
/containers/apptainer/merqury_1.3.sif \
bash -c "export MERQURY=/usr/local/share/merqury && merqury.sh ${WORKDIR}/merqury_results/hifi_reads.meryl ${WORKDIR}/lja_results_v2/assembly/assembly.fasta lja"

# Check if analysis completed successfully
if [ -f "lja.qv" ] && [ -f "lja.completeness.stats" ]; then
    echo "Merqury analysis completed successfully!"
    echo "Results summary:"
    echo "=================="
    echo "Quality Value (QV):"
    cat lja.qv
    echo ""
    echo "Completeness statistics:"
    cat lja.completeness.stats
    echo ""
    echo "All results saved in: ${WORKDIR}/merqury_results/lja_analysis/"
    echo "Key files:"
    echo "  - lja.qv: Assembly quality value"
    echo "  - lja.completeness.stats: Assembly completeness"
    echo "  - lja.*.png: K-mer plots"
    echo "  - lja.stats: Detailed statistics"
else
    echo "Error: Merqury analysis may have failed"
    echo "Check the error logs and output files"
    ls -la
fi

echo "Merqury analysis for LJA assembly completed."