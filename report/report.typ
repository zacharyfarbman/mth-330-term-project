#set document(title: "Balancing Market Impact and Price Risk: Choosing a Trade Execution Horizon", author: ("Zachary Farbman", "Leineel Kristian Siquioco"))
#set page(paper: "us-letter", margin: 0.9in, numbering: "1")
#set text(font: "Libertinus Serif", size: 11.5pt)
#set par(justify: true, leading: 0.9em, spacing: 0.95em, first-line-indent: (amount: 1.25em, all: true))
#set heading(numbering: none)
#set list(indent: 0pt, body-indent: 1.15em, spacing: 0.75em)
#set enum(indent: 0pt, body-indent: 0.8em, spacing: 0.6em)
#show list: set par(first-line-indent: 0pt)
#show enum: set par(first-line-indent: 0pt)
#show heading: set text(size: 12.5pt)
#show heading: set par(first-line-indent: 0pt)
#show heading: set block(above: 1.3em, below: 0.75em)
#show figure: set block(above: 1.1em, below: 1.1em)
#set place(clearance: 1em)
#show figure.caption: set text(size: 10.5pt)
#show figure.caption: set par(justify: true, first-line-indent: 0pt)
#show table: set par(first-line-indent: 0pt, justify: false)
#show table: set text(size: 10.5pt)
#show raw.where(block: true): set text(size: 8.3pt)
#show raw.where(block: true): set par(justify: false, leading: 0.55em)
#show raw.where(block: true): block.with(fill: luma(246), inset: (x: 8pt, y: 7pt), radius: 2pt, width: 100%, breakable: false)
#let entry(body) = block(breakable: false, above: 0.85em, below: 0.85em)[
  #set par(first-line-indent: 0pt)
  #body
  #parbreak()
]

#entry[
#set par(justify: false)
#text(size: 12.5pt, weight: "bold", hyphenate: false)[Balancing Market Impact and Price Risk: Choosing a Trade Execution Horizon] \
Zachary Farbman and Leineel Kristian Siquioco #h(0.4em)·#h(0.4em) MTH 330 Term Project Report]

== 1. Problem Definition

*Scenario.* A trading program has to sell $Q$ shares. Selling fast pushes the price down while we sell (_market impact_), so each share fetches less. Selling slowly leaves the unsold shares exposed to unpredictable price swings for longer (_timing risk_). Neither extreme is sensible.

*Computing context.* Large orders are usually split into smaller trades and sent by software. A standard rule, the _time-weighted average price_ (TWAP) schedule, sells at an even pace, exactly the schedule we model, and it must be told how long to run before its first trade. That duration is a parameter the software needs as a number; choosing it is our problem.

*What we optimize.* We fix the selling rate as constant, let only the duration $T$ (minutes) vary, and score each choice with a combined cost-and-risk score $J(T)$ in dollars. Five questions guide the work; Questions 4 and 5 come from the feedback on our two versions of Checkpoint 1.

+ Is there a best allowed duration $T in [T_("min"), T_("max")]$, and where is it?
+ How does it respond to volatility $sigma$?
+ How does it respond to risk aversion $lambda$?
+ For equal percentage increases in $sigma$ and $lambda$, which moves the preferred duration more?
+ As $sigma$ or $lambda$ changes, where does the preferred duration reach $T_("min")$ or $T_("max")$?

*Scope.* Letting speed change from moment to moment is the problem Almgren and Chriss (2000) solve, which needs tools beyond single-variable calculus; we use their cost-and-variance framework only to guide our assumptions.

== 2. Mathematical Formulation

*Schedule and units.* Let $t$ be the time elapsed. Selling the same number of shares each minute gives the selling rate $v = Q slash T$ and the shares still unsold $x(t) = Q(1 - t slash T)$ for $0 <= t <= T$, with $x'(t) = -v$. As in New York University (2013), time is continuous, but our holdings are in shares rather than dollars. The impact coefficient $eta$ is in dollars·minute/share², the arithmetic volatility $sigma$ in dollars/(share·$sqrt("minute")$), and the risk-aversion weight $lambda$ in 1/dollar.

*Two costs as integrals.* We assume the price disadvantage per share is proportional to selling speed, $eta v$, so selling costs $eta v^2$ dollars per minute. Holding $x(t)$ shares adds variance at the rate $sigma^2 x(t)^2$; weighting it by $lambda$ gives a penalty on variance, not an expected loss. Accumulating both rates gives the score

$ J(T) = integral_0^T eta v^2 dif t + lambda sigma^2 integral_0^T x(t)^2 dif t = (eta Q^2) / T + (lambda sigma^2 Q^2 T) / 3. $

