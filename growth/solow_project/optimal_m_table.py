#%%
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import scienceplots

plt.style.use(['science','no-latex'])
#%%
# Parameters
alpha = beta = 1 / 3     # output elasticities of physical and human capital
A = 0.05                 # ordinary depreciation (n + delta)
sigma = 10               # effectiveness of military spending
tau = 0.139              # total tax share of GDP (military + education)

Z0_VALUES = [0.0, 0.05, 0.10, 0.20]
#%%
def income(m, z0):
    """Steady-state income"""
    D = A + z0 * np.exp(-sigma * m) # total depreciation
    return ((tau - m)**beta*D**(-(alpha+beta)))**(1 / (1-alpha-beta))

m_grid = np.linspace(0, tau * 0.999, 20000)       # candidate military shares

#%%
rows = []
for z0 in Z0_VALUES:
    y = income(m_grid, z0)
    m_star = m_grid[np.argmax(y)] # share that maximizes steady-state income
    gain = income(m_star, z0) / income(0, z0) - 1 # income at m* relative
    rows.append({
        "Threat z0 (%)": 100 * z0,
        "Optimal military share m* (% GDP)": round(100 * m_star, 2),
        "Education spending (% GDP)": round(100 * (tau - m_star), 2),
        "Income gain vs m = 0 (%)": round(100 * gain, 1),
    })

#%%
# differnt formats
print(pd.DataFrame(rows).to_markdown(index=False))
print(pd.DataFrame(rows).to_latex(index=False, float_format="%.2f"))

# %%
# Plot the different curves
COLORS = ["#000000", "#8aa2e9", "#d62a2a", "#eabc7c"]

m_grid = np.linspace(0, 0.12, 481)
opt_grid = np.linspace(0, tau * 0.999, 50001)   # grid for finding m*
baseline = income(0.0, 0.0)                      # peaceful economy, m = 0

fig, ax = plt.subplots(figsize=(4, 4))

for z0, color in zip(Z0_VALUES, COLORS):
    ax.plot(m_grid * 100, income(m_grid, z0) / baseline * 100,
            color=color, lw=2.2, label=f"$z_0$ = {int(z0 * 100)}%")

    m_star = opt_grid[np.argmax(income(opt_grid, z0))]
    if m_star > 0:   # no interior optimum when z0 is below the threshold
        ax.plot(m_star * 100, income(m_star, z0) / baseline * 100, "o",
                color=color, mec="white", mew=1.5, ms=9, zorder=5)
    print(f"z0 = {z0:.2f}: m* = {m_star * 100:.2f}%, "
          f"y*(m*) = {income(m_star, z0) / baseline * 100:.1f}")

ax.set_xlabel("Military share of GDP (%)")
ax.set_ylabel("Steady-state income $y^*$ (peace, m = 0 → 100)")
ax.set_xlim(0, 0.12 * 100)
ax.set_ylim(bottom=0)
ax.grid(alpha=0.25)
ax.legend(frameon=False, loc="upper right")
fig.tight_layout()
fig.savefig("income_by_z0_levels.png", dpi=200)
plt.show()

# %%
