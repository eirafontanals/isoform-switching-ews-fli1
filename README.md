# Isoform Switching in EWS-FLI1-Driven Ewing Sarcoma

Genome-wide analysis of isoform switching in the ASP14 Ewing sarcoma cell line, using
**IsoformSwitchAnalyzeR** to compare Control vs. Doxycycline-induced knockdown of the
EWS-FLI1 oncogenic fusion, focused on chromosome 10.

## Dataset

RNA-seq data (3 replicates each of Control and Doxycycline treatment) from the study of
EWS-FLI1-driven alternative splicing in Ewing sarcoma (Saulnier et al., 2021, *Nucleic
Acids Research*). Reads were pre-aligned with **STAR** and quantified with **StringTie**,
restricted to chromosome 10 to keep the analysis lightweight. Data is not stored in this
repo; see [`data/README.md`](data/README.md).

## Why this matters

A gene isn't a single fixed product — alternative splicing lets one gene produce several
different transcript isoforms, each potentially encoding a different protein. When the
*dominant* isoform of a gene changes between two conditions, that's an **isoform switch**,
and it can happen even when the gene's total expression barely changes — a layer of
regulation that's completely invisible to standard differential gene expression analysis.
EWS-FLI1 is the oncogenic fusion protein that drives Ewing sarcoma, and prior work showed
it rewires splicing genome-wide via the RNA-binding protein RBFOX2, with one validated
example being **ADD3**, a cytoskeletal regulator involved in the sarcoma's
epithelial-to-mesenchymal-like phenotype. This project asks: knocking down EWS-FLI1
(via Doxycycline-induced shRNA) — what isoform switches does that trigger on chromosome
10, what are their predicted functional consequences, and does the ADD3 example
reproduce here?

## Methods

**Import & filtering.** StringTie quantification (ballgown `.ctab` tables) for all six
samples was imported into IsoformSwitchAnalyzeR and combined with the reference GTF into
a `switchAnalyzeRlist`. Single-isoform genes and lowly-expressed genes/isoforms were
removed with `preFilter()`, since isoform-fraction calculations are unreliable at very
low expression.

**Switch detection.** Differential isoform usage was tested with **DEXSeq**
(`isoformSwitchTestDEXSeq`), requiring both statistical significance (q < 0.05) and a
biologically meaningful effect size (|dIF| > 0.1, i.e. isoform fraction shifts by at
least 10 percentage points).

**Functional annotation.** ORFs were predicted for every isoform
(`analyzeORF`, using the hg19 genome), flagging transcripts with a premature termination
codon as candidates for nonsense-mediated decay (NMD). Nucleotide/amino-acid sequences
were extracted for potential downstream annotation (coding potential, protein domains).
Alternative splicing events (exon skipping, intron retention, alternative TSS/TTS, etc.)
were classified per switch, and the functional consequences of each switch (TSS/TTS
shifts, ORF similarity, NMD status) were determined with `analyzeSwitchConsequences()`.

**Gene-specific validation.** ADD3, a switch validated by western blot in the original
study, was inspected in detail: total gene expression, individual isoform expression,
isoform usage fractions, and exon/intron structure across conditions.

## Key findings

- **Widespread isoform switching on chromosome 10 alone.** Of ~600 genes passing
  filtering, **127 genes** (194 individual isoform switches) showed significant isoform
  switching after EWS-FLI1 knockdown — a substantial fraction, even restricted to a
  single chromosome.

- **TSS/TTS shifts dominate the functional consequences**, followed by ORF-length/
  similarity changes; intron retention and NMD-status changes were less common. This
  points to EWS-FLI1 knockdown preferentially altering transcription start/end choice
  rather than internal splicing patterns.

- **No single consequence type was significantly biased toward gains or losses** — the
  switches go in both directions roughly equally, rather than EWS-FLI1 knockdown
  uniformly pushing transcripts toward, say, more NMD-sensitive isoforms.

- **~200 isoforms cross the significance threshold in the volcano plot** (105 gaining,
  96 losing usage in Doxycycline), with several very large, statistically robust
  swings — some isoforms have large effect sizes without reaching significance,
  consistent with the small (n=3) replicate number and chr10-only power.

