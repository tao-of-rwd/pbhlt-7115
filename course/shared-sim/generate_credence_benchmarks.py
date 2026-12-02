#!/usr/bin/env python3
"""Generate verified Credence semi-synthetic classroom benchmarks for PBHLT 7115.

Combines the two halves of the Credence framework (Parikh et al., ICML 2022;
https://github.com/andystats/causally-credible):
  1. Realism half (`CredenceTabularVAE`): A pure-NumPy minibatch Tabular Variational
     Autoencoder trained on clinical baseline covariates without seeing outcomes
     or treatment effects, verified out-of-sample via Standardized Mean Differences
     (SMD), two-sample Kolmogorov-Smirnov (KS) distances, and 5-fold discriminator AUROC.
  2. Truth half (`PrognosticIndex` + `EffectFunction` + designed treatment/outcome SCM):
     Explicit user-chosen confounding strength (lambda), unmeasured confounding dial
     (rho), and ground-truth treatment effects (tau_0) producing paired public-safe
     classroom files:
       - `data/credence_pneumonia_observed.csv` (analyst-visible data; zero oracle columns)
       - `data/credence_pneumonia_oracle_truth.csv` (sealed potential outcomes, ps_true, u)
       - `data/credence_pneumonia_manifest.json` (seed, parameters, overlap, fidelity summary)
     Alongside a matched `rho = 0.0` measured-confounding-only contrast on the same
     2,000 synthetic patients (`credence_pneumonia_measured_only_*.csv`).

Usage (from repository root):
    python course/shared-sim/generate_credence_benchmarks.py
"""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score
from sklearn.model_selection import StratifiedKFold
from sklearn.preprocessing import StandardScaler

BENCHMARK_SEED = 20270215
N_SYNTHETIC = 2000


def _relu(x: np.ndarray) -> np.ndarray:
    return np.maximum(0.0, x)


def _sigmoid(x: np.ndarray) -> np.ndarray:
    z = np.clip(x, -500.0, 500.0)
    return 1.0 / (1.0 + np.exp(-z))


def _logit(p: float) -> float:
    return math.log(p / (1.0 - p))


