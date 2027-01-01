# Run from this folder: Rscript --vanilla main_script.R
# Uses only libraries bundled with R.
dir.create("output", showWarnings = FALSE)

# Figure 1: the same equality, approached through two different bands.
epsilon <- 0.14
p2 <- seq(0, 1, length.out = 1001)
bands <- data.frame(
  p2 = p2,
  difference_lower = pmax(0, p2 - epsilon),
  difference_upper = pmin(1, p2 + epsilon),
  ratio_lower = (1 - epsilon) * p2,
  ratio_upper = pmin(1, (1 + epsilon) * p2)
)
# The ratio is defined for p2 > 0. The origin is its limiting vertex.
write.csv(bands, "output/figure1_bounds.csv", row.names = FALSE)

panel <- function(lower, upper, heading, rule) {
  plot.new()
  plot.window(c(0, 1), c(0, 1), xaxs = "i", yaxs = "i", asp = 1)
  polygon(c(p2, rev(p2)), c(lower, rev(upper)),
          density = 24, angle = -45, border = NA, col = "black", lwd = 0.55)
  # Skip the clipped parts of the boundaries along the frame.
  lines(p2, ifelse(lower > 0, lower, NA), lty = 2, lwd = 1.1)
  lines(p2, ifelse(upper < 1, upper, NA), lty = 2, lwd = 1.1)
  abline(0, 1, lwd = 1.65)
  ticks <- c(0, 0.5, 1)
  for (side in 1:2) axis(side, at = ticks, labels = sprintf("%.1f", ticks),
                         las = 1, tck = -0.022, lwd = 0.65, cex.axis = 0.9)
  box(lwd = 0.65)
  mtext(expression(italic(p)[2]), side = 1, line = 1.45)
  mtext(expression(italic(p)[1]), side = 2, line = 1.85)
  mtext(heading, side = 3, line = 1.45, cex = 1.06)
  mtext(rule, side = 3, line = 0.32)
  legend("bottomright", legend = expression(italic(p)[1] == italic(p)[2]),
         lwd = 1.65, seg.len = 1.7, bty = "n", inset = 0.01, cex = 0.92)
}

figure1 <- function() {
  par(mfrow = c(1, 2), mar = c(2.65, 3.05, 2.7, 0.95),
      family = "serif", pty = "s", mgp = c(1.7, 0.42, 0))
  panel(bands$difference_lower, bands$difference_upper,
        "(a) Difference conditioning", expression(abs(p[1] - p[2]) < epsilon))
  panel(bands$ratio_lower, bands$ratio_upper,
        "(b) Ratio conditioning", expression(abs(p[1] / p[2] - 1) < epsilon))
}
png("output/Figure_1.png", width = 5.33, height = 2.71, units = "in",
    res = 600, pointsize = 9, bg = "white")
figure1()
invisible(dev.off())
pdf_device <- if (capabilities("cairo")) cairo_pdf else pdf
pdf_device("output/Figure_1.pdf", width = 5.33, height = 2.71,
           pointsize = 9, bg = "white")
figure1()
invisible(dev.off())

# Table 1: two independent binomial samples, with purchases as successes.
d <- read.csv("data/counts.csv")
x <- d$purchasers
failures <- d$customers - x
stopifnot(nrow(d) == 2, all(x >= 0), all(failures >= 0))
lambda <- c(1, 0.75, 0.50, 0.25, 0)

bf10 <- function(a, b) {
  # The same binomial coefficients appear in both models and cancel.
  log_m1 <- sum(lbeta(a + x, b + failures) - lbeta(a, b))
  # The induced prior on the common rate is Beta(2a - lambda, 2b - 1).
  alpha0 <- 2 * a - lambda
  beta0 <- 2 * b - 1
  log_m0 <- lbeta(alpha0 + sum(x), beta0 + sum(failures)) - lbeta(alpha0, beta0)
  exp(log_m1 - log_m0)
}

results <- data.frame(lambda, uniform = bf10(1, 1), sensitivity = bf10(1, 199))
write.csv(results, "output/table1.csv", row.names = FALSE)
print(results, digits = 6, row.names = FALSE)

# Check the ten entries against the manuscript, allowing for display rounding.
stopifnot(round(results$uniform[1], 1) == 2.7,
          round(results$uniform[2], 1) == 7.4,
          all(round(results$uniform[3:5]) == c(21, 62, 185)),
          all(round(results$sensitivity) == c(267, 186, 139, 111, 93)))


# Section 6: sharp bounds for BF01, the reciprocal of Table 1's BF10.
# With successes and failures, the diagonal likelihood vanishes at both ends.
stopifnot(sum(x) > 0, sum(failures) > 0)
p_hat <- sum(x) / sum(d$customers)
log_peak <- sum(x) * log(p_hat) + sum(failures) * log1p(-p_hat)
# Independent uniform priors under M1. Binomial coefficients cancel as above.
log_m1_uniform <- sum(lbeta(x + 1, failures + 1))
bf01_sup <- exp(log_peak - log_m1_uniform)
stopifnot(round(bf01_sup, 2) == 359.03,
          all(1 / results$uniform < bf01_sup))
cat(sprintf("Section 6 (uniform priors): p_hat = %.10f, inf BF01 = 0, sup BF01 = %.8f\n",
            p_hat, bf01_sup))
