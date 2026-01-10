#!/bin/bash

#SBATCH --array=1-23

set -veuo pipefail

# AUTHOR: LAUREN SPOR
# ORIGINAL DATE CREATED: September 3, 2025
# UPDATED: December 22, 2025

CHR=$SLURM_ARRAY_TASK_ID
if [ $CHR == "23" ]; then
    CHR="X"
fi

echo Starting chr $CHR

## GOAL: Phase reference panel for imputation, then compress for imputation
## We will phase with Eagle, then compress with Minimac for imputation with Minimac

## Eagle v2.4.1 user manual: https://alkesgroup.broadinstitute.org/Eagle/
## genetic map file pulled from https://alkesgroup.broadinstitute.org/Eagle/downloads/tables/

## Minimac4 GitHub: https://github.com/statgen/Minimac4
## Minimac4 Documentation: https://genome.sph.umich.edu/wiki/Minimac4_Documentation

## split chrX into 4 parts for imputation
## position reference: https://www.ncbi.nlm.nih.gov/grc/human build GRCh38.p14
  # PAR 1: start 10001; end 2781479
  # non-PAR: start 2781480; end 155701382
  # PAR 2: start 155701383; end 156030895
## Make a non-PAR file for both males & females, separately

## FILES:
REF=sv_snv_1276/sv_snv_chr${CHR}.bcf.gz
MAP=aux/genetic_map_hg38_withX.txt.gz
PHASED=phased/phased_refpanel_chr${CHR}
RENAME_CHR=aux/rename_chr.txt
FEM=aux/female.ids
MALE=aux/male.ids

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


# create alt version for PLINK compatibility when harmonizing target data
## removes the "chr" prefix in the 1st column

bcftools annotate $PHASED.vcf.gz \
    --rename-chrs $RENAME_CHR \
    -Oz -o ${PHASED}_noprefix.vcf.gz \
    --write-index=tbi

echo "Finished creating PLINK-compatible vcf file for chr $CHR"

# compress VCF file to minimac .msav format

if [ $CHR != "X" ]; then
  minimac4 \
    --compress-reference \
    $PHASED.vcf.gz > $PHASED.msav
    
else

  ## PAR1
  bcftools view $PHASED.vcf.gz \
      -r chrX:10001-2781479 \
      -Oz -o ${PHASED}_PAR1.vcf.gz --write-index=tbi
      
  minimac4 \
    --compress-reference \
    ${PHASED}_PAR1.vcf.gz > ${PHASED}_PAR1.msav
  
  ## non-PAR: Female
  bcftools view $PHASED.vcf.gz \
      -r chrX:2781480-155701382 \
      -S $FEM \
      -Oz -o ${PHASED}_non-PAR_female.vcf.gz --write-index=tbi
      
  minimac4 \
    --compress-reference \
    ${PHASED}_non-PAR_female.vcf.gz > ${PHASED}_non-PAR_female.msav
  
  ## non-PAR: Male
  bcftools view $PHASED.vcf.gz \
      -r chrX:2781480-155701382 \
      -S $MALE \
      -Oz -o ${PHASED}_non-PAR_male.vcf.gz --write-index=tbi
      
  minimac4 \
    --compress-reference \
    ${PHASED}_non-PAR_male.vcf.gz > ${PHASED}_non-PAR_male.msav
  
  ## PAR2
  bcftools view $PHASED.vcf.gz \
      -r chrX:155701383-156030895 \
      -Oz -o ${PHASED}_PAR2.vcf.gz --write-index=tbi
  
  minimac4 \
    --compress-reference \
    ${PHASED}_PAR2.vcf.gz > ${PHASED}_PAR2.msav

fi

echo "Finished chr $CHR minimac compression"
