"""Figures for the final report (report.typ).

Run from the repository root:
    python3 report/report-figures.py

Every figure reproduces a result from the notebook
notebook/MTH330_Term_Project_Trade_Execution_Horizon.ipynb with the same inputs and the
same random seed, styled to match Checkpoint 2. Outputs:
    report/fig-tradeoff.svg     Figure 1: (a) the trade-off, (b) equal percentage increases
    report/fig-limits.svg       Figure 2: best allowed duration against sigma and lambda
    report/fig-simulation.svg   Figure 3: (a) step-by-step sale, (b) random-price sales
"""

from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.ticker import FuncFormatter

OUT = Path(__file__).parent
plt.rcParams.update({"font.size": 9, "axes.titlesize": 10, "svg.fonttype": "path"})
SIGMA_COLOUR, LAM_COLOUR = "#1f5fa8", "#c2571a"   # same colours as Checkpoint 2
thousands = FuncFormatter(lambda value, _: f"{value:,.0f}")

# Illustrative inputs from Checkpoint 2 (Section 3.1 of the notebook).
Q0, eta0, sigma0, lam0 = 100_000.0, 3e-5, 0.05, 1e-5
T_min, T_max = 5, 240


def J(T, sigma=sigma0, lam=lam0):
    return eta0 * Q0**2 / T + lam * sigma**2 * Q0**2 * T / 3


def T_star(sigma=sigma0, lam=lam0):
    return np.sqrt(3 * eta0 / (lam * sigma**2))


def best_duration(sigma=sigma0, lam=lam0):
    return min(max(T_star(sigma, lam), T_min), T_max)


T0 = T_star()

# ---------------------------------------------------------------------------
# Figure 1: (a) impact, risk and J(T); (b) equal percentage increases
# ---------------------------------------------------------------------------
fig, (ax_a, ax_b) = plt.subplots(1, 2, figsize=(7.6, 2.75))
T_plot = np.linspace(T_min, T_max, 1000)
ax_a.plot(T_plot, eta0 * Q0**2 / T_plot, color="0.45", lw=1.6, ls="--", label=r"impact cost $\eta Q^2/T$")
ax_a.plot(T_plot, lam0 * sigma0**2 * Q0**2 * T_plot / 3, color="0.45", lw=1.6, ls="-.",
          label=r"risk penalty $\lambda\sigma^2Q^2T/3$")
ax_a.plot(T_plot, J(T_plot), color="black", lw=2.2, label=r"score $J(T)$")
ax_a.plot(T0, J(T0), "o", color="black", ms=5)
ax_a.annotate(f"$T^*$ = {T0:.0f} min\n$J(T^*)$ = \\${J(T0):,.0f}", (T0, J(T0)),
              xytext=(T0 + 30, J(T0) + 17_000), arrowprops=dict(arrowstyle="->", lw=0.8))
for T_end in (T_min, T_max):
    ax_a.axvline(T_end, color="0.6", lw=0.8, ls=":")
ax_a.set_ylim(0, 62_000)
ax_a.yaxis.set_major_formatter(thousands)
ax_a.set_xlabel(r"sale duration $T$ (minutes)")
ax_a.set_ylabel("dollars")
ax_a.set_title("(a) Impact falls, risk rises, the total bottoms out")
ax_a.legend(fontsize=8, loc="upper right", facecolor="white", edgecolor="none", framealpha=1)
ax_a.grid(alpha=0.25)

pcts = np.linspace(0, 100, 401)
fac = 1 + pcts / 100
ax_b.plot(pcts, [best_duration(sigma=sigma0 * f) for f in fac], color=SIGMA_COLOUR, lw=2,
          label=r"raise volatility $\sigma$ only")
ax_b.plot(pcts, [best_duration(lam=lam0 * f) for f in fac], color=LAM_COLOUR, lw=2, ls="--",
          label=r"raise risk aversion $\lambda$ only")
for pct in (10, 25, 50, 100):
    f = 1 + pct / 100
    ax_b.plot(pct, best_duration(sigma=sigma0 * f), "o", color=SIGMA_COLOUR, ms=4)
    ax_b.plot(pct, best_duration(lam=lam0 * f), "s", color=LAM_COLOUR, ms=4)
