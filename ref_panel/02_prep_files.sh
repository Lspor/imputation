#!/bin/bash

#SBATCH --array=1-23

## AUTHOR: LAUREN SPOR
## DATE CREATED: DEC 19, 2025

set -veuo pipefail

CHR=$SLURM_ARRAY_TASK_ID
if [ $CHR == "23" ]; then
    CHR="X"
fi

## GOAL: Filter SV & SNV data and combine them for reference panel generation

## FILES
SV=sv/sv_filt.vcf.gz
SV_OUT=sv/sv_chr${CHR}.vcf.gz

SNV=~/imputation/samoa/snv/ref_panel/polymorphic/snv_hg38_chr${CHR}.vcf.gz
REHEADER=aux/snv_reheader.ids
ORDER=aux/ordered_subject.ids
SNV_OUT=snv/snv_chr${CHR}.vcf.gz

COMBO=sv_snv_1276/sv_snv_chr${CHR}

## SET TEMP DIRECTORY
# this is for memory during sorting
TEMP=~/archive/tmp

### SVs:

# separate SV file by chromosome

bcftools view $SV \
    -r "chr${CHR}" \
    -Oz -o $SV_OUT --write-index=tbi
    
# number of SVs in this file
bcftools query -f '%POS' $SV_OUT | wc -l


### SNVs:

# reheader SNV file from sample IDs to subject IDs
# Remove the 9 participants without SV data & reorder participants

## EDIT 1/5/26: should add -i 'MAF!=0' argument to bcftools view
## This ensures no monomorphic variants are retained after removing the 9 participants
## I manually confirmed that dropping the 9 participants did not introduce any monomorphic vars

bcftools reheader $SNV \
  -s $REHEADER | \
  bcftools view \
    -S $ORDER \
    -Oz -o $SNV_OUT --write-index=tbi
    
# number of SNVs in this file
bcftools query -f '%POS' $SNV_OUT | wc -l


### Concat SV & SNV Data

bcftools concat $SNV_OUT $SV_OUT -a -Ou | \
    bcftools sort \
        --temp-dir $TEMP \
        -Oz -o $COMBO.vcf.gz --write-index=tbi

echo "Finished concatenating SV & SNV data for chr $CHR"

# save a bcf.gz version for faster phasing

bcftools view $COMBO.vcf.gz \
    -Ob -o $COMBO.bcf.gz --write-index=csi
    
echo Finished chr $CHR
