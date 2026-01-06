#!/bin/bash

set -veuo pipefail

# AUTHOR: LAUREN SPOR
# UPDATED: January 5, 2026

# pull fasta files
# unzip them
# index them

array=($(seq 1 22) X)

for CHR in "${array[@]}"; do
  wget --timestamping "ftp://hgdownload.cse.ucsc.edu/goldenPath/hg38/chromosomes/chr${CHR}.fa.gz" \
      -O hg38_fasta/chr${CHR}.fa.gz
  gunzip hg38_fasta/chr${CHR}.fa.gz
  samtools faidx hg38_fasta/chr${CHR}.fa
done