The impact integrand is constant, so its integral is a rectangle, $eta v^2 dot T$. The exposure integral is the area under $x(t)^2$, which is $Q^2 T slash 3$: one third of the rectangle $Q^2 T$ that would accumulate if every share stayed unsold. Risk depends on inventory _squared_, so most of the exposure sits early in the sale. We assume unchanged trading conditions and volatility, no price trend, no lasting price effect, and no buying back.

*Limits and existence.* As $T -> 0^+$ the impact term grows without bound while the risk term vanishes; as $T -> infinity$ the reverse happens. $J$ is continuous for $T > 0$, so on a closed window with $T_("min") > 0$ the Extreme Value Theorem guarantees a minimum. We never evaluate $T = 0$.

*Derivatives and the optimum.* Differentiating,

$ J'(T) = (Q^2 (lambda sigma^2 T^2 - 3 eta)) / (3 T^2), quad quad J''(T) = (2 eta Q^2) / T^3 > 0 " for " T > 0. $

The only positive critical number is $T^* = sqrt(3 eta slash (lambda sigma^2))$, and since $J$ is concave up it is the unique minimum. If $T^* < T_("min")$, $J' > 0$ across the window and the best choice is $T_("min")$; if $T^* > T_("max")$, it is $T_("max")$. So the best allowed duration is $T_("pref") = min{max{T^*, T_("min")}, T_("max")}$.

*Two general results.* Both terms scale with $Q^2$, so $partial T^* slash partial Q = 0$, a property of the model's scaling rather than of real markets. Also, $J'(T^*) = 0$ gives $eta Q^2 slash T^(*2) = lambda sigma^2 Q^2 slash 3$, and multiplying by $T^*$ shows the impact cost and risk penalty are *exactly equal* at $T^*$ for any positive inputs, each half of $J(T^*) = 2 Q^2 sqrt(eta lambda sigma^2 slash 3)$.

*Sensitivity.* Raising $sigma$ by a fraction $p$ multiplies $T^*$ by $1 slash (1+p)$; raising $lambda$ by $p$ multiplies it by $1 slash sqrt(1+p)$. Since $1 + p > sqrt(1+p)$, volatility always moves $T^*$ more. The elasticities, $(sigma slash T^*) thin partial T^* slash partial sigma = -1$ and $(lambda slash T^*) thin partial T^* slash partial lambda = -1 slash 2$, say that for small changes $sigma$ has twice the effect, at any baseline. Because the inputs appear only as $lambda sigma^2$, a rise of $p$ in $sigma$ matches a rise of $p(p+2)$ in $lambda$. Solving $T^* = T_("end")$ gives the thresholds $sigma = sqrt(3 eta slash lambda) slash T_("end")$ and $lambda = 3 eta slash (sigma^2 T_("end")^2)$. At each, the one-sided limits of $T_("pref")$ agree, so it is continuous, but its one-sided slopes differ ($T^*$'s slope on one side, $0$ on the pinned side): a corner.

== 3. Python Implementation

*Inputs.* One notebook cell holds the illustrative inputs from Checkpoint 2: $Q =$ 100,000, $eta = 3 times 10^(-5)$, $sigma = 0.05$, $lambda = 10^(-5)$, and a window from $T_("min") = 5$ to $T_("max") = 240$ minutes. They give $T^* = 60$ minutes and are not fitted to market data.

*Symbolic work with SymPy.* Declaring every variable positive lets SymPy discard negative durations. SymPy computes the integrals, limits, $J'$, $J''$, $T^*$, elasticities and thresholds exactly. The core, condensed from the notebook:

```python
t, T, Q, eta, sigma, lam = sp.symbols('t T Q eta sigma lambda', positive=True)
v, x = Q/T, Q*(1 - t/T)                              # even pace and inventory
impact = sp.integrate(eta*v**2, (t, 0, T))           # expected impact cost
risk = lam*sigma**2*sp.integrate(x**2, (t, 0, T))    # variance penalty
J = sp.simplify(impact + risk)
T_star = sp.solve(sp.diff(J, T), T)[0]               # the only positive critical number
print(sp.simplify(sp.diff(J, T, 2)).is_positive)     # True: J'' > 0
```

*Numerical checks.* The candidates on the window score $J(5) =$ \$60,416.67, $J(60) =$ \$10,000 and $J(240) =$ \$21,250, so the best allowed duration is $60$ minutes. NumPy and SciPy check each symbolic result independently (Table 1). The notebook runs top to bottom without errors, every number here matches that run, and `report/report-figures.py` redraws the figures with the same inputs and seed.

*Simulation.* The outline asks us to simulate; our checkpoints did not plan one, so we kept it simple. _Simulation 1_ runs the sale in $0.1$-minute steps, paying $eta v^2 Delta t$ in impact and $lambda sigma^2 x^2 Delta t$ in risk each step, for every whole-minute duration from $5$ to $240$, and finds the cheapest without calculus. _Simulation 2_ starts the price at an illustrative \$50, moves it by a random step of size $sigma sqrt(Delta t)$ each step, and sells $v Delta t$ shares at that price minus $eta v$. With seed $330$, it runs 4,000 sales at each of $T = 30$, $60$ and $120$ minutes and records each sale's _shortfall_ below $Q$ times the starting price. The model predicts a mean shortfall equal to the impact cost and $lambda$ times its variance equal to the risk penalty.

#figure(
  placement: auto,
  table(
    columns: (1.15fr, 1fr, 1.25fr),
    align: left,
    stroke: none,
    inset: (x: 5pt, y: 2.6pt),
    table.hline(stroke: 0.8pt),
    table.header([*Exact result*], [*Numerical check*], [*Outcome*]),
    table.hline(stroke: 0.5pt),
    [Exposure $2 times 10^11$ shares²·min], [Midpoint sums, $n <= "1,000"$], [Error $= -1 slash (4 n^2)$ exactly],
    [Exposure $2 times 10^11$ shares²·min], [SciPy `quad`], [$2 times 10^11$],
    [$T^* = 60$ min], [Grid of $"100,001"$ durations], [$59.9994$, within one grid step],
    [$T^* = 60$ min], [SciPy `minimize_scalar`], [$60.0000$],
    [$J(T)$ for $T = 5, dots, 240$], [Simulation 1], [Gap $<= 6.9 times 10^(-7)$; cheapest at $60$],
    [Impact cost $eta Q^2 slash T$], [Mean shortfall (Sim. 2)], [Within $1.8$ standard errors],
    [Risk penalty $lambda sigma^2 Q^2 T slash 3$], [$lambda times$ variance (Sim. 2)], [Gaps $-0.3$, $+3.2$, $-1.8%$ (s.e. $2.2%$)],
    table.hline(stroke: 0.8pt),
  ),
  caption: [Symbolic results and their independent numerical checks at the baseline inputs ($T = 60$ for the exposure; $T = 30$, $60$, $120$ for Simulation 2).],
)

