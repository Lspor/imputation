#!/bin/bash

#SBATCH --array=1-23

set -veuo pipefail

## AUTHOR: LAUREN SPOR
## DATE CREATED: SEPT 10, 2025
## DATE UPDATED: JANUARY 5, 2026

## Purpose: check concordance for 9 participants with both WGS and imputed SNVs

CHR=$SLURM_ARRAY_TASK_ID
if [ $CHR == "23" ]; then
    CHR="X"
fi

WGS=~/imputation/samoa/snv/ref_panel/polymorphic/snv_hg38_chr${CHR}.vcf.gz
IMPUTED=affy/imputed/imputed_affy_hg38_chr${CHR}.vcf.gz
PAIRS=aux/pairs.ids
OUTPUT=affy/concordance/geno_check_chr${CHR}

### CONCORDANCE
bcftools gtcheck --genotypes \
    $WGS \
    $IMPUTED \
    --pairs-file $PAIRS \
    -Ot -o $OUTPUT
    
echo finished chr $CHR
