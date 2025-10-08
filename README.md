# Assembly Annotation Course - Project Directory Structure

This directory contains a comprehensive genome assembly and annotation analysis pipeline for *Arabidopsis thaliana* using multiple assembly approaches and quality assessment tools.

## 📁 Directory Overview

```
/data/users/afairman/assembly_annotation_course/
├── data/                           # Raw input data
├── scripts/                        # SLURM job scripts for all analyses
├── logs/                          # Organized log files from all jobs
├── [assembler]_results/           # Assembly outputs from different tools
├── [analysis]_results/            # Quality assessment and comparison results
└── README.md                      # This documentation
```

## 🧬 Input Data (`data/`)

### Raw Sequencing Data
- **`Co-4/`** - Columbia-4 ecotype genomic data
- **`RNAseq_Sha/`** - RNA-seq data from Shahdara ecotype

## 🔧 Analysis Scripts (`scripts/`)

### Quality Control & Preprocessing
- **`wrapper_fastp.sh`** - Read trimming and quality filtering
- **`wrapper_fastqc.sh`** - Read quality assessment
- **`multiqc.slurm`** - Aggregate quality control reports

### Genome Assembly
- **`hifiasm.slurm`** - HiFi assembly with hifiasm
- **`flye_*.slurm`** - Long-read assembly with Flye
- **`lja_*.slurm`** - LJA (La Jolla Assembler) assembly
- **Trinity scripts** - Transcriptome assembly

### Assembly Quality Assessment
- **`24_busco_*.slurm`** - BUSCO genome completeness analysis
- **`29_quast_*_noref.slurm`** - QUAST quality assessment (no reference)
- **`2*0_quast_*_ref.slurm`** - QUAST quality assessment (with reference)
- **`35_meryl_db.slurm`** - k-mer database creation for Merqury
- **`3*_merqury_*.slurm`** - Merqury k-mer based quality assessment

### Comparative Analysis
- **`4*_nucmer_*.slurm`** - Genome alignment with nucmer
- **`4*_mummerplot_*.slurm`** - Dotplot visualization of alignments

## 📊 Results Directories

### Assembly Outputs

#### `hifiasm_results/`
- **Primary assembly**: `ERR11437315.asm.bp.p_ctg.fa`
- High-quality HiFi PacBio assembly
- Typically produces highly contiguous assemblies

#### `flye_results/`
- **Primary assembly**: `assembly.fasta`
- Long-read assembly optimized for error correction
- Good balance of contiguity and accuracy

#### `lja_results/` ⚠️ **DEPRECATED**
- **Original LJA output**: `assembly/k501/disjointigs.fasta`
- **Status**: Severely fragmented (865,573 sequences, mostly 501bp)
- **Issue**: Causes BUSCO division by zero errors
- **Recommendation**: Use `lja_results_v2/` instead

#### `lja_results_v2/` ✅ **CURRENT**
- **Improved assembly**: `assembly/assembly.fasta`
- **Quality**: 514 contigs, maximum length >23Mb
- **Status**: High quality, suitable for all downstream analyses

#### `trinity_results/`
- **Transcriptome assembly**: `trinity_results.Trinity.fasta`
- **Gene mapping**: `trinity_results.Trinity.fasta.gene_trans_map`
- RNA-seq based transcript assembly

### Quality Assessment Results

#### `busco_results/`
Genome completeness assessment using Brassicales lineage dataset:
- **`busco_flye_local_brassicales/`** - Flye assembly BUSCO results
- **`busco_hifiasm_local_brassicales/`** - Hifiasm assembly BUSCO results
- **`busco_lja_local_brassicales/`** - LJA assembly BUSCO results (updated for v2)
- **`busco_trinity_local_brassicales/`** - Trinity transcriptome BUSCO results

#### `quast_results/`
Assembly statistics and quality metrics:
- Reference-based and reference-free analyses
- Contig statistics, N50 values, misassemblies
- Comparative reports across all assemblies

#### `merqury_results/`
K-mer based quality assessment:
- **`hifi_reads.meryl`** - K-mer database from HiFi reads
- **`[assembler]_analysis/`** - Quality value (QV) and completeness per assembly
- **Key metrics**: Assembly accuracy, k-mer completeness, copy number analysis