class CredenceTabularVAE:
    """Minibatch Tabular Variational Autoencoder for mixed clinical covariates."""

    def __init__(
        self,
        latent_dim: int = 10,
        hidden_dim: int = 64,
        beta: float = 0.45,
        lr: float = 2.5e-3,
        epochs: int = 90,
        batch_size: int = 128,
        seed: int = BENCHMARK_SEED,
    ) -> None:
        self.latent_dim = int(latent_dim)
        self.hidden_dim = int(hidden_dim)
        self.beta = float(beta)
        self.lr = float(lr)
        self.epochs = int(epochs)
        self.batch_size = int(batch_size)
        self.seed = int(seed)

        self.columns_: List[str] = []
        self.binary_cols_: List[str] = []
        self.cont_cols_: List[str] = []
        self.integer_cols_: set[str] = set()
        self.cont_bounds_: Dict[str, Tuple[float, float]] = {}
        self.cont_mean_: Optional[np.ndarray] = None
        self.cont_sd_: Optional[np.ndarray] = None
        self.cont_resid_sd_: Optional[np.ndarray] = None
        self.params_: Dict[str, np.ndarray] = {}
        self.history_: List[Dict[str, float]] = []

    def fit(
        self,
        df: pd.DataFrame,
        binary_cols: Optional[Sequence[str]] = None,
        integer_cols: Optional[Sequence[str]] = None,
    ) -> "CredenceTabularVAE":
        rng = np.random.default_rng(self.seed)
        clean = df.copy()
        self.columns_ = list(clean.columns)

        if binary_cols is None:
            self.binary_cols_ = [
                c
                for c in self.columns_
                if set(np.unique(clean[c].to_numpy(dtype=float))).issubset({0.0, 1.0})
            ]
        else:
            self.binary_cols_ = [c for c in binary_cols if c in clean.columns]

        self.cont_cols_ = [c for c in self.columns_ if c not in set(self.binary_cols_)]
        if integer_cols is None:
            self.integer_cols_ = {
                c
                for c in self.cont_cols_
                if np.all(
                    np.isclose(
                        clean[c].to_numpy(dtype=float),
                        np.round(clean[c].to_numpy(dtype=float)),
                    )
                )
            }
        else:
            self.integer_cols_ = set(integer_cols)

        X_bin = (
            clean[self.binary_cols_].to_numpy(dtype=float)
            if self.binary_cols_
            else np.zeros((len(clean), 0), dtype=float)
        )
        X_cont_raw = (
            clean[self.cont_cols_].to_numpy(dtype=float)
            if self.cont_cols_
            else np.zeros((len(clean), 0), dtype=float)
        )
        for idx, c in enumerate(self.cont_cols_):
            col_v = X_cont_raw[:, idx]
            self.cont_bounds_[c] = (float(np.min(col_v)), float(np.max(col_v)))

        self.cont_mean_ = X_cont_raw.mean(axis=0)
        sd = X_cont_raw.std(axis=0, ddof=0)
        self.cont_sd_ = np.where(sd > 1e-9, sd, 1.0)
        Z_cont = (X_cont_raw - self.cont_mean_) / self.cont_sd_

        XZ = np.hstack([X_bin, Z_cont])
        n_rows, in_dim = XZ.shape
        b_dim = X_bin.shape[1]
        c_dim = Z_cont.shape[1]
        h_dim = self.hidden_dim
        l_dim = self.latent_dim

        def he_init(fan_in: int, fan_out: int) -> np.ndarray:
            return rng.normal(0.0, np.sqrt(2.0 / max(1, fan_in)), size=(fan_in, fan_out))

        params: Dict[str, np.ndarray] = {
            "W_e1": he_init(in_dim, h_dim),
            "b_e1": np.zeros(h_dim),
            "W_mu": he_init(h_dim, l_dim) * 0.5,
            "b_mu": np.zeros(l_dim),
            "W_lv": he_init(h_dim, l_dim) * 0.2,
            "b_lv": np.zeros(l_dim),
            "W_d1": he_init(l_dim, h_dim),
            "b_d1": np.zeros(h_dim),
            "W_out": he_init(h_dim, in_dim) * 0.5,
            "b_out": np.zeros(in_dim),
        }
        m_adam = {k: np.zeros_like(v) for k, v in params.items()}
        v_adam = {k: np.zeros_like(v) for k, v in params.items()}
        step_t = 0
        self.history_ = []

        for ep in range(self.epochs):
            perm = rng.permutation(n_rows)
            ep_recon, ep_kl, n_seen = 0.0, 0.0, 0

            for start in range(0, n_rows, self.batch_size):
                batch = XZ[perm[start : start + self.batch_size]]
                bs = len(batch)
                if bs == 0:
                    continue
                step_t += 1

                pre_e1 = batch @ params["W_e1"] + params["b_e1"]
                h_e = _relu(pre_e1)
                mu = h_e @ params["W_mu"] + params["b_mu"]
                logvar = np.clip(h_e @ params["W_lv"] + params["b_lv"], -8.0, 6.0)
                std = np.exp(0.5 * logvar)
                eps = rng.normal(0.0, 1.0, size=mu.shape)
                z_lat = mu + std * eps

                pre_d1 = z_lat @ params["W_d1"] + params["b_d1"]
                h_d = _relu(pre_d1)
                out = h_d @ params["W_out"] + params["b_out"]

                g_out = np.zeros_like(out)
                recon_loss = 0.0
                if b_dim > 0:
                    logits_b = out[:, :b_dim]
                    target_b = batch[:, :b_dim]
                    probs_b = _sigmoid(logits_b)
                    bce = (
                        np.maximum(logits_b, 0.0)
                        - logits_b * target_b
                        + np.log1p(np.exp(-np.abs(logits_b)))
                    )
                    recon_loss += float(np.sum(bce)) / bs
                    g_out[:, :b_dim] = (probs_b - target_b) / bs
                if c_dim > 0:
                    pred_c = out[:, b_dim:]
                    target_c = batch[:, b_dim:]
                    diff_c = pred_c - target_c
                    recon_loss += float(np.sum(diff_c**2)) / bs
                    g_out[:, b_dim:] = (2.0 * diff_c) / bs

                kl_loss = float(-0.5 * np.sum(1.0 + logvar - mu**2 - np.exp(logvar))) / bs
                ep_recon += recon_loss * bs
                ep_kl += kl_loss * bs
                n_seen += bs

                grads: Dict[str, np.ndarray] = {}
                grads["W_out"] = h_d.T @ g_out
                grads["b_out"] = np.sum(g_out, axis=0)

                g_hd = g_out @ params["W_out"].T
                g_pre_d1 = g_hd * (pre_d1 > 0.0)
                grads["W_d1"] = z_lat.T @ g_pre_d1
                grads["b_d1"] = np.sum(g_pre_d1, axis=0)

                g_z = g_pre_d1 @ params["W_d1"].T
                g_mu = g_z + (self.beta * mu) / bs
                g_lv = g_z * (0.5 * std * eps) + (0.5 * self.beta * (np.exp(logvar) - 1.0)) / bs

                grads["W_mu"] = h_e.T @ g_mu
                grads["b_mu"] = np.sum(g_mu, axis=0)
                grads["W_lv"] = h_e.T @ g_lv
                grads["b_lv"] = np.sum(g_lv, axis=0)

                g_he = g_mu @ params["W_mu"].T + g_lv @ params["W_lv"].T
                g_pre_e1 = g_he * (pre_e1 > 0.0)
                grads["W_e1"] = batch.T @ g_pre_e1
                grads["b_e1"] = np.sum(g_pre_e1, axis=0)

                b1, b2, eps_a = 0.9, 0.999, 1e-8
                bc1 = 1.0 - b1**step_t
                bc2 = 1.0 - b2**step_t
                for k in params:
                    g_clip = np.clip(grads[k], -5.0, 5.0)
                    m_adam[k] = b1 * m_adam[k] + (1.0 - b1) * g_clip
                    v_adam[k] = b2 * v_adam[k] + (1.0 - b2) * (g_clip**2)
                    m_hat = m_adam[k] / bc1
                    v_hat = v_adam[k] / bc2
                    params[k] -= self.lr * m_hat / (np.sqrt(v_hat) + eps_a)

            self.history_.append(
                {
                    "epoch": ep + 1,
                    "recon_loss": round(ep_recon / max(1, n_seen), 4),
                    "kl_loss": round(ep_kl / max(1, n_seen), 4),
                }
            )

        h_e_all = _relu(XZ @ params["W_e1"] + params["b_e1"])
        mu_all = h_e_all @ params["W_mu"] + params["b_mu"]
        out_all = _relu(mu_all @ params["W_d1"] + params["b_d1"]) @ params["W_out"] + params["b_out"]
        resid = Z_cont - out_all[:, b_dim:]
        self.cont_resid_sd_ = np.std(resid, axis=0, ddof=0)
        self.params_ = params
        return self

    def sample(self, n: int, seed: int) -> pd.DataFrame:
        rng = np.random.default_rng(int(seed))
        z_lat = rng.normal(0.0, 1.0, size=(int(n), self.latent_dim))
        h_d = _relu(z_lat @ self.params_["W_d1"] + self.params_["b_d1"])
        out = h_d @ self.params_["W_out"] + self.params_["b_out"]

        b_dim = len(self.binary_cols_)
        c_dim = len(self.cont_cols_)
        cols_out: Dict[str, np.ndarray] = {}

        if b_dim > 0:
            probs = _sigmoid(out[:, :b_dim])
            draws_b = rng.binomial(1, probs).astype(int)
            for idx, col in enumerate(self.binary_cols_):
                cols_out[col] = draws_b[:, idx]

        if c_dim > 0 and self.cont_mean_ is not None and self.cont_sd_ is not None and self.cont_resid_sd_ is not None:
            z_dec = out[:, b_dim:] + rng.normal(0.0, 1.0, size=(int(n), c_dim)) * self.cont_resid_sd_
            x_raw = z_dec * self.cont_sd_ + self.cont_mean_
            for idx, col in enumerate(self.cont_cols_):
                lo, hi = self.cont_bounds_[col]
                vals = np.clip(x_raw[:, idx], lo, hi)
                if col in self.integer_cols_:
                    cols_out[col] = np.round(vals).astype(int)
                else:
                    cols_out[col] = np.round(vals, 2)

        return pd.DataFrame({c: cols_out[c] for c in self.columns_})


