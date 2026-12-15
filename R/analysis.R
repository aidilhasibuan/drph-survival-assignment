library(survival)
d <- read.csv("data/synthetic.csv")
stopifnot(nrow(d) > 0, all(complete.cases(d)), all(d$months > 0 & d$months <= 24),
          all(d$event %in% 0:1), all(d$programme %in% 0:1),
          all(d$previous %in% 0:1), all(d$age >= 30 & d$age <= 85),
          all(d$event[d$months == 24] == 0))
d$group <- factor(d$programme, levels = 0:1,
                  labels = c("Usual follow-up", "Follow-up programme"))
d$age10 <- (d$age - 58) / 10
km <- survfit(Surv(months, event) ~ group, data = d, conf.type = "log")
lr <- survdiff(Surv(months, event) ~ group, data = d)
lr_p <- pchisq(lr$chisq, df = 1, lower.tail = FALSE)
cox <- coxph(Surv(months, event) ~ programme + age10 + previous,
             data = d, ties = "efron", x = TRUE)
ph <- cox.zph(cox)
spline_cox <- update(cox, . ~ . - age10 + splines::ns(age10, df = 3))
age_p <- anova(cox, spline_cox)[2, "Pr(>|Chi|)"]
influence <- residuals(cox, type = "dfbeta")
biggest <- which.max(abs(influence[, 1]))
drop_one <- update(cox, data = d[-biggest, ])
med <- summary(km)$table
at12 <- summary(km, times = 12)$surv
risk_times <- seq(0, 24, by = 6)
risk_counts <- vapply(split(d, d$group), function(g) {
  vapply(risk_times, function(t) sum(g$months >= t), integer(1))
}, integer(length(risk_times)))
cox_sum <- summary(cox)
fmt <- function(x, digits = 2) formatC(x, digits = digits, format = "f")
pval <- function(x) format.pval(x, digits = 3, eps = 0.001)
hr <- cox_sum$conf.int[1, "exp(coef)"]
