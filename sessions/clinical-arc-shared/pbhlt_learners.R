# PBHLT 7115 Clinical Arc: one teaching learner for SuperLearner, tmle and lmtp.
#
# Why it exists. In the simulated ICU, turning protects only on immobile days.
# A main-effects logistic regression (SL.glm) fits ONE treatment coefficient, an
# average over immobile and mobile days. Under "always adequate" that diluted
# coefficient is applied on every day and the errors roughly cancel; under
# "adequate on immobile days" it is applied only where the true effect is large,
# so the estimate is pulled toward zero. A learner library has to be able to
# represent the effect modification you care about. SL.glm.trt_imm is SL.glm
# plus treatment-by-immobility terms, so the Super Learner can choose it.
#
# Treatment columns are recognised by name: "A" (tmle, the point row) or "A_d"
# (lmtp and ltmle, day d). Each A_d is interacted with immobile_d of the same day;
# a bare "A" is interacted with every immobile_* column present. With no
# treatment column in X (a propensity regression) it is plain SL.glm.

SL.glm.trt_imm <- function(Y, X, newX, family, obsWeights, ...) {
  add_terms <- function(D) {
    D <- as.data.frame(D)
    trt <- grep("^A(_[0-9]+)?$", names(D), value = TRUE)
    for (a in trt) {
      day <- sub("^A_?", "", a)
      imm <- if (nzchar(day)) intersect(paste0("immobile_", day), names(D)) else grep("^immobile_", names(D), value = TRUE)
      for (m in imm) D[[paste0(a, "_x_", m)]] <- D[[a]] * D[[m]]
    }
    D
  }
  Xa <- add_terms(X); newXa <- add_terms(newX)
  fit <- suppressWarnings(stats::glm(Y ~ ., data = Xa, family = family, weights = obsWeights,
                                     model = FALSE))
  pred <- suppressWarnings(stats::predict(fit, newdata = newXa, type = "response"))
  out <- list(pred = pred, fit = structure(list(object = fit, add_terms = add_terms), class = "SL.glm.trt_imm"))
  out
}

predict.SL.glm.trt_imm <- function(object, newdata, ...) {
  suppressWarnings(stats::predict(object$object, newdata = object$add_terms(newdata), type = "response"))
}