class PrognosticIndex:
    """Standardized weighted prognostic index adapted from causally-credible/app/dgp.py."""

    def __init__(self, weights: Dict[str, float]) -> None:
        self.weight_map = dict(weights)
        self.columns_: List[str] = []
        self.mean_: np.ndarray = np.zeros(0)
        self.sd_: np.ndarray = np.ones(0)
        self.w_vec_: np.ndarray = np.zeros(0)
        self.raw_mean_: float = 0.0
        self.raw_sd_: float = 1.0

    def fit(self, df: pd.DataFrame) -> "PrognosticIndex":
        self.columns_ = list(df.columns)
        X = df.to_numpy(dtype=float)
        self.mean_ = X.mean(axis=0)
        sd = X.std(axis=0, ddof=0)
        self.sd_ = np.where(sd > 1e-9, sd, 1.0)
        self.w_vec_ = np.array([self.weight_map[c] for c in self.columns_], dtype=float)
        raw = ((X - self.mean_) / self.sd_) @ self.w_vec_
        self.raw_mean_ = float(raw.mean())
        raw_sd = float(raw.std(ddof=0))
        self.raw_sd_ = raw_sd if raw_sd > 1e-9 else 1.0
        return self

    def standardized(self, df: pd.DataFrame) -> np.ndarray:
        X = df[self.columns_].to_numpy(dtype=float)
        raw = ((X - self.mean_) / self.sd_) @ self.w_vec_
        return (raw - self.raw_mean_) / self.raw_sd_