- **ADD3 reproduces the switch reported in the source study.** Total ADD3 expression
  increases under Doxycycline, and while the same isoform (ENST00000360162) remains
  dominant in both conditions, one isoform (ENST00000277900) increases sharply and
  another (ENST00000356080) drops — a clear case of differential isoform usage
  layered on top of differential gene expression, with the structural difference
  concentrated at the transcript ends (TSS/TTS) rather than internal exons.

## Figures

| | |
|---|---|
| ![Splicing event distribution](figures/01_splicing_event_distribution.png) Frequency of alternative-splicing event types among switching isoforms — alternative TSS and exon skipping dominate. | ![Consequence enrichment](figures/02_consequence_enrichment.png) Enrichment of functional consequences (TSS, TTS, NMD, etc.) for gains vs. losses — no category reaches significance. |
| ![Volcano plot](figures/03_volcano_plot.png) Global volcano plot of all isoform switches: effect size (dIF) vs. significance. | ![Volcano plot with ADD3](figures/04_volcano_plot_add3.png) The same plot with ADD3 highlighted — a clear, though not the most extreme, switch. |
| ![ADD3 transcript structure](figures/05_add3_transcript_structure.png) Exon/intron structure of the three ADD3 isoforms involved in the switch. | ![ADD3 isoform usage](figures/06_add3_isoform_usage.png) Isoform usage (fraction of gene expression) for ADD3 in Control vs. Doxycycline. |

## Repository structure

```
.
├── notebook/
│   └── isoform_switching_analysis.Rmd   # full analysis: import, filtering, DEXSeq, ORF/AS/consequence analysis, ADD3 case study
├── scripts/
│   ├── tracks.ini                        # pyGenomeTracks config for the ADD3 locus
│   └── run_pygenometracks.sh             # renders the genome-browser track plot
├── figures/                              # exported plots referenced above
├── data/
│   └── README.md                         # pipeline inputs -- not version-controlled, see for how to obtain/regenerate
├── install.sh                            # installs IsoformSwitchAnalyzeR + pyGenomeTracks
├── requirements.R.txt
└── README.md
```

## Running it yourself

```bash
bash install.sh   # installs IsoformSwitchAnalyzeR, BSgenome.Hsapiens.UCSC.hg19, pyGenomeTracks
```

Then obtain the quantification data as described in [`data/README.md`](data/README.md),
and knit:

```r
rmarkdown::render("notebook/isoform_switching_analysis.Rmd")
```

## Tools & references

- Vitting-Seerup, K. & Sandelin, A., 2019. *IsoformSwitchAnalyzeR: analysis of
  changes in genome-wide patterns of alternative splicing and its functional
  consequences.* [Bioinformatics](https://doi.org/10.1093/bioinformatics/btz247).
- Saulnier, O. et al., 2021. *ERG transcription factors have a splicing regulatory
  function involving RBFOX2 that is altered in the EWS-FLI1 oncogenic fusion.*
  [Nucleic Acids Research](https://doi.org/10.1093/nar/gkab305).
- Anders, S., Reyes, A. & Huber, W., 2012. *Detecting differential usage of exons
  from RNA-seq data* (DEXSeq). Genome Research.
- Dobin, A. et al., 2013. *STAR: ultrafast universal RNA-seq aligner.* Bioinformatics.
- Pertea, M. et al., 2015. *StringTie enables improved reconstruction of a
  transcriptome from RNA-seq reads.* Nature Biotechnology.
- [pyGenomeTracks](https://github.com/deeptools/pyGenomeTracks) — Ramírez et al., 2018.

## License

Code in this repository is released under the MIT License (see [`LICENSE`](LICENSE)).
The underlying RNA-seq data belongs to the authors of Saulnier et al., 2021, and is not
redistributed here — see `data/README.md`. The background reading paper (`gkab305.pdf`
in the original course materials) is not included in this repo; follow the DOI link
above to access it from the publisher.
