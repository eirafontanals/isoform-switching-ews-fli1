#!/bin/bash

# Install IsoformSwitchAnalyzeR

##  Install R and Bioconductor dependencies on the system/global R
R -e "if (!require('BiocManager', quietly = TRUE)) install.packages('BiocManager', repos='http://cran.us.r-project.org')"
##  Install IsoformSwitchAnalyzeR and hg19reference
R -e "BiocManager::install(c('IsoformSwitchAnalyzeR', 'BSgenome.Hsapiens.UCSC.hg19'), update=FALSE, ask=FALSE)"

# Install pygenometracks

## Create a new Conda environment (to avoid incompatiblities)
conda create -n pygenometracks -c bioconda -c conda-forge mamba python=3.9 -y
## Install Python packages via Mamba
## We use 'mamba install -n' to install to the environment without needing to activate it first
mamba install -n pygenometracks -c conda-forge -c bioconda pygenometracks -y

