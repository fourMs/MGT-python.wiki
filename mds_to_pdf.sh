#!/bin/bash
# Concatenate all .md files in the current directory and convert to PDF using Pandoc

# Name of the output files
tmpfile="_all_md_combined_tmp.md"
pdffile="combined.pdf"

# Concatenate all .md files (sorted alphabetically)
cat $(ls *.md | sort) > "$tmpfile"

# Convert to PDF with Pandoc
pandoc "$tmpfile" -o "$pdffile"

# Remove the temporary file
rm "$tmpfile"

echo "All Markdown files have been combined and converted to $pdffile"