def _ks_two_sample(a: np.ndarray, b: np.ndarray) -> float:
    a_s = np.sort(a)
    b_s = np.sort(b)
    grid = np.unique(np.concatenate([a_s, b_s]))
    cdf_a = np.searchsorted(a_s, grid, side="right") / max(1, len(a_s))
    cdf_b = np.searchsorted(b_s, grid, side="right") / max(1, len(b_s))
    return float(np.max(np.abs(cdf_a - cdf_b)))


def credence_realism_diagnostics(
    real_df: pd.DataFrame, synth_df: pd.DataFrame, seed: int = BENCHMARK_SEED
) -> Dict[str, object]:
    """Evaluate Credence covariate fidelity against held-out source rows."""
    cols = [c for c in real_df.columns if c in synth_df.columns]
    smds: Dict[str, float] = {}
    ks_map: Dict[str, float] = {}

    for c in cols:
        r_v = real_df[c].to_numpy(dtype=float)
        s_v = synth_df[c].to_numpy(dtype=float)
        pooled_sd = math.sqrt(0.5 * (float(np.var(r_v, ddof=1)) + float(np.var(s_v, ddof=1))))
        smds[c] = round(abs(float(np.mean(r_v)) - float(np.mean(s_v))) / max(1e-9, pooled_sd), 4)
        ks_map[c] = round(_ks_two_sample(r_v, s_v), 4)

    X_disc = np.vstack([real_df[cols].to_numpy(dtype=float), synth_df[cols].to_numpy(dtype=float)])
    y_disc = np.concatenate([np.zeros(len(real_df), dtype=int), np.ones(len(synth_df), dtype=int)])

    skf = StratifiedKFold(n_splits=5, shuffle=True, random_state=seed)
    aucs: List[float] = []
    for tr_idx, te_idx in skf.split(X_disc, y_disc):
        scaler = StandardScaler().fit(X_disc[tr_idx])
        clf = LogisticRegression(max_iter=500).fit(scaler.transform(X_disc[tr_idx]), y_disc[tr_idx])
        probs = clf.predict_proba(scaler.transform(X_disc[te_idx]))[:, 1]
        aucs.append(float(roc_auc_score(y_disc[te_idx], probs)))

    smd_vals = list(smds.values())
    ks_vals = list(ks_map.values())
    return {
        "n_reference_holdout": int(len(real_df)),
        "n_synthetic": int(len(synth_df)),
        "median_smd": round(float(np.median(smd_vals)), 4),
        "max_smd": round(float(np.max(smd_vals)), 4),
        "median_ks": round(float(np.median(ks_vals)), 4),
        "max_ks": round(float(np.max(ks_vals)), 4),
        "discriminator_5fold_auc": round(float(np.mean(aucs)), 4),
        "per_feature_smd": smds,
        "per_feature_ks": ks_map,
    }


