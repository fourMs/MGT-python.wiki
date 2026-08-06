#!/bin/bash
# Concatenate all .md files in the current directory and convert to PDF using Pandoc.
# Both output files are build products and are not committed to the wiki.
set -eu

# Name of the output files
tmpfile="_all_md_combined_tmp.md"
pdffile="combined.pdf"

# Remove the temporary file however the script exits, so a failed pandoc run
# does not leave it behind to be picked up by the next glob or committed.
trap 'rm -f "$tmpfile"' EXIT

# Concatenate all .md files (sorted alphabetically), skipping the temporary file itself
cat $(ls *.md | grep -v "^${tmpfile}$" | sort) > "$tmpfile"

# Convert to PDF with Pandoc
pandoc "$tmpfile" -o "$pdffile"

echo "All Markdown files have been combined and converted to $pdffile"