ax_b.annotate("30.00 min", (100, 30), xytext=(84, 26.5), fontsize=8)
ax_b.annotate("42.43 min", (100, best_duration(lam=2 * lam0)), xytext=(84, 45.5), fontsize=8)
ax_b.axhline(T0, color="0.6", lw=0.8, ls=":")
ax_b.text(1, T0 + 0.8, f"baseline $T^*$ = {T0:.0f} min", fontsize=8, color="0.35")
ax_b.set_xlim(0, 100)
ax_b.set_ylim(25, 65)
ax_b.set_xlabel("percentage increase in the chosen input (%)")
ax_b.set_ylabel(r"preferred duration $T^*$ (minutes)")
ax_b.set_title("(b) Equal percentage increases, unequal effects")
ax_b.legend(frameon=False, fontsize=8, loc="lower left")
ax_b.grid(alpha=0.25)
fig.tight_layout()
fig.savefig(OUT / "fig-tradeoff.svg", bbox_inches="tight", pad_inches=0.03)
plt.close(fig)

# ---------------------------------------------------------------------------
# Figure 2: best allowed duration as sigma or lambda varies (log-log)
# ---------------------------------------------------------------------------
thresholds = {
    "sigma": {"T_min": np.sqrt(3 * eta0 / lam0) / T_min, "T_max": np.sqrt(3 * eta0 / lam0) / T_max},
    "lambda": {"T_min": 3 * eta0 / (sigma0**2 * T_min**2), "T_max": 3 * eta0 / (sigma0**2 * T_max**2)},
}
fig, axes = plt.subplots(1, 2, figsize=(7.6, 2.75), sharey=True)
panels = [
    (axes[0], "sigma", sigma0, np.logspace(np.log10(0.02), np.log10(200), 600), r"\sigma", SIGMA_COLOUR, "-",
     r"volatility $\sigma$ (dollars/(share$\cdot\sqrt{\mathrm{min}}$))", "(a) Varying volatility"),
    (axes[1], "lambda", lam0, np.logspace(np.log10(0.002), np.log10(2000), 600), r"\lambda", LAM_COLOUR, "--",
     r"risk aversion $\lambda$ (1/dollar)", "(b) Varying risk aversion"),
]
labels = {"sigma": {"T_min": r"$\sigma$ = 0.6 (12$\times$)", "T_max": r"$\sigma$ = 0.0125 (0.25$\times$)"},
          "lambda": {"T_min": r"$\lambda$ = 1.44$\times10^{-3}$ (144$\times$)",
                     "T_max": r"$\lambda$ = 6.25$\times10^{-7}$ (0.0625$\times$)"}}
for ax, key, base, mults, name, colour, ls, xlabel, title in panels:
    x_vals = base * mults
    curve = [best_duration(**{"sigma" if key == "sigma" else "lam": v}) for v in x_vals]
    edges = thresholds[key]
    ax.axvspan(x_vals[0], edges["T_max"], color="0.5", alpha=0.13, lw=0)
    ax.axvspan(edges["T_min"], x_vals[-1], color="0.5", alpha=0.13, lw=0)
    ax.plot(x_vals, curve, color=colour, lw=2, ls=ls)
    for T_end in (T_min, T_max):
        ax.axhline(T_end, color="0.6", lw=0.8, ls=":")
    ax.plot(edges["T_min"], T_min, "o", color=colour, ms=5)
    ax.plot(edges["T_max"], T_max, "o", color=colour, ms=5)
    ax.annotate(labels[key]["T_min"], (edges["T_min"], T_min), textcoords="offset points",
                xytext=(7, 5), ha="left", fontsize=7.5)
    ax.annotate(labels[key]["T_max"], (edges["T_max"], T_max), textcoords="offset points",
                xytext=(7, 5), ha="left", fontsize=7.5)
    ax.text(np.sqrt(x_vals[0] * edges["T_max"]), 60, "pinned at\n$T_{\\max}$", ha="center", fontsize=7.5, color="0.3")
    ax.text(np.sqrt(edges["T_min"] * x_vals[-1]), 14, "pinned at\n$T_{\\min}$", ha="center", fontsize=7.5, color="0.3")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_yticks([5, 10, 20, 50, 100, 240])
    ax.yaxis.set_major_formatter(plt.ScalarFormatter())
    ax.yaxis.set_minor_formatter(plt.NullFormatter())
    ax.set_xlim(x_vals[0], x_vals[-1])
    ax.set_ylim(3.5, 400)
    ax.set_xlabel(xlabel + ", log scale")
    ax.set_title(title)
    ax.grid(alpha=0.25, which="major")
