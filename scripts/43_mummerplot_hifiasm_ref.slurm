#!/usr/bin/env bash

#SBATCH --time=1:00:00
#SBATCH --mem=8G
#SBATCH --cpus-per-task=4
#SBATCH --job-name=mummerplot_hifiasm_ref
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/mummerplot_hifiasm_ref_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/mummerplot_hifiasm_ref_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

echo "Starting mummerplot: Hifiasm assembly vs Reference genome..."
echo "Working directory: ${WORKDIR}"
echo "Input delta: ${WORKDIR}/nucmer_results/hifiasm_vs_reference/hifiasm_vs_ref.delta"
echo "Output: ${WORKDIR}/nucmer_results/hifiasm_vs_reference/"

# Check if delta file exists
if [ ! -f "${WORKDIR}/nucmer_results/hifiasm_vs_reference/hifiasm_vs_ref.delta" ]; then
    echo "Error: Delta file not found. Please run 40_nucmer_hifiasm_ref.slurm first."
    exit 1
fi

# Change to output directory
cd ${WORKDIR}/nucmer_results/hifiasm_vs_reference

echo "Running mummerplot..."
echo "Command: mummerplot -R -Q --filter -t png --large --layout --fat hifiasm_vs_ref.delta"

# Run mummerplot
apptainer exec \
--bind ${WORKDIR} \
--bind /data/courses/assembly-annotation-course/references \
/containers/apptainer/mummer4_gnuplot.sif \
mummerplot \
-R /data/courses/assembly-annotation-course/references/Arabidopsis_thaliana.TAIR10.dna.toplevel.fa \
-Q ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa \
--filter \
-t png \
--large \
--layout \
--fat \
hifiasm_vs_ref.delta

# Check if mummerplot completed successfully
if [ -f "out.png" ]; then
    echo "Mummerplot completed successfully!"
    echo "Renaming output file..."
    mv out.png hifiasm_vs_ref_dotplot.png
    echo "Dotplot created: hifiasm_vs_ref_dotplot.png"
    echo "File size:"
    ls -lh hifiasm_vs_ref_dotplot.png
    echo ""
    echo "Additional files created:"
    ls -la *.gp *.fplot *.rplot 2>/dev/null || echo "No additional plot files found"
else
    echo "Error: Mummerplot failed"
    echo "Available files:"
    ls -la
    exit 1
fi

echo "Mummerplot for Hifiasm vs Reference completed."
echo "Dotplot location: ${WORKDIR}/nucmer_results/hifiasm_vs_reference/hifiasm_vs_ref_dotplot.png"