# 09.12.2026 Barro Gordon



Monetary Policy: Instruments:

- Commitment: 
  - credible policy pre announcements
  - e.g say they follow a taylor rule
- Discretionary Policy: 
  - each period new reaction
  - does not influence expectations $E_t \pi_{t+1}$



Barro Gordon: show that there is incentive to deviate = **inflationary bias**

- CB wants output below its "natural" level
- incentive to create surprise inflation

## Setup of the Game

- closed economy, repeated game
- agents: CB + private agents

=> non cooperative Nash

**CB**

linear

$$
\max_{\Delta m} U = \lambda (y-y_n)-\frac{1}{2}\pi^2
$$

- $\Delta m$ = insturment = money creation
- $(y-yn)$ = output above natural level
- $\pi^2$ = dislike inflation in either direction
  - Squared: larger deviation = more costly

quadratic

$$
\min V = 1/2 \lambda (y-y_n-k)^2+\frac{1}{2}\pi^2
$$

- Now: minimize loss
- output at target: $y_k+n$
- deviations are more costly (squared)
- k > 0: pressure, distortions, ...



**HH**

want to forecast inflation correctly: $L^P = E[\pi-\pi^e]^2$



**EQ**

Lucas Supply Curve:

$$
y = y_n + a(\pi-\pi^e)+ e
$$

- output is higher when surprise inflation: $a(pi-pi^e)$
- e = supply shock with mean zero

Inflation: Quantity equation

$$
\pi = \Delta m + v
$$

Game

1. private sector sets nominal wages
2. supply shock e comes
3. Policy m is set
4. velocity shock comes

CB moves:

- 1+3 = surprise inflation
- 2+3 = CB can react to supply shock (Discretionary approach)



## Policy under discretion 

Results

- higher inflation wihtout output gain (worse off)
- time inconsistency : CB cant promise a rule
- CB independence helps, but => higher output volatility 



Types of independence (a spectrum)

- goal independence (target setting)
- instrument independence 



Math

Money Supply
$$
\min_{\Delta m}\; E_\nu[V] = \tfrac{1}{2}\lambda\Big[\big(a(\Delta m - \pi^e) + e - k\big)^2 + a^2\sigma_\nu^2\Big] + \tfrac{1}{2}\Big[(\Delta m)^2 + \sigma_\nu^2\Big]
$$

$$
\frac{\partial E_\nu[V]}{\partial \Delta m} = \lambda a\big(a(\Delta m - \pi^e) + e - k\big) + \Delta m = 0
$$

$$
\Delta m = \frac{a^2\lambda\,\pi^e + a\lambda k - a\lambda e}{1 + a^2\lambda}
$$

Actual Inflation

$$
\pi^e = a\lambda k
$$

$$
\Delta m^d = \frac{a^2\lambda\,(a\lambda k) + a\lambda k - a\lambda e}{1 + a^2\lambda} = a\lambda k - \frac{a\lambda}{1 + a^2\lambda}\,e
$$

$$
\pi^d = \Delta m^d + \nu = a\lambda k - \frac{a\lambda}{1 + a^2\lambda}\,e + \nu
$$

- $a \lambda k$ = inflation bias
- After: stabilisation response
- v = velocity shock

on average: $a \lambda k$ = **BIAS**

persistent bc as soon as expectation are back to normal => lets goooo



## Policy under Commitment

Commitment: $\Delta m^c = b_0 + b_1 e$

- target inflation $b_0$
- b1 supply shock response

Problem:
$$
\min_{\Delta m}\; V = \tfrac{1}{2}\lambda\,(y - y_n - k)^2 + \tfrac{1}{2}\pi^2 \\
\text{s.t.}\quad \pi = \Delta m + \nu, \qquad y = y_n + a(\pi - \pi^e) + e
$$
Substituting

- $\pi = \Delta m+v$
- $y-y_n$ = Lucas Curve minus y_n $\to a(\pi - \pi^e)+e$

$$
\min_{\Delta m}\; V = \tfrac{1}{2}\lambda\big(a(\Delta m + \nu - \pi^e) + e - k\big)^2 + \tfrac{1}{2}(\Delta m + \nu)^2
$$

Commitment: replace

- $\pi^e = b_0$ (expectations)
- $\Delta m = \beta_0+\beta_1 e$

$$
\min_{b_0,\,b_1}\; V = \tfrac{1}{2}\lambda\big(a(b_1 e + \nu) + e - k\big)^2 + \tfrac{1}{2}(b_0 + b_1 e + \nu)^2
$$

Solving blabla 
$$
\Delta m^c = -\frac{\lambda a}{\lambda a^2 + 1}e
$$

- just the supply shock reaction from before
- no more infation bias



## Model

Commitment

- less sharp adjustment than discretionary
- can spread out losses over the time
- but removes flexibility



Solutions to Inflation Bias

- **Conservative Central Banker**: 
  - puts more weight on inflation
  - but becomes less responsive to supply shock
- **Reputation**
  - repeated games = CB loses trust
  - many periods afterwards
  - future cost > todays gain from surprise
  - demands *patience*
- **Commitment**