### Comparative Analysis Results

#### `nucmer_results/`
Whole-genome alignments between assemblies and reference:
- **`[assembler1]_vs_[assembler2]/`** - Pairwise assembly comparisons
- **`[assembler]_vs_reference/`** - Assembly vs reference alignments
- **`.delta` files** - Alignment coordinates and statistics

#### Pre-processing Results

#### `fastp_results/`
- Trimmed and filtered sequencing reads
- Quality control statistics

#### `fastqc_results/`
- Read quality assessment reports
- Per-base quality scores, adapter content, etc.

#### `jellyfish_results/`
- K-mer counting and analysis
- Genome size estimation and heterozygosity assessment

## 📝 Log Management (`logs/`)

Organized logging system with categorical subdirectories:

```
logs/
├── busco/          # BUSCO analysis logs
├── merqury/        # Merqury quality assessment logs  
├── nucmer/         # Nucmer alignment logs
├── quast/          # QUAST analysis logs
├── other/          # Miscellaneous analysis logs
└── *.out/*.err     # Individual job outputs
```

## 🚀 Analysis Workflow

### 1. Quality Control
```bash
sbatch wrapper_fastqc.sh    # Read quality assessment
sbatch wrapper_fastp.sh     # Read trimming
sbatch multiqc.slurm        # Aggregate reports
```

### 2. Genome Assembly
```bash
sbatch hifiasm.slurm        # HiFi assembly
sbatch flye_assembly.slurm  # Long-read assembly  
sbatch lja_assembly.slurm   # LJA assembly
```

### 3. Assembly Quality Assessment
```bash
# BUSCO completeness
sbatch 24_busco_flye.slurm
sbatch 24_busco_hifiasm.slurm  
sbatch 24_busco_lja.slurm

# QUAST statistics
sbatch 29_quast_*_noref.slurm
sbatch 2*0_quast_*_ref.slurm

# Merqury k-mer analysis
sbatch 35_meryl_db.slurm         # First, create k-mer database
sbatch 36_merqury_flye.slurm     # Then run individual analyses
sbatch 37_merqury_hifiasm.slurm
sbatch 38_merqury_lja.slurm
```

### 4. Comparative Analysis
```bash
# Nucmer alignments (can run in parallel)
sbatch 41_nucmer_lja_ref.slurm
sbatch 46_nucmer_flye_lja.slurm  
sbatch 47_nucmer_hifiasm_lja.slurm

# Mummerplot visualizations (wait for nucmer completion)
sbatch 44_mummerplot_lja_ref.slurm
sbatch 49_mummerplot_flye_lja.slurm
sbatch 410_mummerplot_hifiasm_lja.slurm
```

## ⚠️ Important Notes

### Assembly Status
- **LJA v1**: Original assembly is fragmented and unsuitable for analysis
- **LJA v2**: All scripts updated to use improved assembly from `lja_results_v2/`
- **Current Status**: All analysis scripts use high-quality assemblies

### Dependencies
- **Nucmer → Mummerplot**: Mummerplot scripts require completion of corresponding nucmer jobs
- **Meryl → Merqury**: Merqury analyses require k-mer database from meryl
- **Container Access**: All scripts use apptainer containers with proper bind mounts

### Quality Expectations
- **Hifiasm**: Typically highest contiguity, lowest error rate
- **Flye**: Good balance of contiguity and completeness  
- **LJA v2**: Significantly improved over v1, suitable for comparative analysis

## 📋 Reference Information

- **Target Organism**: *Arabidopsis thaliana*
- **Reference Genome**: TAIR10 (Arabidopsis_thaliana.TAIR10.dna.toplevel.fa)
- **BUSCO Lineage**: brassicales_odb10 (plant-specific gene set)
- **Container System**: Apptainer/Singularity for reproducible analyses

## 🔄 Recent Updates

- **October 2025**: Updated all LJA-related scripts to use `lja_results_v2/assembly/assembly.fasta`
- **Assembly Migration**: Systematic migration from fragmented LJA v1 to high-quality LJA v2
- **Script Validation**: All analysis scripts verified for new assembly paths and container bind mounts

---

*For questions about specific analyses or troubleshooting, refer to the corresponding log files in the `logs/` directory.*