# Case-control analysis of sex and fatal crash risk (1:1 matched pairs)
# Model 1: all cases (day and night); Model 2: day-time cases only
# Standard conditional logistic regression and Firth-penalized estimates

# One-time setup (run once, then comment out):
# install.packages("coxphf")

library(survival)
library(coxphf)

# ---- Read and prepare data ---------------------------------------------------
# Place the CSV in the working directory, or edit the path below.
# fileEncoding handles an invisible character at the start of the file.
dat <- read.csv("/Users/kavibhalla/Desktop/Data_SideSaddle/SideSaddle_for_R.csv", fileEncoding = "UTF-8-BOM")

dat$Case <- ifelse(dat$Case == "Case", 1, 0)
dat$sex  <- factor(dat$sex, levels = c("Male", "Female"))   # reference = Male
dat$time <- trimws(dat$time)
stopifnot(!anyNA(dat$Case), !anyNA(dat$sex))
stopifnot(all(table(dat$victim_id) == 2))                   # exactly 2 per pair

# ---- Function to run both estimators on a dataset -----------------------------
run_models <- function(d, label) {

  # Artificial survival time: cases fail first, controls second
  d$survtime <- ifelse(d$Case == 1, 1, 2)

  # Standard conditional logistic regression (stratified Cox, exact ties)
  fit_std <- coxph(Surv(survtime, Case) ~ sex + strata(victim_id),
                   data = d, ties = "exact")

  # Firth-penalized model. coxphf does not support strata(), so each pair is
  # given its own non-overlapping time window. This gives the same risk sets
  # as strata(): only the case and its matched control are at risk together.
  pid       <- as.integer(factor(d$victim_id))
  d$t_start <- 10 * pid
  d$t_stop  <- d$t_start + d$survtime
  fit_firth <- coxphf(Surv(t_start, t_stop, Case) ~ sex, data = d, pl = FALSE)

  fmt <- function(b, se) {
    c(OR = sprintf("%.2f (%.2f, %.2f)", exp(b), exp(b - 1.96 * se), exp(b + 1.96 * se)),
      p  = sprintf("%.3f", 2 * pnorm(-abs(b / se))))
  }

  out <- rbind(
    c(Model = label, Method = "Standard conditional",
      fmt(unname(coef(fit_std)[1]), sqrt(vcov(fit_std)[1, 1]))),
    c(Model = label, Method = "Firth",
      fmt(unname(fit_firth$coefficients[1]), sqrt(fit_firth$var[1, 1])))
  )

  # Discordant pair counts, as a check
  w <- reshape(d[, c("victim_id", "Case", "sex")], idvar = "victim_id",
               timevar = "Case", direction = "wide")
  fc_mc <- sum(w$sex.1 == "Female" & w$sex.0 == "Male")   # female case, male control
  mc_fc <- sum(w$sex.1 == "Male"   & w$sex.0 == "Female") # male case, female control
  cat("\n", label, ": ", nrow(w), " pairs; female case/male control = ", fc_mc,
      "; male case/female control = ", mc_fc, "\n", sep = "")

  as.data.frame(out)
}

# ---- Model 1: all cases (day and night) ---------------------------------------
res1 <- run_models(dat, "Model 1: all cases")

# ---- Model 2: day-time cases only ---------------------------------------------
res2 <- run_models(subset(dat, time == "Day time"), "Model 2: day time only")

# ---- Results (OR is Female vs Male) -------------------------------------------
results <- rbind(res1, res2)
cat("\nOdds ratio (95% CI) for Female vs Male\n\n")
print(results, row.names = FALSE)

# write.csv(results, "results_table.csv", row.names = FALSE)
