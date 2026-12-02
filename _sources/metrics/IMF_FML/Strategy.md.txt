# Empirical Strategy

Problem: 

- non-random assignment into treatment
  - depends on economic growth
  - as well as political factors of major shareholder (US)
- controlling for covariates = some extent possible to mitigate endogeneity
- omitted variable bias persists = some unobservables are hard to correct for
  - => literature how?



## Instrument

from recent Literature

First Stage
$$
IMFprogram_{it} = \alpha_1[IMFPprob_{it} \times log(IMFLiquidity)] + IMFprob_{it} \\+ X' \alpha_3 + \delta_i + \tau_t + u_{it}
$$

- Probability = number of years in the program (history of IMF)
- IMF Liquidty = resources available in lending facility 

second stage
$$
Ineq_{it} = \beta \widehat{IMFprogram_{it}} + \gamma IMFprob_{it} + \\ X' \alpha_3 + \delta_i + \tau_t + u_{it}
$$


kind of shift-share instrumnet, inspired by Bartik, Nunn, Lang



Explanation

- variation can be explained by variation in liquidty available to the IMF
- countrys own probabilities stay
  - conssitent stayers in IMF = past explains future





Standard Covariates (from Forster et al (2019))

- GDP per cap (log) 
- education measure (Avg years of schooling)
- life expectancy 
- trade (M+X as % of GDP)
- potentially: regime type (democracy / non democracy) 





Data

- Liquidty: Data from Lang, for 1972-2024 from IMF Monitor

- IMF Monitor Programs Panel Dataset [here](https://imfmonitor.org/programs/)
  - variable nonIMFnn = 1 if any month in the year with program
  - non-concessional programs only (e.g SBA and EFF)
    - as they have shorter repayment time frames, longer history dating back (1960-2025 instead of 1980)
- Penn World Table for other
  - gdp per cap: 
  - 



Outcome Variable:

- labor share? 
- public sector wage bill?









Output:

- 1 stage results Table
- 2 stage results Table
- Figure: average number of countries in program over time
- Figure: liquidty measurement of IMF over time
- Summary Statistics
  - average length in program
  - start year end year
  - description of variable
  - X variables
- potential: Lags figure



