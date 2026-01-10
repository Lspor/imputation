#!/bin/bash

#SBATCH --array=1-23

set -veuo pipefail

# AUTHOR: LAUREN SPOR
# DATE CREATED: AUGUST 28, 2025
# UPDATED: JANUARY 5, 2026

CHR=$SLURM_ARRAY_TASK_ID
if [ $CHR == "23" ]; then
    CHR="X"
fi

# goal: phase array genotypes with reference panel

## Eagle v2.4.1 user manual: https://alkesgroup.broadinstitute.org/Eagle/
## genetic map file pulled from https://alkesgroup.broadinstitute.org/Eagle/downloads/tables/

echo chr $CHR

## FILES:
TARGET=affy/harmonized/harmonized_affy_hg38_chr${CHR}.vcf.gz
REFERENCE=../ref_panel/phased/phased_refpanel_chr${CHR}.bcf.gz
MAP=../ref_panel/aux/genetic_map_hg38_withX.txt.gz
PHASED=affy/phased/phased_affy_hg38_chr${CHR}
FEM=aux/female_affy.ids
MALE=aux/male_affy.ids

eagle \
      --vcfTarget $TARGET \
      --vcfRef $REFERENCE \
      --geneticMapFile $MAP \
      --vcfOutFormat z --outPrefix $PHASED \
      --allowRefAltSwap \
      --numThreads 12
      
bcftools index -t $PHASED.vcf.gz
      
echo Completed phasing chr $CHR

# split chr X
# position reference: https://www.ncbi.nlm.nih.gov/grc/human build GRCh38.p14

# PAR 1: start 10001; end 2781479
# non-PAR: start 2781480; end 155701382
# PAR 2: start 155701383; end 156030895

# Make a non-PAR file for both males & females, separately
# note that the 2010 Affymetrix data does not have any PAR2 SNVs

if [ $CHR == "X" ]; then
  ## PAR1
  bcftools view $PHASED.vcf.gz \
    -r chrX:10001-2781479 \
    -Oz -o ${PHASED}_PAR1.vcf.gz --write-index=tbi

  ## non-PAR: Female
  bcftools view $PHASED.vcf.gz \
    -r chrX:2781480-155701382 \
    -S $FEM \
    -Oz -o ${PHASED}_non-PAR_female.vcf.gz --write-index=tbi

  ## non-PAR: Male
  bcftools view $PHASED.vcf.gz \
    -r chrX:2781480-155701382 \
    -S $MALE \
    -Oz -o ${PHASED}_non-PAR_male.vcf.gz --write-index=tbi

  echo Finished splitting chr X
fi

echo Finished phasing pipeline chr $CHR