def _generate_reference_clinical_covariates(n_total: int = 4000, seed: int = BENCHMARK_SEED) -> pd.DataFrame:
    """Create a correlated adult respiratory outpatient population (covariates only)."""
    rng = np.random.default_rng(seed)
    latent_health = rng.normal(0.0, 1.0, n_total)
    age = np.clip(np.round(67.0 + 11.5 * rng.normal(0.0, 1.0, n_total) + 3.0 * latent_health, 1), 40.0, 95.0)
    female = rng.binomial(1, 0.52, n_total)
    age_z = (age - 67.0) / 11.5

    copd = rng.binomial(1, _sigmoid(-1.35 + 0.55 * age_z + 0.70 * latent_health - 0.15 * female))
    prior_pneumonia = rng.binomial(
        1, _sigmoid(-1.55 + 0.50 * age_z + 0.85 * copd + 0.65 * latent_health)
    )
    comorbidity_count = np.clip(
        rng.poisson(np.exp(0.35 + 0.28 * age_z + 0.35 * copd + 0.32 * np.maximum(latent_health, -1.5))),
        0,
        6,
    ).astype(int)
    baseline_frailty = np.clip(
        np.round(
            3.8
            + 0.85 * age_z
            + 0.90 * copd
            + 0.75 * prior_pneumonia
            + 0.35 * comorbidity_count
            + 0.80 * latent_health
            + rng.normal(0.0, 0.65, n_total),
            2,
        ),
        0.5,
        9.5,
    )
    prior_vax = rng.binomial(
        1,
        _sigmoid(-0.65 + 0.65 * age_z + 0.55 * prior_pneumonia + 0.45 * copd + 0.18 * comorbidity_count),
    )

    return pd.DataFrame(
        {
            "age": age,
            "female": female,
            "copd": copd,
            "prior_pneumonia": prior_pneumonia,
            "prior_vax": prior_vax,
            "comorbidity_count": comorbidity_count,
            "baseline_frailty": baseline_frailty,
        }
    )


