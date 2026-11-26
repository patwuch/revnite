# revnite

Template for a Bioconductor data package whose data live outside git:
developed against a local (OneDrive-synced) folder, published on Zenodo,
and finally served through ExperimentHub, **without changing the functions
users call**.

> Still to fill in: `DataProvider` ("YOUR LAB") in
> `inst/scripts/make-metadata.R`, and the Zenodo record id once published.

## Layout

```
R/
  data_location.R   # the ONLY code that knows where data live (local / url / hub)
  accessors.R       # user-facing: getResource(), sampleCounts(), exampleCounts()
  metadata.R        # reads the manifest
inst/
  extdata/metadata.csv      # Hub-style manifest, one row per resource (+ md5)
  extdata/example_small.rds # tiny subset for examples/tests (< 1 MB)
  scripts/make-data.R       # raw -> processed resources (reproducibility)
  scripts/make-metadata.R   # writes metadata.csv with checksums
vignettes/  tests/  .github/workflows/
```

Data files (`*.rds`, `*.h5`, `data-raw/`, ...) are git-ignored, except the
tiny example.

## The three phases

| Phase | Data source | How to switch |
|---|---|---|
| 1. Develop | local folder, e.g. OneDrive | `export REVNITE_DATA_DIR=~/OneDrive/myproject/processed` |
| 2. Zenodo | download + cache (BiocFileCache), md5-checked | set the record id in `make-metadata.R`, re-run it; unset `REVNITE_DATA_DIR` |
| 3. ExperimentHub | Bioconductor Hub | after acceptance: `options(revnite.backend = "hub")`, then make `"hub"` the default in `dataBackend()` and move ExperimentHub to Imports |

## Workflow

```sh
# 1. build resources from raw data (both folders stay out of git)
REVNITE_RAW_DIR=~/OneDrive/myproject/raw \
REVNITE_DATA_DIR=~/OneDrive/myproject/processed \
Rscript inst/scripts/make-data.R

# 2. write the manifest with checksums
REVNITE_DATA_DIR=~/OneDrive/myproject/processed \
Rscript inst/scripts/make-metadata.R

# 3. check the package
R CMD build . && R CMD check revnite_*.tar.gz
```

Then:

1. Rehearse the upload on <https://sandbox.zenodo.org>.
2. Publish the files in `processed/` on Zenodo (license, e.g. CC-BY 4.0).
   Files are frozen after publication; changes mean a new version (`_v2`).
3. Put the record id in `make-metadata.R`, re-run it, commit.
4. Validate: `ExperimentHubData::makeExperimentHubMetadata(".", "metadata.csv")`
   and run `BiocCheck::BiocCheck()`.
5. Email hubs@bioconductor.org with the Zenodo location, then submit at
   <https://github.com/Bioconductor/Contributions>.

## Install (development)

```r
BiocManager::install("patwuch/revnite")
```
