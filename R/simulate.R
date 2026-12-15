# Entirely fictional cohort. Run from the repository root.
set.seed(508)
n <- 650
age <- round(pmin(85, pmax(30, rnorm(n, 58, 11))))
previous <- rbinom(n, 1, 0.32)
programme <- rbinom(n, 1, plogis(0.2 - 0.35 * previous - 0.16 * (age - 58) / 10))
event_rate <- 0.065 * exp(log(0.62) * programme +
                          log(1.20) * (age - 58) / 10 + log(1.60) * previous)
event_time <- rexp(n, event_rate)
censor_time <- pmin(rexp(n, 0.012), 24)
cohort <- data.frame(
  months = pmin(event_time, censor_time),
  event = as.integer(event_time <= censor_time),
  programme = programme,
  age = age,
  previous = previous
)
write.csv(cohort, "data/synthetic.csv", row.names = FALSE)
