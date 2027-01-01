# A Point of No Probability

Reproducible R code for Figure 1 and Table 1 of *A Point of No Probability: The Savage–Dickey Paradox*, by Samyabrata Roy, Tamaghno Saha and Priyam Ghose.

How can two ways of expressing equal purchase rates give Bayes factors of 2.7 and 185? Both identify the same diagonal. Conditioning on the difference or the ratio assigns different prior weights along it. The Box–Cox family lets us trace that change continuously.

## Run locally

Download and extract this repository, open a terminal in its root directory and run

```sh
Rscript --vanilla main_script.R
```

In RStudio, open the repository directory as your working directory and run `source("main_script.R")`. The script uses only packages bundled with R. It works offline, reads the two rows in [data/counts.csv](data/counts.csv) and writes four files to `output/`. Rerunning it replaces those outputs. It prints the Bayes factors and checks all ten rounded values against Table 1. Tested with R 4.5.0 on Linux.

## Figure 1 · One diagonal, two neighbourhoods

![Difference conditioning gives a constant-width band, while ratio conditioning gives a band that widens with the control rate. Both contain the same diagonal.](output/Figure_1.png)

[600 dpi PNG](output/Figure_1.png) · [Vector PDF](output/Figure_1.pdf) · [Boundary coordinates](output/figure1_bounds.csv)

The horizontal axis is the control rate $p_2$ and the vertical axis is the e-mail group rate $p_1$. The solid line marks equality. The dashed lines enclose the hatched regions for an illustrative tolerance of $\varepsilon = 0.14$.

- **Difference** — $|p_1-p_2| < \varepsilon$. At each $p_2$, the vertical half-width is $\varepsilon$ before clipping to the unit square.
- **Ratio** — $|p_1/p_2-1| < \varepsilon$. The half-width is $\varepsilon p_2$. The ratio requires $p_2>0$, so the origin appears only as a limiting point.

The script calculates both bands over 1,001 equally spaced values of $p_2$. The figure is a mathematical illustration. The tolerance controls only the drawing and has no role in Table 1.

## Table 1 · Evidence for unequal purchase rates

The two-week purchase counts come from the women’s merchandise e-mail and no-e-mail groups of [Kevin Hillstrom’s 2008 MineThatData challenge](https://blog.minethatdata.com/2008/03/minethatdata-e-mail-analytics-and-data.html), as reported in the article. The aggregate counts suffice for the two-binomial analysis.

| Group | Customers | Purchasers | Purchase rate |
|---|---:|---:|---:|
| Women’s e-mail | 21,387 | 189 | 0.884% |
| No e-mail | 21,306 | 122 | 0.573% |

The unrestricted model assigns independent $\mathrm{Beta}(a,b)$ priors to the two purchase probabilities. Under equality, the Box–Cox construction induces a $\mathrm{Beta}(2a-\lambda,2b-1)$ prior on the common rate. At $\lambda=1$ we obtain the difference. At $\lambda=0$ we obtain the log ratio, which induces the same null prior as the ratio at one.

For each column, the script computes $BF_{10}=m_1(x)/m_0(x)$ using log beta functions. The binomial coefficients cancel. Values above one favour unequal purchase rates. The table below uses the manuscript’s rounding. [Download the numerical results](output/table1.csv) for more digits.

| Prior on each rate | λ = 1 | 0.75 | 0.50 | 0.25 | λ = 0 |
|---|---:|---:|---:|---:|---:|
| Beta(1, 1) | 2.7 | 7.4 | 21 | 62 | 185 |
| Beta(1, 199) | 267 | 186 | 139 | 111 | 93 |

The second row is a sensitivity check with a prior mean of 0.5%. The endpoint ordering reverses, while all ten comparisons favour a campaign effect.

## Section 6 · Sensitivity bounds under uniform priors

The same run prints the pooled rate and checks the upper bound against 359.03. Section 6 uses $BF_{01}=m_0(x)/m_1(x)$, the reciprocal of the quantity in Table 1. The bounds allow all smooth positive weights with integrable reciprocals, beyond the five Box–Cox examples.

Under independent uniform priors, conditioning on $h=(p_1-p_2)g(p_2)=0$ gives the common rate a density proportional to $1/g(p)$. Taking $g(p)=(p-t)^2+\varepsilon^2$ concentrates this density at any $t\in[0,1]$ as $\varepsilon$ decreases to zero. The null marginal likelihood averages the continuous diagonal likelihood, so it can approach either extreme.

With 311 purchases among 42,693 customers, the likelihood vanishes at both endpoints and peaks at $\hat p=311/42693$. Cancelling the common binomial coefficients gives

$$
\inf_g BF_{01}(g)=0,\qquad
\sup_g BF_{01}(g)=\frac{\hat p^{311}(1-\hat p)^{42382}}{B(190,21199)B(123,21185)}\approx359.03.
$$

Both limits can be approached arbitrarily closely. Neither is attained by a smooth, strictly positive induced density. The script evaluates the ratio on the log scale to avoid underflow.
