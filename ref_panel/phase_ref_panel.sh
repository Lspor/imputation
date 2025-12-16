#!/bin/bash

#SBATCH --array=1-22

set -veuo pipefail

# AUTHOR: LAUREN SPOR
# DATE: September 3, 2025
# UPDATED: 12/16/2025

CHR=$SLURM_ARRAY_TASK_ID

echo Starting chr $CHR

## PURPOSE: Phase reference panel for imputation, then compress for imputation

## Eagle v2.4.1 user manual: https://alkesgroup.broadinstitute.org/Eagle/
## genetic map file pulled from https://alkesgroup.broadinstitute.org/Eagle/downloads/tables/

## Minimac4 GitHub: https://github.com/statgen/Minimac4
## Minimac4 Documentation: https://genome.sph.umich.edu/wiki/Minimac4_Documentation

## FILES:
REF=~/imputation/sv_snv/01_wgs/out/sv_snv_1276/sv_snv_chr${CHR}.vcf.gz
MAP=genetic_map_hg38_withX.txt.gz
PHASED=out/phased_refpanel_chr${CHR}
RENAME_CHR=rename_chr.txt

# phase data
# works faster if $REF is a .bcf.gz file compared to .vcf.gz
eagle --vcf $REF \
      --geneticMapFile $MAP \
      --vcfOutFormat z --outPrefix $PHASED \
      --numThreads 12

bcftools index -t $PHASED.vcf.gz

echo Finished phasing chr $CHR


# create alt bcf.gz version for faster phasing with target file
## bcf is faster than bcf.gz but takes up more storage

bcftools view $PHASED.vcf.gz \
    -Ob -o $PHASED.bcf.gz --write-index=csi

echo Finished creating bcf.gz version chr $CHR


# create alt version for plink
## removes the "chr" prefix in the 1st column

bcftools annotate $PHASED.vcf.gz \
    --rename-chrs $RENAME_CHR \
    -Oz -o ${PHASED}_noprefix.vcf.gz \
    --write-index=tbi

echo "Finished creating PLINK-compatible vcf file for chr $CHR"


# compress VCF file to minimac .msav format
minimac4 \
  --compress-reference \
  $PHASED.vcf.gz > $PHASED.msav

echo Finished minimac compression chromosome $CHR