== 4. Visualization

#figure(
  placement: auto,
  image("fig-tradeoff.svg", width: 92%),
  caption: [(a) Impact cost, risk penalty and their sum; dotted lines mark $T_("min")$ and $T_("max")$. (b) Preferred duration after equal percentage increases in $sigma$ or $lambda$.],
)

*The trade-off.* In Figure 1(a) the impact cost falls like $1 slash T$ and the risk penalty rises in a straight line; their sum bottoms out where they cross, at $T^* = 60$ minutes, each \$5,000. The curve is lopsided: selling twelve times faster than optimal makes the score six times worse, while selling four times slower only roughly doubles it. Near $T^*$ it is flat: $J(55)$ and $J(65)$ are within $0.4%$ of the minimum.

*Equal percentage increases.* Figure 1(b) and Table 2 answer Question 4: at every size, raising $sigma$ shortens the sale more than raising $lambda$. The ratio of the two changes is $1.95$ at $+10%$, near the elasticity ratio, and $1.71$ at $+100%$.

#figure(
  placement: auto,
  table(
    columns: (auto, auto, auto, auto, auto, auto),
    align: (center, right, right, right, right, right),
    stroke: none,
    inset: (x: 7pt, y: 2.6pt),
    table.hline(stroke: 0.8pt),
    table.header(
      [*Increase*], [*$T^*$, $sigma$ raised*], [*Change*], [*$T^*$, $lambda$ raised*], [*Change*], [*Matching $lambda$ rise*],
    ),
    table.hline(stroke: 0.5pt),
    [10%], [54.55 min], [−9.09%], [57.21 min], [−4.65%], [21%],
    [25%], [48.00 min], [−20.00%], [53.67 min], [−10.56%], [56.25%],
    [50%], [40.00 min], [−33.33%], [48.99 min], [−18.35%], [125%],
    [100%], [30.00 min], [−50.00%], [42.43 min], [−29.29%], [300%],
    table.hline(stroke: 0.8pt),
  ),
  caption: [Preferred duration after raising one input (baseline $T^* = 60$ min). The last column, $p(p+2)$, is the rise in $lambda$ with the same effect as the rise in $sigma$.],
)

#figure(
  placement: auto,
  image("fig-limits.svg", width: 92%),
  caption: [Best allowed duration as $sigma$ (a) or $lambda$ (b) varies, other inputs at baseline, on log scales. Shading marks where a time limit sets the answer; dots mark the thresholds.],
)

