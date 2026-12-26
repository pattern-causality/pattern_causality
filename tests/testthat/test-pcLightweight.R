test_that("pcLightweight works", {
  data(climate_indices)
  X <- climate_indices$AO
  Y <- climate_indices$AAO
  
  result <- pcLightweight(X, Y, E = 3, tau = 2, 
                         metric = "euclidean", h = 1, 
                         weighted = TRUE)
  
  expect_s3_class(result, "pc_fit")
  expect_named(result, c("total", "positive", "negative", "dark"))
  expect_true(all(sapply(unclass(result), is.numeric)))
  expect_true(all(sapply(unclass(result), function(x) x >= 0 && x <= 1)))
})

test_that("pcLightweight and predictionY handle NA signatures from consecutive zeros", {
  set.seed(42)
  p1 <- cumprod(c(100, exp(rnorm(50, 0, 0.01))))
  p2 <- cumprod(c(100, exp(rnorm(50, 0, 0.01))))
  p2[10:15] <- p2[9]
  X <- c(NA, diff(log(p1)))
  Y <- c(NA, diff(log(p2)))

  for (E in c(2, 3)) {
    res <- pcLightweight(X, Y, E = E, tau = 1, h = 1, weighted = TRUE)
    expect_s3_class(res, "pc_fit")
    expect_named(res, c("total", "positive", "negative", "dark"))
    expect_true(all(is.finite(unlist(res))))
  }

  proj_na <- list(
    signatures = cbind(c(0, 0, 0, NA_real_), c(0.1, 0.2, -0.1, NA_real_)),
    weights = rep(0.25, 4)
  )
  pred <- predictionY(proj_na, zeroTolerance = 2)
  expect_s3_class(pred, "pc_prediction")
  expect_equal(pred$signature[1], 0)
  expect_true(is.na(pred$signature[2]))
  expect_true(all(is.na(pred$pattern)))
})