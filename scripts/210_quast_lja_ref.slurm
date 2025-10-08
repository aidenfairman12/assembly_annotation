#!/usr/bin/env bash

#SBATCH --time=3:00:00
#SBATCH --mem=12G
#SBATCH --cpus-per-task=4
#SBATCH --job-name=quast_lja_ref
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/quast/quast_lja_ref_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/quast/quast_lja_ref_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/quast_results
mkdir -p ${WORKDIR}/logs

# Check if output directory was created successfully
if [ ! -d "${WORKDIR}/quast_results" ]; then
    echo "Error: Could not create output directory"
    exit 1
fi

echo "Starting QUAST assessment for LJA assembly (with reference)..."
echo "Output directory: ${WORKDIR}/quast_results"

# Check if LJA assembly exists
if [ ! -f "${WORKDIR}/lja_results_v2/assembly/assembly.fasta" ]; then
    echo "Error: LJA assembly file not found at ${WORKDIR}/lja_results_v2/assembly/assembly.fasta"
    exit 1
fi

echo "Running QUAST with Arabidopsis thaliana reference on LJA assembly..."
echo "Input file: ${WORKDIR}/lja_results_v2/assembly/assembly.fasta"
echo "Reference: /data/courses/assembly-annotation-course/references/Arabidopsis_thaliana.TAIR10.dna.toplevel.fa"
echo "Annotation: /data/courses/assembly-annotation-course/references/Arabidopsis_thaliana.TAIR10.57.gff3"

# Run QUAST assessment with reference
echo "About to run QUAST command with reference..."
echo "Container path: /containers/apptainer/quast_5.2.0.sif"
echo "Command will be:"
echo "quast.py --output-dir ${WORKDIR}/quast_results/lja_with_reference --reference /data/courses/assembly-annotation-course/references/Arabidopsis_thaliana.TAIR10.dna.toplevel.fa --features /data/courses/assembly-annotation-course/references/Arabidopsis_thaliana.TAIR10.57.gff3 --threads 4 --eukaryote --large --labels LJA_Assembly ${WORKDIR}/lja_results_v2/assembly/assembly.fasta"

apptainer exec \
--bind $WORKDIR \
--bind /data/courses/assembly-annotation-course/references \
/containers/apptainer/quast_5.2.0.sif \
quast.py \
--output-dir ${WORKDIR}/quast_results/lja_with_reference \
--reference /data/courses/assembly-annotation-course/references/Arabidopsis_thaliana.TAIR10.dna.toplevel.fa \
--features /data/courses/assembly-annotation-course/references/Arabidopsis_thaliana.TAIR10.57.gff3 \
--threads 4 \
--eukaryote \
--large \
--labels "LJA_Assembly" \
${WORKDIR}/lja_results_v2/assembly/assembly.fasta

# Check if QUAST actually created output
if [ -d "${WORKDIR}/quast_results/lja_with_reference" ] && [ -f "${WORKDIR}/quast_results/lja_with_reference/report.html" ]; then
    echo "QUAST output confirmed: report.html exists"
else
    echo "ERROR: QUAST did not create expected output files"
    ls -la ${WORKDIR}/quast_results/
fi

echo "QUAST assessment for LJA (with reference) completed."
echo "Results saved in: ${WORKDIR}/quast_results/lja_with_reference/"
echo "View the report: ${WORKDIR}/quast_results/lja_with_reference/report.html"