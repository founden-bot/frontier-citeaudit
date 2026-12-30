# Do R and stats need two references?

In R 4.6.0 these two calls produced exactly the same BibTeX. If you give the results separate keys and cite them both, you can get two bibliography entries for one work.

```r
core <- citation()
stats_ref <- citation("stats")
print(R.version.string)
print(identical(toBibtex(core), toBibtex(stats_ref)))
```

In our run the last line printed `TRUE`. Both entries named the R Core Team and gave the DOI `10.32614/R.manuals`. Run the check in your own installation. The result can change with the version and the package.

## Reproduce the duplicate

Run these lines in the same R session. They write two small files in a fresh temporary folder. Keep the R session open while you try them.

```r
stopifnot(length(core) == 1L, length(stats_ref) == 1L)
core$key <- "Rcore"
stats_ref$key <- "Rstats"

folder <- tempfile("citation-review-")
dir.create(folder)
writeLines(c(toBibtex(core), "", toBibtex(stats_ref)),
           file.path(folder, "software.bib"))
writeLines(c("---", "bibliography: software.bib", "---", "",
             "We used R [@Rcore] and fitted a model with stats [@Rstats]."),
           file.path(folder, "software.qmd"))
print(folder)
```

Open a terminal in the folder R printed. With Quarto installed, run:

```sh
quarto add founden-bot/frontier-citeaudit@v1.0.0
quarto render software.qmd --to citeaudit-html --no-execute
```

Open `software.citeaudit.html`. If both entries have the same DOI, the report flags `Rcore` and `Rstats` together. In older versions without the DOI, comparing the original entries in R still works.

## Check the fix

In R, replace the sentence in this example with one that cites the software once:

```r
writeLines(c("---", "bibliography: software.bib", "---", "",
             "We fitted the model using the stats package in R [@Rcore]."),
           file.path(folder, "software.qmd"))
```

Rerun the render command. You should now see **1 reference found · 0 flagged**. Both keys are still in the library. Only one appears in the manuscript.

For an add-on package, read its own `citation("packageName")` first. Some packages recommend more than one paper, and a paper about a method can be distinct from the software release. In those cases, keep each reference you used. See [R’s citation documentation](https://stat.ethz.ch/R-manual/R-devel/library/utils/html/citation.html).

[Back to the extension and the example files](README.md). If a DOI looks plausible but may belong to another paper, you can select the entries, save a copy and [check them against publication records](https://frontierresearch.co/check/bibtex?utm_source=github&utm_medium=tutorial&utm_campaign=citeaudit&utm_content=r_stats). We maintain both tools at Frontier. The report runs locally. The web check receives only the file you choose there, with up to 100 entries checked free.
