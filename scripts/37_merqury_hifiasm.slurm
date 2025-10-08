#!/usr/bin/env bash

#SBATCH --time=2:00:00
#SBATCH --mem=16G
#SBATCH --cpus-per-task=4
#SBATCH --job-name=merqury_hifiasm
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/merqury_hifiasm_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/merqury_hifiasm_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directory for this analysis
mkdir -p ${WORKDIR}/merqury_results/hifiasm_analysis
mkdir -p ${WORKDIR}/logs

echo "Starting Merqury analysis for Hifiasm assembly..."
echo "Working directory: ${WORKDIR}"
echo "Meryl database: ${WORKDIR}/merqury_results/hifi_reads.meryl"
echo "Assembly: ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa"
echo "Output directory: ${WORKDIR}/merqury_results/hifiasm_analysis"

# Check if meryl database exists
if [ ! -d "${WORKDIR}/merqury_results/hifi_reads.meryl" ]; then
    echo "Error: Meryl database not found. Please run 35_meryl_db.slurm first."
    exit 1
fi

# Check if Hifiasm assembly exists
if [ ! -f "${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa" ]; then
    echo "Error: Hifiasm assembly not found at ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa"
    exit 1
fi

# Change to output directory (Merqury creates files in current directory)
cd ${WORKDIR}/merqury_results/hifiasm_analysis

echo "Running Merqury analysis..."
echo "Command: merqury.sh ${WORKDIR}/merqury_results/hifi_reads.meryl ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa hifiasm"

# Run Merqury analysis
apptainer exec \
--bind ${WORKDIR} \
--pwd ${WORKDIR}/merqury_results/hifiasm_analysis \
/containers/apptainer/merqury_1.3.sif \
bash -c "export MERQURY=/usr/local/share/merqury && merqury.sh ${WORKDIR}/merqury_results/hifi_reads.meryl ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa hifiasm"

# Check if analysis completed successfully
if [ -f "hifiasm.qv" ] && [ -f "hifiasm.completeness.stats" ]; then
    echo "Merqury analysis completed successfully!"
    echo "Results summary:"
    echo "=================="
    echo "Quality Value (QV):"
    cat hifiasm.qv
    echo ""
    echo "Completeness statistics:"
    cat hifiasm.completeness.stats
    echo ""
    echo "All results saved in: ${WORKDIR}/merqury_results/hifiasm_analysis/"
    echo "Key files:"
    echo "  - hifiasm.qv: Assembly quality value"
    echo "  - hifiasm.completeness.stats: Assembly completeness"
    echo "  - hifiasm.*.png: K-mer plots"
    echo "  - hifiasm.stats: Detailed statistics"
else
    echo "Error: Merqury analysis may have failed"
    echo "Check the error logs and output files"
    ls -la
fi

echo "Merqury analysis for Hifiasm assembly completed."