axes[0].set_ylabel(r"best allowed duration $T_{\mathrm{pref}}$ (min)")
fig.tight_layout()
fig.savefig(OUT / "fig-limits.svg", bbox_inches="tight", pad_inches=0.03)
plt.close(fig)

# ---------------------------------------------------------------------------
# Figure 3: the two simulations (same code and seed as notebook Section 3.7)
# ---------------------------------------------------------------------------
dt_step = 0.1
sim_durations = np.arange(T_min, T_max + 1)
sim_scores = []
for T_sim in sim_durations:
    n_steps = int(round(T_sim / dt_step))
    v_sim = Q0 / T_sim
    shares_left, total = Q0, 0.0
    for _ in range(n_steps):
        sold = v_sim * dt_step
        held = shares_left - sold / 2
        total += eta0 * v_sim**2 * dt_step + lam0 * sigma0**2 * held**2 * dt_step
        shares_left -= sold
    sim_scores.append(total)
sim_scores = np.array(sim_scores)
sim_best = sim_durations[np.argmin(sim_scores)]
print(f"Simulation 1: largest relative gap {np.max(np.abs(sim_scores / J(sim_durations) - 1)):.1e}, "
      f"cheapest duration {sim_best} min")

rng = np.random.default_rng(330)
S0, n_sales = 50.0, 4_000
shortfalls = {}
for T_sim in (30, 60, 120):
    n_steps = int(round(T_sim / dt_step))
    v_sim = Q0 / T_sim
    price_steps = sigma0 * np.sqrt(dt_step) * rng.standard_normal((n_sales, n_steps))
    prices = S0 + np.cumsum(price_steps, axis=1)
    received = np.sum(v_sim * dt_step * (prices - eta0 * v_sim), axis=1)
    shortfalls[T_sim] = Q0 * S0 - received
    sf = shortfalls[T_sim]
    print(f"Simulation 2, T = {T_sim:>3}: mean {sf.mean():,.0f}, lambda*var {lam0 * sf.var(ddof=1):,.0f}, "
          f"sd {sf.std(ddof=1):,.0f}")

fig, (ax_a, ax_b) = plt.subplots(1, 2, figsize=(7.6, 2.75))
ax_a.plot(T_plot, J(T_plot), color="black", lw=1.8, label=r"formula $J(T)$")
ax_a.plot(sim_durations[::5], sim_scores[::5], "o", ms=3.5, color="#2e7d32", label="simulated sale (every 5 min)")
ax_a.plot(sim_best, sim_scores[sim_best - T_min], "*", ms=12, color="#b71c1c",
          label=f"cheapest simulated: {sim_best} min")
ax_a.set_ylim(0, 62_000)
ax_a.yaxis.set_major_formatter(thousands)
ax_a.set_xlabel(r"sale duration $T$ (minutes)")
ax_a.set_ylabel("score (dollars)")
ax_a.set_title("(a) Step-by-step sale matches $J(T)$")
ax_a.legend(frameon=False, fontsize=8)
ax_a.grid(alpha=0.25)

bins = np.linspace(-110, 120, 70)
for (T_sim, sf), colour, ls in zip(shortfalls.items(), ["#3b75af", "black", "#d08c3c"], ["-", "-", "-"]):
    ax_b.hist(sf / 1000, bins=bins, histtype="step", lw=1.5, color=colour, ls=ls, label=f"$T$ = {T_sim} min")
    ax_b.axvline(sf.mean() / 1000, ls="--", lw=0.9, color=colour)
ax_b.set_xlabel("shortfall (thousands of dollars)")
ax_b.set_ylabel(f"sales (out of {n_sales:,})")
ax_b.set_title("(b) Random prices: longer sales spread wider")
ax_b.legend(frameon=False, fontsize=8)
ax_b.grid(alpha=0.25)
fig.tight_layout(w_pad=2.5)
fig.savefig(OUT / "fig-simulation.svg", bbox_inches="tight", pad_inches=0.03)
plt.close(fig)
print("Saved fig-tradeoff.svg, fig-limits.svg and fig-simulation.svg to", OUT)
