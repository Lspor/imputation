# Imputation
Create a Samoan-specific SV and SNV reference panel, then impute the variants into Samoans.

Preprint available on medRxiv [(doi: 10.64898/2026.07.07.26357461)](https://www.medrxiv.org/content/10.64898/2026.07.07.26357461v1)

## Copyright information
Copyright 2026, University of Pittsburgh. All Rights Reserved. License: [GPL-2](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html)

## Directory
```
imputation
├── ref_panel
│   ├── 01_ref_panel.Rmd
│   ├── 02_prep_files.sh
│   └── 03_phase_ref_panel.sh
├── target
│   ├── 01_impute_groupA.Rmd
│   ├── 02_pull_fasta.sh
│   ├── 03_harmonize.sh
│   ├── 04_phase_target.sh
│   ├── 05_impute.sh
│   ├── 06_merge_X.sh
│   └── 07_concordance.sh
├── LICENSE
└── README.md
```

## Necessary Software
- [Slurm](https://slurm.schedmd.com/documentation.html)
- [BCFtools](https://samtools.github.io/bcftools/bcftools.html)
- [PLINK v1.9](https://www.cog-genomics.org/plink/1.9/)
- [Eagle v2.4.1](https://alkesgroup.broadinstitute.org/Eagle/)
- [Minimac v4.1.6](https://github.com/statgen/Minimac4)
- [GenotypeHarmonizer v1.4.28](https://github.com/molgenis/systemsgenetics/wiki/Genotype-Harmonizer)

## Reference Panel Creation

### WGS Data
WGS data for 1,285 Samoans is available on [dbGaP](https://www.ncbi.nlm.nih.gov/projects/gap/cgi-bin/study.cgi?study_id=phs000972.v5.p1). Using GATK-SV, we successfully called structural variants in 1,276 of these participants. Thus, we created our reference panel with the combined SNV & SV calls for 1,276 Samoans.

### Phase Reference Panel
Run ref_panel/01_ref_panel.Rmd to create the reference panel. This will create auxilliary files and run neccessary scripts, including ref_panel/02_prep_files.sh.

Pull the hg38 genetic map from [Eagle](https://alkesgroup.broadinstitute.org/Eagle/downloads/tables/). Then, run ref_panel/03_phase_ref_panel.sh to phase the reference panel with [Eagle v2.4.1](https://alkesgroup.broadinstitute.org/Eagle/).

This script also creates alternate versions of the same file as .bcf.gz and .msav formats for faster phasing and imputation into the target data. It also splits chrX into four files: PAR1, PAR2, non-PAR female, and non-PAR male.

## Imputation
Using the Samoan-specific reference panel created above, we will impute SVs & SNVs into 1,843 Samoans genotyped on an Affymetrix array.

### Array Data
Array data for 3,119 Samoans is available on [dbGaP](https://www.ncbi.nlm.nih.gov/projects/gap/cgi-bin/study.cgi?study_id=phs000914.v1.p1).
Of the 3,119 Samoans, 1,276 Samoans are part of the reference panel, so we are only imputing into 1,843 Samoans in this example. Use the 01_target/impute_groupA.Rmd file to run the pipeline and create necessary auxilliary files.

### Harmonize Alleles
Pull [UCSC fasta files](https://hgdownload.soe.ucsc.edu/goldenPath/hg38/chromosomes/) with the target/02_pull_fasta.sh script. Then, run target/03_harmonize.sh to harmonize the target array data with the Samoan reference panel, using [GenotypeHarmonizer v1.4.28](https://github.com/molgenis/systemsgenetics/wiki/Genotype-Harmonizer).

### Phase Genotypes
Run target/04_phase_target.sh to phase the harmonized array data with the Samoan reference panel, using [Eagle v2.4.1](https://alkesgroup.broadinstitute.org/Eagle/). Split chrX.

### Impute Genotypes
Run target/05_impute.sh to impute missing genotypes from the Samoan reference panel into the phased array data, using [Minimac v4.1.6](https://github.com/statgen/Minimac4). After each part of chrX is finished imputing, run target/06_merge_X.sh to merge the chromosome X files together.

### Concordance
You can assess SNV concordance by running the target/07_concordance.sh script, which uses [BCFtools](https://samtools.github.io/bcftools/bcftools.html) gtcheck to compare imputed genotypes with WGS genotypes for the 9 individuals who were dropped from the panel due to missing SV calls.

## Acknowledgements
We would like to thank the Samoan participants for their participation in this research and the Samoan government for their support. This research was funded by National Institute of Health grants R01HL093093 (PI McGarvey) and R01HL133040 (PI Minster). Molecular data was created by TOPMed, supported by the NHLBI.