def _simulate_truth_half(
    X_synth: pd.DataFrame,
    prog_index: PrognosticIndex,
    tau_0: float,
    heterogeneity: float,
    lambda_overlap: float,
    rho_unmeasured: float,
    p_treat: float,
    sd_y: float,
    seed: int,
) -> Tuple[pd.DataFrame, pd.DataFrame, Dict[str, object]]:
    """Apply explicit structural equations to Credence-sampled covariates."""
    n = len(X_synth)
    treat_rng = np.random.default_rng(np.random.SeedSequence([int(seed), 10]))
    out_rng = np.random.default_rng(np.random.SeedSequence([int(seed), 20]))

    m_x = prog_index.standardized(X_synth)
    age_nl = np.maximum(0.0, (X_synth["age"].to_numpy(dtype=float) - 70.0) / 10.0) ** 2
    frailty_copd = X_synth["copd"].to_numpy(dtype=float) * (
        (X_synth["baseline_frailty"].to_numpy(dtype=float) - 4.5) / 2.0
    )

    # Unmeasured clinical instability U ~ N(0, 1), drawn on a fixed stream so
    # rho = 0.0 and rho > 0 share identical synthetic patients and exogenous draws.
    u = treat_rng.standard_normal(n)
    logit_measured = _logit(p_treat) + lambda_overlap * m_x + 0.25 * frailty_copd
    ps_measured = _sigmoid(logit_measured)
    ps_true = _sigmoid(logit_measured + rho_unmeasured * u)
    u_treat_unif = treat_rng.random(n)
    vax = (u_treat_unif < ps_true).astype(int)

    # Continuous 30-day respiratory recovery score (higher = healthier recovery).
    # Sicker/older patients (higher m_x and u) get vaccinated more often (lambda > 0, rho >= 0)
    # and have lower baseline recovery y0 -> confounding by indication.
    eps_y = out_rng.normal(0.0, sd_y, n)
    gamma_u = 0.85
    y0 = 72.0 - 6.8 * m_x - 1.35 * age_nl - gamma_u * rho_unmeasured * sd_y * u + eps_y
    ite = tau_0 + heterogeneity * sd_y * m_x
    y1 = y0 + ite
    recovery_score = np.where(vax == 1, y1, y0)

    # Binary 1-year pneumonia hospitalization outcome (Pneumonia Vaccine Paradox).
    # Vaccination lowers hospitalization probability (log-OR = -0.78), while higher
    # m_x, prior_pneumonia, and u elevate risk.
    prior_pn = X_synth["prior_pneumonia"].to_numpy(dtype=float)
    lp_hosp_0 = -2.30 + 0.92 * m_x + 0.55 * prior_pn + 0.22 * age_nl + 0.90 * rho_unmeasured * u
    lp_hosp_1 = lp_hosp_0 - 0.78
    hosp_p0 = _sigmoid(lp_hosp_0)
    hosp_p1 = _sigmoid(lp_hosp_1)
    u_hosp_unif = out_rng.random(n)
    hosp_y0 = (u_hosp_unif < hosp_p0).astype(int)
    hosp_y1 = (u_hosp_unif < hosp_p1).astype(int)
    hosp_ite = hosp_y1 - hosp_y0
    hospitalized = np.where(vax == 1, hosp_y1, hosp_y0)

    ids = np.arange(1, n + 1, dtype=int)
    observed = pd.DataFrame({"id": ids})
    for col in X_synth.columns:
        observed[col] = X_synth[col].to_numpy()
    observed["vax"] = vax
    observed["hospitalized"] = hospitalized
    observed["recovery_score"] = np.round(recovery_score, 3)

    oracle = pd.DataFrame(
        {
            "id": ids,
            "y0": np.round(y0, 4),
            "y1": np.round(y1, 4),
            "ite": np.round(ite, 4),
            "hosp_p0": np.round(hosp_p0, 5),
            "hosp_p1": np.round(hosp_p1, 5),
            "hosp_y0": hosp_y0,
            "hosp_y1": hosp_y1,
            "hosp_ite": hosp_ite,
            "ps_true": np.round(ps_true, 5),
            "ps_measured": np.round(ps_measured, 5),
            "u": np.round(u, 5),
        }
    )

    naive_rec = float(
        observed.loc[observed["vax"] == 1, "recovery_score"].mean()
        - observed.loc[observed["vax"] == 0, "recovery_score"].mean()
    )
    naive_hosp_rd = float(
        observed.loc[observed["vax"] == 1, "hospitalized"].mean()
        - observed.loc[observed["vax"] == 0, "hospitalized"].mean()
    )
    summary = {
        "n": int(n),
        "tau_0": float(tau_0),
        "heterogeneity": float(heterogeneity),
        "lambda": float(lambda_overlap),
        "rho": float(rho_unmeasured),
        "p_treat_target": float(p_treat),
        "treated_fraction": round(float(vax.mean()), 4),
        "ps_true_min": round(float(ps_true.min()), 4),
        "ps_true_max": round(float(ps_true.max()), 4),
        "pct_extreme_ps_005_095": round(float(np.mean((ps_true < 0.05) | (ps_true > 0.95))), 4),
        "true_ate_recovery_score": round(float(np.mean(y1 - y0)), 4),
        "naive_diff_recovery_score": round(naive_rec, 4),
        "true_rd_hospitalized_model": round(float(np.mean(hosp_p1 - hosp_p0)), 4),
        "true_rd_hospitalized_sample": round(float(np.mean(hosp_y1 - hosp_y0)), 4),
        "naive_rd_hospitalized": round(naive_hosp_rd, 4),
    }
    return observed, oracle, summary


