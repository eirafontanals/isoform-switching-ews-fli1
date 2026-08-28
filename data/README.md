# Data

None of the pipeline inputs/outputs are stored in this repository — collectively they're
over 500 MB of intermediate alignment and quantification files, which is impractical for
a git repo and, being pipeline intermediates, are more sensibly regenerated than
committed.

## What the analysis needs

`notebook/isoform_switching_analysis.Rmd` expects the following, relative to the
repository root:

```
data/
├── reference_transcriptome_annotation.gtf         # StringTie-merged GTF used for quantification
└── transcriptomes_quantification/
    ├── ASP14_1_chr10enriched_Aligned.sortedByCoord.out/
    │   ├── e_data.ctab, i_data.ctab, t_data.ctab, e2t.ctab, i2t.ctab
    │   └── ASP14_1_chr10enriched_Aligned.sortedByCoord.out_quant.gtf
    ├── ASP14_2_chr10enriched_Aligned.sortedByCoord.out/
    ├── ASP14_3_chr10enriched_Aligned.sortedByCoord.out/
    ├── ASP14_doxycycline_1_chr10enriched_Aligned.sortedByCoord.out/
    ├── ASP14_doxycycline_2_chr10enriched_Aligned.sortedByCoord.out/
    └── ASP14_doxycycline_3_chr10enriched_Aligned.sortedByCoord.out/
```

`scripts/tracks.ini` additionally expects stranded bedGraph coverage files under
`data/mapped_collection/` (one `Signal.Unique.str1.out.bg` / `str2.out.bg` pair per
sample) if you want to regenerate the genome-browser track plot.

## Origin of the data

The RNA-seq data (ASP14 cell line, Control vs. Doxycycline-induced knockdown of
EWS-FLI1, restricted to chromosome 10) comes from the study of EWS-FLI1-driven isoform
switching in Ewing sarcoma:

- Saulnier, O. et al., 2021. *ERG transcription factors have a splicing regulatory
  function involving RBFOX2 that is altered in the EWS-FLI1 oncogenic fusion.*
  Nucleic Acids Research, 49(9), 5038–5056. https://doi.org/10.1093/nar/gkab305

This project's chr10-only, pre-aligned/pre-quantified subset was provided as course
material rather than downloaded directly from a public repository, so I can't point to
an exact download URL for it here. To reproduce the pipeline from raw reads:

1. Check the **Data Availability** statement of Saulnier et al. 2021 for the GEO/SRA
   accession of the underlying RNA-seq reads.
2. Align with **STAR** against the hg19 genome, restricting to chr10 (or align
   genome-wide and subset afterward).
3. Assemble and quantify transcripts with **StringTie** against a reference GTF, in
   `-e -B` mode, which produces the `.ctab` ballgown tables `importIsoformExpression()`
   expects.
4. (Optional, for the genome-browser track) Export STAR's per-strand `Signal.Unique.*`
   bedGraph output to `data/mapped_collection/`.

`install.sh` in the repo root installs the R/Bioconductor side of the pipeline
(IsoformSwitchAnalyzeR + the hg19 BSgenome) and a conda environment for
pyGenomeTracks.
