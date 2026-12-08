# 01.12.2026 Discrete Choice Models



new variables: **limited dependent variables**

- qualitative factors
- example : employment
  - distribution over hours worked (1-60)
  - pileup at 0 (= unemplyoed)
- outcome Y = finite number of outcomes (often binary)



continous transformed to discrete:

- i like politicion by X%
- but I decide in the end on VOTE / NO (Variable Y)
- unobserved likedness X





## Linear Probability Model

Example:

- labor market participation of women
- based on other factors 



Bernoulli reminder

$$
G = 	 
\begin{cases}
1 & \text{with prob }  p \\
x - 1   & \text{with prob } 1-p
\end{cases}
$$

then: *EV(G) = p*

> **Linear Probability Model**: 
>
> - regression with binary dependent variable
> - linear in parameters $\beta_j$

Interpretation of $\beta_1$ = change in prob. of success given a one unit increase in X

$$
P(Y=1 | X) = \beta_0 + \beta_1 X_1+...
$$
Note: some values of X may be outside range (e.g negative) = bad

![](../_images/2026-12-01_11-18-36.png)

## Probit - Logit Models

requires that $0 \le Pr(Y) \le 1$ for all X

How? helper vraible of $Y^* = X\beta + \epsilon$
$$
P(Y=1 | X) = P(Y^* > 0) = P(X \beta + e > 0) = P(-e < X \beta | X) \\
\to G_{-\epsilon}{X \beta}
$$
G = cumulative distributive function of error term (integral of density)

Two Models

- Probit (S curve) 
- Logit (Logistic Curve)

![](../_images/2026-12-01_11-35-58.png)

requires Y to be Normal distribution: $\mathcal{N} (0,1)$

- subtracting its mean
- dividing by SD
- then use $Pr(Z < x) = \Phi(x)$ to 

 

## Log-Likelihood

Maximum Likelihood Estimator: value that maximizes the likelihood function

- observer random sample from true sample
- density is known up to some parameter b
- MLE : estimate that 
- smaller the sample => worse the estimation





- most efficient estimator
- natural estimation for probabilities





Measures of Fit

1. Fraction correctly predicted 
2. Pseudo R2: improvment in the model compared to having no X
   - $1-L_{ur}/L_{cst}$
   - UR = unrestrided, CST = constant
   - added vaue=
