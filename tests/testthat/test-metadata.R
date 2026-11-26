test_that("metadata.csv has the columns ExperimentHub requires", {
    md <- resourceMetadata()
    required <- c("Title", "Description", "BiocVersion", "Genome",
                  "SourceType", "SourceUrl", "SourceVersion", "Species",
                  "TaxonomyId", "Coordinate_1_based", "DataProvider",
                  "Maintainer", "RDataClass", "DispatchClass",
                  "Location_Prefix", "RDataPath", "Tags")
    expect_true(all(required %in% names(md)))
    expect_false(anyDuplicated(md$Title) > 0)
    expect_false(any(startsWith(md$RDataPath, "/")))
    expect_true(all(md$DispatchClass %in% c("Rds", "FilePath")))
})

test_that("titles carry a version suffix", {
    expect_true(all(grepl("_v[0-9]+$", listResources())))
})
