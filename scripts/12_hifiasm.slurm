#!/usr/bin/env bash

#SBATCH --time=20:00:00
#SBATCH --mem=64G
#SBATCH --cpus-per-task=16
#SBATCH --job-name=hifiasm_assembly
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/hifiasm_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/hifiasm_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/hifiasm_results
mkdir -p ${WORKDIR}/logs

# Check if output directory was created successfully
if [ ! -d "${WORKDIR}/hifiasm_results" ]; then
    echo "Error: Could not create output directory"
    exit 1
fi

echo "Starting Hifiasm assembly..."
echo "Output directory: ${WORKDIR}/hifiasm_results"
echo "Input file: ${WORKDIR}/data/Co-4/ERR11437315.fastq.gz"

# Run Hifiasm assembly with dual scaffolding
apptainer exec \
--bind $WORKDIR \
--bind /data/courses/assembly-annotation-course/raw_data \
/containers/apptainer/hifiasm_0.25.0.sif \
hifiasm \
-o ${WORKDIR}/hifiasm_results/ERR11437315.asm \
-t 16 \
--dual-scaf \
${WORKDIR}/data/Co-4/ERR11437315.fastq.gz

echo "Hifiasm assembly completed."
echo "Converting GFA to FASTA format..."

# Convert primary contigs GFA to FASTA
if [ -f "${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.gfa" ]; then
    awk '/^S/{print ">"$2;print $3}' ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.gfa > ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa
    echo "Primary contigs converted: ERR11437315.asm.bp.p_ctg.fa"
fi

# Convert alternate contigs GFA to FASTA
if [ -f "${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.a_ctg.gfa" ]; then
    awk '/^S/{print ">"$2;print $3}' ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.a_ctg.gfa > ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.a_ctg.fa
    echo "Alternate contigs converted: ERR11437315.asm.bp.a_ctg.fa"
fi

# Convert dual scaffolds GFA to FASTA (haplotype 1)
if [ -f "${WORKDIR}/hifiasm_results/ERR11437315.asm.dip.hap1.p_ctg.gfa" ]; then
    awk '/^S/{print ">"$2;print $3}' ${WORKDIR}/hifiasm_results/ERR11437315.asm.dip.hap1.p_ctg.gfa > ${WORKDIR}/hifiasm_results/ERR11437315.asm.dip.hap1.p_ctg.fa
    echo "Haplotype 1 scaffolds converted: ERR11437315.asm.dip.hap1.p_ctg.fa"
fi

# Convert dual scaffolds GFA to FASTA (haplotype 2)
if [ -f "${WORKDIR}/hifiasm_results/ERR11437315.asm.dip.hap2.p_ctg.gfa" ]; then
    awk '/^S/{print ">"$2;print $3}' ${WORKDIR}/hifiasm_results/ERR11437315.asm.dip.hap2.p_ctg.gfa > ${WORKDIR}/hifiasm_results/ERR11437315.asm.dip.hap2.p_ctg.fa
    echo "Haplotype 2 scaffolds converted: ERR11437315.asm.dip.hap2.p_ctg.fa"
fi

echo "Hifiasm assembly and conversion completed."
echo "Results available in: ${WORKDIR}/hifiasm_results"
echo "Primary assembly: ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa"
echo "Alternate assembly: ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.a_ctg.fa"
echo "Scaffolded haplotype 1: ${WORKDIR}/hifiasm_results/ERR11437315.asm.dip.hap1.p_ctg.fa"
echo "Scaffolded haplotype 2: ${WORKDIR}/hifiasm_results/ERR11437315.asm.dip.hap2.p_ctg.fa"