#!/bin/bash

#SBATCH --array=1-25%5

set -veuo pipefail

# AUTHOR: LAUREN SPOR
# DATE CREATED: AUGUST 28, 2025
# UPDATED: DECEMBER 16, 2025

CHR=$SLURM_ARRAY_TASK_ID
if [ $CHR == "23" ]; then
    CHR="X_PAR1"
elif [ $CHR == "24" ]; then
    CHR="X_non-PAR_female"
elif [ $CHR == "25" ]; then
    CHR="X_non-PAR_male"
fi

echo chromosome $CHR

# goal: impute genotypes using Samoan reference panel
# for autosomes, run the entire chromosome instead of splitting
# do this to avoid accidently splitting large SVs

# impute chrX in different chunks
# note that the Affy array does not have any vars in PAR2, so we will not impute this
# note that the Affy array has few vars in PAR1, so we need to lower the min ratio

## Minimac4 GitHub: https://github.com/statgen/Minimac4

## FILES:
REFERENCE=~/imputation/sv_snv/02_phase_reference/out/phased_refpanel_chr${CHR}.msav
TARGET=affy/phased/phased_affy_hg38_chr${CHR}.vcf.gz
IMPUTED=affy/imputed/imputed_affy_hg38_chr${CHR}.vcf.gz

if [ $CHR == "X_PAR1" ]; then
    RATIO="1e-5"
else
    RATIO="1e-4"
fi

minimac4 \
  $REFERENCE \
  $TARGET \
  --output $IMPUTED \
  --format GT,DS \
  --all-typed-sites \
  --threads 10 \
  --chunk 250000000 \
  --min-ratio $RATIO


bcftools index -t $IMPUTED

echo Completed imputation chr $CHR