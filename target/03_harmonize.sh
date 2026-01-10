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

# goal: harmonize array data (target) with sequenced data (ref panel)
# perform separately for data gathered on different arrays

echo Starting chr $CHR

## GenotypeHarmonizer GitHub & Documentation: https://github.com/molgenis/systemsgenetics/wiki/Genotype-Harmonizer
## GenotypeHarmonizer Article: https://bmcresnotes.biomedcentral.com/articles/10.1186/1756-0500-7-901
## MAF Align chosen using exact binomial test for 99% CI

## pull UCSC fasta files beforehand to fix strand issues after converting from PLINK to VCF
## https://hgdownload.soe.ucsc.edu/goldenPath/hg38/chromosomes/

## use files previously created in the ref_panel folder
## array data is from dbGaP


## FILES:
ARRAY=/home/jnc35/affy_genotyped_data/hg38/hg38-with-rs373863828/samoa-hg38
REF_PARTICIPANTS=../ref_panel/aux/plink.ids
TARGET=affy/array/array_affy_hg38_chr${CHR}
REFERENCE=../ref_panel/phased/phased_refpanel_chr${CHR}_noprefix.vcf.gz
HARMONIZED=affy/harmonized/harmonized_affy_hg38_chr${CHR}
RENAME=aux/rename_chr_flipped.txt
FASTA=hg38_fasta/chr${CHR}.fa

# using the Affymetrix 6.0 array data:
## separate file by chromosome (X listed as 23)
## remove sequenced participants who are part of reference panel


if [ $CHR == "X" ]; then
    plink --bfile $ARRAY \
        --chr 23 \
        --remove $REF_PARTICIPANTS \
        --make-bed --out $TARGET
else
    plink --bfile $ARRAY \
        --chr $CHR \
        --remove $REF_PARTICIPANTS \
        --make-bed --out $TARGET
fi
    
echo Finished splitting plink file chr $CHR


# harmonize array data with ref panel
# use harmonized vcf file without "chr" prefix
# otherwise it will show no matches

GenotypeHarmonizer.sh \
  --input $TARGET \
  --inputType PLINK_BED \
  --ref $REFERENCE \
  --refType VCF \
  --output $HARMONIZED \
  --outputType PLINK_BED \
  --update-id \
  --update-reference-allele \
  --mafAlign 0.45 

echo Finished genotype harmonizer chromosome $CHR


# convert harmonized plink file to vcf
plink \
    --bfile $HARMONIZED \
    --recode vcf-iid bgz \
    --out ${HARMONIZED}_plink
    
# rename chr from "##" to "chr##"
# fix swapped alleles
bcftools annotate ${HARMONIZED}_plink.vcf.gz \
      --rename-chrs $RENAME -Ou | \
      bcftools +fixref \
          -Oz -o $HARMONIZED.vcf.gz \
          -- -f $FASTA -m flip-all

bcftools index -t $HARMONIZED.vcf.gz

echo Finished plink conversion to vcf chr $CHR
