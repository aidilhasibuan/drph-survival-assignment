# From the repository root: Rscript R/verify.R
source("R/analysis.R")
groups <- split(d, d$group)
km_manual <- vapply(groups, function(g) {
  events <- sort(unique(g$months[g$event == 1 & g$months <= 12]))
  prod(vapply(events, function(t) {
    1 - sum(g$months == t & g$event == 1) / sum(g$months >= t)
  }, numeric(1)))
}, numeric(1))
stopifnot(isTRUE(all.equal(unname(km_manual), at12)))
stopifnot(all(as.vector(risk_counts[-1, ]) ==
              summary(km, times = risk_times[-1], extend = TRUE)$n.risk))
# Hand-assembled log-rank observed-minus-expected and hypergeometric variance.
event_times <- sort(unique(d$months[d$event == 1]))
components <- vapply(event_times, function(t) {
  at_risk <- d$months >= t
  failures <- d$months == t & d$event == 1
  n_risk <- sum(at_risk)
  n_events <- sum(failures)
  fraction <- mean(d$programme[at_risk])
  variance <- if (n_risk > 1) {
    n_events * fraction * (1 - fraction) * (n_risk - n_events) / (n_risk - 1)
  } else 0
  c(sum(d$programme[failures]) - n_events * fraction, variance)
}, numeric(2))
manual_lr <- sum(components[1, ])^2 / sum(components[2, ])
stopifnot(isTRUE(all.equal(manual_lr, lr$chisq)))
# Independently maximise the Cox partial likelihood. Event times are unique,
# so Efron and Breslow partial likelihoods coincide for these data.
stopifnot(!anyDuplicated(d$months[d$event == 1]))
x <- as.matrix(d[c("programme", "age10", "previous")])
event_indices <- which(d$event == 1)
loss <- function(beta) {
  linear <- drop(x %*% beta)
  -sum(vapply(event_indices, function(i) {
    linear[i] - log(sum(exp(linear[d$months >= d$months[i]])))
  }, numeric(1)))
}
manual_cox <- optim(rep(0, ncol(x)), loss, method = "BFGS",
                    hessian = TRUE, control = list(reltol = 1e-12))
stopifnot(manual_cox$convergence == 0,
          max(abs(manual_cox$par - coef(cox))) < 1e-4)
se <- sqrt(diag(solve(manual_cox$hessian)))
stopifnot(max(abs(se - sqrt(diag(vcov(cox))))) < 1e-4)
cat("PASS: KM at 12 months, risk counts, log-rank statistic, and Cox coefficients and SEs.\n")
print(km_manual)
print(manual_lr)
print(exp(manual_cox$par))
