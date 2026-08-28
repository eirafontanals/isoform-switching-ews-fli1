#!/bin/bash
# Renders a pyGenomeTracks plot of the ADD3 locus (chr10) showing stranded
# RNA-seq coverage for all six samples plus the reference gene annotation.
#
# Run from the repository root, after obtaining the input files described in
# data/README.md.

TRACKS_CONF="scripts/tracks.ini"
REGION="chr10:111,756,126-111,895,323"
OUTPUT_PLOT="notebook/transcriptome_chr10_111756126-111895323_plot.pdf"

pyGenomeTracks --tracks "$TRACKS_CONF" \
               --region "$REGION" \
               --outFileName "$OUTPUT_PLOT" \
               --title "Transcriptome Quantification Region" \
               --dpi 300