def main() -> int:
    out_dir = Path(__file__).resolve().parent / "data"
    out_dir.mkdir(parents=True, exist_ok=True)

    ref_df = _generate_reference_clinical_covariates(n_total=4000, seed=BENCHMARK_SEED)
    train_df = ref_df.iloc[:3000].reset_index(drop=True)
    holdout_df = ref_df.iloc[3000:].reset_index(drop=True)

    vae = CredenceTabularVAE(
        latent_dim=10,
        hidden_dim=64,
        beta=0.45,
        lr=2.5e-3,
        epochs=90,
        batch_size=128,
        seed=BENCHMARK_SEED,
    ).fit(
        train_df,
        binary_cols=["female", "copd", "prior_pneumonia", "prior_vax"],
        integer_cols=["comorbidity_count"],
    )

    X_synth = vae.sample(n=N_SYNTHETIC, seed=BENCHMARK_SEED + 101)
    fidelity = credence_realism_diagnostics(holdout_df, X_synth, seed=BENCHMARK_SEED)

    prog_weights = {
        "age": 0.24,
        "female": -0.04,
        "copd": 0.20,
        "prior_pneumonia": 0.22,
        "prior_vax": 0.12,
        "comorbidity_count": 0.18,
        "baseline_frailty": 0.26,
    }
    prog_index = PrognosticIndex(prog_weights).fit(train_df)

    # Primary classroom benchmark: realistic measured confounding (lambda = 1.35)
    # paired with moderate hidden acuity U (rho = 0.45) so naive estimates flip sign,
    # covariate adjustment removes the bulk of bias, and oracle U explains the residual gap.
    obs_main, oracle_main, summary_main = _simulate_truth_half(
        X_synth=X_synth,
        prog_index=prog_index,
        tau_0=5.0,
        heterogeneity=0.15,
        lambda_overlap=1.35,
        rho_unmeasured=0.45,
        p_treat=0.48,
        sd_y=8.0,
        seed=BENCHMARK_SEED + 202,
    )

    # Companion benchmark on the exact same 2,000 synthetic patients with rho = 0.0
    # (conditional exchangeability holds given observed covariates).
    obs_clean, oracle_clean, summary_clean = _simulate_truth_half(
        X_synth=X_synth,
        prog_index=prog_index,
        tau_0=5.0,
        heterogeneity=0.15,
        lambda_overlap=1.35,
        rho_unmeasured=0.0,
        p_treat=0.48,
        sd_y=8.0,
        seed=BENCHMARK_SEED + 202,
    )

    # Safety assertions: observed CSVs must never leak oracle columns.
    forbidden_obs_cols = {"y0", "y1", "ite", "ps_true", "ps_measured", "u", "hosp_p0", "hosp_p1", "hosp_y0", "hosp_y1", "hosp_ite"}
    assert forbidden_obs_cols.isdisjoint(obs_main.columns), "Oracle leak in observed CSV!"
    assert forbidden_obs_cols.isdisjoint(obs_clean.columns), "Oracle leak in measured-only observed CSV!"
    assert len(obs_main) == N_SYNTHETIC and len(oracle_main) == N_SYNTHETIC

    obs_main.to_csv(out_dir / "credence_pneumonia_observed.csv", index=False)
    oracle_main.to_csv(out_dir / "credence_pneumonia_oracle_truth.csv", index=False)
    obs_clean.to_csv(out_dir / "credence_pneumonia_measured_only_observed.csv", index=False)
    oracle_clean.to_csv(out_dir / "credence_pneumonia_measured_only_oracle_truth.csv", index=False)

    manifest = {
        "benchmark_name": "pbhlt7115_credence_pneumonia_v1",
        "framework": "Credence semi-synthetic tabular VAE + structural DGP (https://github.com/andystats/causally-credible)",
        "seed": BENCHMARK_SEED,
        "n": N_SYNTHETIC,
        "tau_0": 5.0,
        "lambda": 1.35,
        "rho": 0.45,
        "observed_columns": list(obs_main.columns),
        "oracle_columns": list(oracle_main.columns),
        "prognostic_weights": prog_weights,
        "primary_regime_with_hidden_u": {
            "observed_file": "credence_pneumonia_observed.csv",
            "oracle_file": "credence_pneumonia_oracle_truth.csv",
            **summary_main,
        },
        "companion_regime_measured_only": {
            "observed_file": "credence_pneumonia_measured_only_observed.csv",
            "oracle_file": "credence_pneumonia_measured_only_oracle_truth.csv",
            **summary_clean,
        },
        "covariate_fidelity_summary": fidelity,
        "vae_training_tail": vae.history_[-3:],
    }
    (out_dir / "credence_pneumonia_manifest.json").write_text(
        json.dumps(manifest, indent=2) + "\n", encoding="utf-8"
    )

    print("Credence semi-synthetic pneumonia benchmarks generated and verified:")
    print(f"  - Rows: n = {N_SYNTHETIC}, median SMD = {fidelity['median_smd']:.4f}, max SMD = {fidelity['max_smd']:.4f}, 5-fold AUROC = {fidelity['discriminator_5fold_auc']:.4f}")
    print(f"  - Primary (rho=0.45): true ATE (recovery) = {summary_main['true_ate_recovery_score']:+.3f}, naive = {summary_main['naive_diff_recovery_score']:+.3f}; true RD (hosp) = {summary_main['true_rd_hospitalized_sample']:+.4f}, naive = {summary_main['naive_rd_hospitalized']:+.4f}")
    print(f"  - Measured-only (rho=0.00): true ATE (recovery) = {summary_clean['true_ate_recovery_score']:+.3f}, naive = {summary_clean['naive_diff_recovery_score']:+.3f}; true RD (hosp) = {summary_clean['true_rd_hospitalized_sample']:+.4f}, naive = {summary_clean['naive_rd_hospitalized']:+.4f}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
