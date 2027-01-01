# Frontier Citeaudit

Find the same paper under two citation keys in a Quarto manuscript. Render a separate, local HTML report alongside your manuscript, review the entries used in its text and save the ones you choose as BibTeX.

In the [example](example.qmd), one coauthor cited a methods paper as `@Bates2015`, another as `@lme4`. One library record has a DOI, the other a link. Both point to **10.18637/jss.v067.i01**. Choose the key you want to keep, update the manuscript and rerun the report.

![The example report groups Bates2015 and lme4 for review under the same DOI.](review.jpg)

## Install and run

In the folder with your Quarto document, run the following commands. Replace `paper.qmd` with your own filename.

```sh
quarto add founden-bot/frontier-citeaudit@v1.0.0
quarto render paper.qmd --to citeaudit-html --no-execute
```

Open `paper.citeaudit.html` in your browser. The example uses a standalone document with local references and no custom output setting. If your project sets its own output filename or publishes a website, use a separate working copy outside the published project. Keep the report private. A render replaces the previous output at that name.

You can also configure a dedicated copy of your document:

```yaml
---
bibliography: references.bib
format: citeaudit-html
---
```

To try the two examples as written, download the [source archive](https://github.com/founden-bot/frontier-citeaudit/archive/refs/tags/v1.0.0.zip), unzip it, open a terminal in the extracted folder and run:

```sh
quarto render example.qmd --to citeaudit-html --no-execute
quarto render software.qmd --to citeaudit-html --no-execute
```

[Work through the second example in R](R.md). It starts with two calls to `citation()` that give the same answer. The [full comparison](https://rpubs.com/FrontierResearch/r-package-citations) covers all 14 base packages we tested.

## Read the report

- A DOI shared by different keys can produce duplicate references. Repeated citations of one key are counted together.
- A DOI field and a DOI link that disagree need a look at the source. When both are valid, the copy keeps the field value.
- Identical titles with different DOIs may be a preprint and a journal article. Look at which version supports your statement before changing anything.
- Review malformed DOIs, missing titles and keys without a matching entry. A book or software package can legitimately lack a DOI.
- **Select flagged** picks the entries with warnings. Open **Preview BibTeX** to inspect a particular entry. **Go to export** takes you to the download. You can also select entries individually.

The report needs no account. It makes no requests and has no telemetry. The extension adds no upload step to Quarto. Use a trusted document, local bibliography and local resources. As with other renders, Quarto can run project hooks and other extensions. A document with R or Python chunks can require its usual engine even with `--no-execute`.

## What is included

The report uses the citations Pandoc sees in the body at render time. It skips records included only by `nocite`, unused library entries, comments, notes, attachments, abstracts and general web addresses. It cannot see raw LaTeX commands or citations produced by code that was skipped. Cross-references can appear among unmatched keys. Duplicate definitions of the same key are resolved by Pandoc upstream.

**Save selected .bib** creates a compact copy from Pandoc’s normalized fields. Capitalization, item types and formatting can change. Keep the original file. A local comparison cannot tell whether a matching DOI belongs to the paper.

If you want to compare the entries with publication records, [open Frontier’s BibTeX checker](https://frontierresearch.co/check/bibtex?utm_source=github&utm_medium=extension&utm_campaign=citeaudit&utm_content=readme) and select the new file yourself. Frontier, which maintains this extension, checks up to 100 entries for free and offers a corrected file and change list for $9 per paper, with revisions for 30 days. All features of the extension work offline without this service. For Quarto authors preparing a grant, tenure file, or EB-1A/NIW petition who also need a dated, co-author-excluded citation dossier ($49 -> $34.30) or weekly Pro watch ($133 for the first year, then $190/year), code `QUARTO30` applies 30% off at checkout ([Citation Report](https://frontierresearch.co/pro?promo=QUARTO30&item=report&via=quarto-citeaudit&utm_source=quarto-citeaudit&utm_medium=partner&utm_campaign=jan2027-partner-unlock#plans), [Frontier Pro Annual](https://frontierresearch.co/pro?promo=QUARTO30&item=annual&via=quarto-citeaudit&utm_source=quarto-citeaudit&utm_medium=partner&utm_campaign=jan2027-partner-unlock#plans)). Report credits are valid for 12 months.

## Tests and license

Tested with Quarto 1.11.10 and its bundled Pandoc. Run `python3 test.py` with Quarto on your path. The ten render tests cover DOIs in links, conflicting identifiers, versions with matching titles, missing keys, repeated uses, empty documents, `nocite`, malformed identifiers, accents and HTML escaping.

[MIT license](LICENSE). Download version 1.0.0 from [Zenodo](https://doi.org/10.5281/zenodo.25784591). The Quarto format is named `citeaudit-html`. Frontier maintains this extension independently.
