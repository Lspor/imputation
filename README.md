# Imputation
Create Samoan-specific SV &amp; SNV reference panel, then impute variants into Samoans.

## Copyright information
Copyright 2022, University of Pittsburgh. All Rights Reserved. License: [GPL-2](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html)

## Reference Panel Creation


## Imputation
Using the Samoan-specific reference panel created above, we will impute SVs & SNVs into 1,843 Samoans genotyped on an Affymetrix array.

### Harmonize Alleles
Pull [UCSC fasta files](https://hgdownload.soe.ucsc.edu/goldenPath/hg38/chromosomes/).

Then, run harmonize_target.sh to harmonize the target array data with the Samoan reference panel, using GenotypeHarmonizer v1.4.28.

### Phase Genotypes
Use ids_target.Rmd to generate ID lists separated by sex.

Then, run phase_target.sh to phase the harmonized array data with the Samoan reference panel, using Eagle v2.4.1. Split chrX.

### Impute Genotypes
Run impute_target.sh to impute missing genotypes from the Samoan reference panel into the phased array data, using Minimac v4.1.6. After each part of chrX is finished imputing, run merge_chrX.sh to merge the files together.
