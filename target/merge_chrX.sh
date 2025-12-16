#!/bin/bash

set -veuo pipefail

# AUTHOR: LAUREN SPOR
# DATE CREATED: Sept 10, 2025
# UPDATED: DECEMBER 16, 2025

### PURPOSE: Combine separate chrX files into one file

FILE=affy/imputed/imputed_affy_hg38_chrX

# pull order of participant IDs
bcftools query -l ${FILE}_PAR1.vcf.gz > chrX_imputed_ids.txt

# merge non-PAR files from males & females
# reorder IDs to match PAR1
bcftools merge \
    ${FILE}_non-PAR_female.vcf.gz \
    ${FILE}_non-PAR_male.vcf.gz \
    -Ou | bcftools view \
        -S chrX_imputed_ids.txt \
        -Oz -o ${FILE}_non-PAR.vcf.gz \
        --write-index=tbi
        
# concat PAR1 with non-PAR
bcftools concat \
    ${FILE}_PAR1.vcf.gz \
    ${FILE}_non-PAR.vcf.gz \
    -Ou | bcftools sort \
        --temp-dir ~/archive/tmp/bcftools. \
        -Oz -o ${FILE}.vcf.gz \
        --write-index=tbi

echo Completed chrX merge