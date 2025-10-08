#!/usr/bin/env bash

#SBATCH --time=1:00:00
#SBATCH --mem=8G
#SBATCH --cpus-per-task=4
#SBATCH --job-name=mummerplot_lja_ref
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/nucmer/mummerplot_lja_ref_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/nucmer/mummerplot_lja_ref_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

echo "Starting mummerplot: LJA assembly vs Reference genome..."
echo "Working directory: ${WORKDIR}"
echo "Input delta: ${WORKDIR}/nucmer_results/lja_vs_reference/lja_vs_ref.delta"
echo "Output: ${WORKDIR}/nucmer_results/lja_vs_reference/"

# Check if delta file exists
if [ ! -f "${WORKDIR}/nucmer_results/lja_vs_reference/lja_vs_ref.delta" ]; then
    echo "Error: Delta file not found. Please run 41_nucmer_lja_ref.slurm first."
    exit 1
fi

# Change to output directory
cd ${WORKDIR}/nucmer_results/lja_vs_reference

echo "Running mummerplot..."
echo "Command: mummerplot -R -Q --filter -t png --large --layout --fat lja_vs_ref.delta"

# Run mummerplot
apptainer exec \
--bind ${WORKDIR},${WORKDIR}/lja_results_v2 \
--bind /data/courses/assembly-annotation-course/references \
/containers/apptainer/mummer4_gnuplot.sif \
mummerplot \
-R /data/courses/assembly-annotation-course/references/Arabidopsis_thaliana.TAIR10.dna.toplevel.fa \
-Q ${WORKDIR}/lja_results_v2/assembly/assembly.fasta \
--filter \
-t png \
--large \
--layout \
--fat \
lja_vs_ref.delta

# Check if mummerplot completed successfully
if [ -f "out.png" ]; then
    echo "Mummerplot completed successfully!"
    echo "Renaming output file..."
    mv out.png lja_vs_ref_dotplot.png
    echo "Dotplot created: lja_vs_ref_dotplot.png"
    echo "File size:"
    ls -lh lja_vs_ref_dotplot.png
    echo ""
    echo "Additional files created:"
    ls -la *.gp *.fplot *.rplot 2>/dev/null || echo "No additional plot files found"
else
    echo "Error: Mummerplot failed"
    echo "Available files:"
    ls -la
    exit 1
fi

echo "Mummerplot for LJA vs Reference completed."
echo "Dotplot location: ${WORKDIR}/nucmer_results/lja_vs_reference/lja_vs_ref_dotplot.png"