*Reaching a time limit.* Figure 2 answers Question 5. The best duration reaches $T_("min") = 5$ minutes when $sigma >= 0.6$ ($12 times$ baseline) or $lambda >= 1.44 times 10^(-3)$ ($144 times$), and $T_("max") = 240$ minutes when $sigma <= 0.0125$ ($0.25 times$) or $lambda <= 6.25 times 10^(-7)$ ($0.0625 times$). The $lambda$ multipliers are the squares of the $sigma$ multipliers, and the sloped parts have log–log slopes $-1$ and $-1/2$, the elasticities. The dots are the corners from Section 2.

*Near a limit.* As Checkpoint 2 anticipated, clipping can hide the ranking. At $sigma = 0.55$, $T^* = 5.45$ minutes; a $10%$ rise in $sigma$ gives $4.96$ (clipped to $5$) and in $lambda$ gives $5.20$, but from $25%$ both are pinned at $T_("min")$. The limit's cost still differs: at $+100%$, $J(T_("min"))$ exceeds the unrestricted minimum by \$41,666.67 when $sigma$ rises but \$5,269.84 when $lambda$ rises.

#figure(
  placement: auto,
  image("fig-simulation.svg", width: 92%),
  caption: [(a) Simulation 1: simulated scores (every fifth duration) on the formula $J(T)$. (b) Simulation 2: shortfalls of $"4,000"$ random-price sales per duration; dashed lines mark the means.],
)

*Simulation.* In Figure 3(a) the simulated scores sit on $J(T)$, and the cheapest of the $236$ durations is $60$ minutes; adding costs in short steps is a Riemann sum. In Figure 3(b), as the sale lengthens the mean shortfall falls from \$9,557 to \$5,317 to \$2,881, close to the impact costs of \$10,000, \$5,000 and \$2,500, while the standard deviation roughly doubles, from \$15,785 to \$31,338, as $T$ quadruples, just as a variance proportional to $T$ predicts. Price moves average out but spread the outcomes, and that spread is what the risk penalty charges for. The simulated scores (\$12,049, \$10,478, \$12,701) are lowest at $60$ minutes.

== 5. Conclusion

*Results in context.* A best allowed duration exists and is unique: $T^* = 60$ minutes with our inputs, scoring \$10,000 split equally between impact and risk (Question 1). Since $T^* prop 1 slash sigma$ and $T^* prop 1 slash sqrt(lambda)$, both inputs shorten the sale (Questions 2–3), and volatility does so about twice as much for an equal percentage change, confirming our Checkpoint 2 answer to the feedback on Zachary's version of Checkpoint 1 (Question 4). The thresholds in Figure 2 answer the feedback on Leineel's version (Question 5). SymPy, a grid search, SciPy and both simulations agree.

*Real-world impact.* A TWAP program could compute $T^*$ before each order from current estimates of $sigma$ and $eta$ and the trader's chosen $lambda$, then clip it to the window; the flat bottom of $J$ forgives small errors. A $10%$ error in $sigma$ moves the recommendation by about $9%$, a $10%$ change in $lambda$ by under $5%$; since $lambda$ is chosen and $sigma$ must be estimated, a good volatility estimate matters most. A program sitting at $T_("min")$ or $T_("max")$ shows that the time limit, not the model, sets the duration.

*Limitations.* $T^*$ is the best duration among even-pace schedules only; a risk-averse seller would likely sell more heavily at the start, as Almgren and Chriss (2000) find. Nonlinear impact would keep order size in $T^*$ and could change the two-to-one comparison. We also assume constant volatility and no trend, and omit lasting impact and volume limits. Since $eta$ and $lambda$ cannot be estimated from closing prices alone, we rely on the results that hold for any positive inputs (the elasticities, the equal split and the thresholds) rather than on the $60$-minute figure.

*Next steps.* Leineel's version of Checkpoint 1 named a two-stage selling pattern as a later extension outside this model, so we leave it uncomputed. Since most exposure sits early, selling more early could lower the risk penalty at the cost of more impact.

== References

#entry[Almgren, R., & Chriss, N. (2000, December). _Optimal execution of portfolio transactions_ [Manuscript], §§1.4–1.5, 2.2. #link("https://www.smallake.kr/wp-content/uploads/2016/03/optliq.pdf"). Source of the cost-and-variance framework, not of our constant-rate reduction.]

#entry[New York University. (2013). _Risk and portfolio management_, Assignment 2, Problems 1–2. #link("https://math.nyu.edu/inmemoriam/avellaneda/Project2.2013.pdf"). Continuous-time model with holdings in dollars; we do not mix its coefficients with ours.]
