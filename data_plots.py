import csv
import numpy as np
import pandas as pd 
import matplotlib as mpl
from matplotlib import pyplot as plt
from pandas.plotting import parallel_coordinates
from matplotlib.lines import Line2D
import seaborn as sns
from scipy.stats import truncnorm

##simulation experiments data
df = pd.read_csv ("intervention.csv")  ##plots for the five indicators
# df = pd.read_csv("equality.csv", skipinitialspace=True) ##plots for satifaction individually


# # ============================================================
# KDEs, figure 1- figure 7, six lines in one plot 
# seperately for each timings, both target = 0 and 1 in one plot
# # ============================================================
base_df = df.loc[
    (df.ThreAss == 0.5) &
    (df.ThreCon == 0.5) &
    (df.timing == 15) &
    (df.step == 40)
].copy()

# --- Strategy setup ---
strategies = [
    "S1-Cognition improvement strategy",
    "S2-Social identity strategy",
    "S3-Resistance mitigation strategy",
    "S4-Support strengthening strategy",
    "S5-Network reconstruction strategy",
    "None"
]
strategy_labels = ["$S1$", "$S2$", "$S3$", "$S4$", "$S5$", "None"]

# --- Brighter colors for better contrast ---
strategy_colors = {
    "S1-Cognition improvement strategy": "#FF595E",  # bright coral red
    "S2-Social identity strategy": "#8BE000",        # vivid lime
    "S3-Resistance mitigation strategy": "#0ACDE3",  # bright teal
    "S4-Support strengthening strategy": "#8C1CE1",  # purple
    "S5-Network reconstruction strategy": "#E39637",  # golden yellow
    "None": "#0D23CFEE",                               # vivid blue
}

# --- Create figure with two subplots (Target 0 and 1) ---
fig, axes = plt.subplots(1, 2, figsize=(14, 4), sharey=True)
targets = [0, 1]

for ax, target in zip(axes, targets):
    filtered_df = base_df[base_df["target"] == target]

    # Plot each strategy
    for strategy, label in zip(strategies, strategy_labels):
        color = strategy_colors[strategy]  # ✅ safe lookup by name

        if strategy == "None":
            strategy_data = filtered_df.loc[
                (filtered_df["intervention"] == 0),
                'cons'     ####'Bsupp', 'PI', 'satisfaction', 'cons','DG'
            ]
        else:
            strategy_data = filtered_df.loc[
                (filtered_df["intervention"] == 1) &
                (filtered_df["strategy"] == strategy),
                'cons'
            ]

        if strategy_data.empty:
            continue  # skip missing data

        mean_val = strategy_data.mean()

        # KDE with shaded fill
        sns.kdeplot(
            strategy_data,
            bw_method=0.5,
            color=color,
            label=label,
            linewidth=2,
            fill=True,
            ax=ax
        )

        # Mean line
        ax.axvline(mean_val, color=color, linestyle='--', linewidth=1.5)
    # --- Axis styling ---   
    ax.set_xlim(0.5, 0.67)  
    ax.set_ylim(0, 17)     
    ax.grid(alpha=0.3)
    ax.tick_params(axis='x', labelsize=11)
    ax.tick_params(axis='y', labelsize=11)
    ax.set_xlabel('$CI$', fontsize=12) ####'SR', 'PI', 'OS', 'CI','DG'

    # Add titles for each subplot, Early , Mid-term, Late
    if target == 0:
        ax.set_title("Early + Blanket", fontsize=13, pad=10)
    else:
        ax.set_title("Early + Targeted", fontsize=13, pad=10)

# --- Shared legend and y-label ---
axes[0].set_ylabel('Density', fontsize=12)
# Shared legend on the right side of the figure
handles, labels = axes[1].get_legend_handles_labels()
fig.legend(
    handles, labels,
    title="Strategy",
    loc="center left",
    bbox_to_anchor=(0.9, 0.5),  # right side, vertically centered
    fontsize=10,
    title_fontsize=11,
    frameon=False
)
plt.tight_layout(rect=[0, 0, 0.9, 1])  # leave space on the right for the legend
plt.show()



# ============================================================
# Figure 8, Lorenz-gap curves + Gini for INDIVIDUAL SATISFACTION (ind_satis)
# using the data "equality.csv"
# # ============================================================
if "humat-id" in df.columns:
    df = df.rename(columns={"humat-id": "humat_id"})

# Robust numeric conversion
numeric_cols = ["ThreAss", "ThreCon", "timing", "intervention", "target", "ind_satis"]
for c in numeric_cols:
    if c in df.columns:
        df[c] = pd.to_numeric(df[c], errors="coerce")

base_df = df.loc[
    (df["ThreAss"] == 0.5) &
    (df["ThreCon"] == 0.5) &
    (df["timing"] == 15)
].copy()

base_df["strategy_clean"] = base_df["strategy"]
base_df.loc[base_df["intervention"] == 0, "strategy_clean"] = "None"

avg_df = (
    base_df
    .groupby(["target", "intervention", "strategy_clean", "humat_id"], as_index=False)["ind_satis"]
    .mean()
    .rename(columns={"ind_satis": "ind_satis_mean"})
)

strategies = [
    "S1-Cognition improvement strategy",
    "S2-Social identity strategy",
    "S3-Resistance mitigation strategy",
    "S4-Support strengthening strategy",
    "S5-Network reconstruction strategy",
    "None"
]
strategy_labels = ["$S1$", "$S2$", "$S3$", "$S4$", "$S5$", "None"]

strategy_colors = {
    "S1-Cognition improvement strategy": "#FF595E",
    "S2-Social identity strategy": "#8BE000",
    "S3-Resistance mitigation strategy": "#0ACDE3",
    "S4-Support strengthening strategy": "#8C1CE1",
    "S5-Network reconstruction strategy": "#E39637",
    "None": "#0D23CFEE",
}

def gini_coefficient(x):
    x = np.asarray(x, dtype=float)
    x = x[~np.isnan(x)]
    if x.size == 0:
        return np.nan

    min_x = np.min(x)
    if min_x < 0:
        x = x - min_x

    if np.all(x == 0):
        return 0.0

    x = np.sort(x)
    n = x.size
    cumx = np.cumsum(x)
    return float((n + 1 - 2 * np.sum(cumx) / cumx[-1]) / n)


def lorenz_curve(x):
    x = np.asarray(x, dtype=float)
    x = x[~np.isnan(x)]
    if x.size == 0:
        return np.array([0.0, 1.0]), np.array([0.0, 1.0])

    min_x = np.min(x)
    if min_x < 0:
        x = x - min_x

    x = np.sort(x)
    total = x.sum()
    if total == 0:
        return np.array([0.0, 1.0]), np.array([0.0, 1.0])

    cumx = np.cumsum(x)
    pop_share = np.arange(1, x.size + 1) / x.size
    val_share = cumx / cumx[-1]

    pop_share = np.insert(pop_share, 0, 0.0)
    val_share = np.insert(val_share, 0, 0.0)
    return pop_share, val_share


def get_vals_for_condition(df_t, strategy):
    if strategy == "None":
        return df_t.loc[
            (df_t["intervention"] == 0) &
            (df_t["strategy_clean"] == "None"),
            "ind_satis_mean"
        ].dropna()
    else:
        return df_t.loc[
            (df_t["intervention"] == 1) &
            (df_t["strategy_clean"] == strategy),
            "ind_satis_mean"
        ].dropna()

gini_by_target = {0: {}, 1: {}}
for target in [0, 1]:
    df_t = avg_df[avg_df["target"] == target]
    for strategy in strategies:
        vals = get_vals_for_condition(df_t, strategy)
        gini_by_target[target][strategy] = gini_coefficient(vals) if len(vals) >= 2 else np.nan

fig, axes = plt.subplots(1, 2, figsize=(10, 5), sharey=True)
targets = [0, 1]

all_gaps = []

for ax, target in zip(axes, targets):
    df_t = avg_df[avg_df["target"] == target]

    # Equality line in gap-space is y=0
    ax.axhline(0, linestyle="--", color="gray", linewidth=1)

    for strategy in strategies:
        color = strategy_colors[strategy]
        vals = get_vals_for_condition(df_t, strategy)
        if len(vals) < 2:
            continue

        pop, lor = lorenz_curve(vals)
        gap = lor - pop
        all_gaps.extend(gap.tolist())

        ax.plot(pop, gap, color=color, linewidth=2, zorder=3)
        ax.fill_between(pop, gap, 0, color=color, alpha=0.18, zorder=2)

    ax.set_title("Late + Blanket" if target == 0 else "Late + Targeted",
                 fontsize=13, pad=10)
    ax.set_xlabel("Cumulative share of individuals (s)", fontsize=12)
    ax.set_xlim(0, 1)
    ax.grid(alpha=0.3)

axes[0].set_ylabel("Lorenz gap  L(s) − s  (inequality of satisfaction)", fontsize=12)

# Auto y-limits based on observed gaps
if len(all_gaps) > 0:
    ymin = min(all_gaps)
    ymax = max(all_gaps)
    pad = 0.10 * (ymax - ymin + 1e-9)
    axes[0].set_ylim(ymin - pad, ymax + pad)
    axes[1].set_ylim(ymin - pad, ymax + pad)
else:
    axes[0].set_ylim(-0.25, 0.05)
    axes[1].set_ylim(-0.25, 0.05)

legend_handles = []
legend_labels = []

for strategy, short_label in zip(strategies, strategy_labels):
    g_b = gini_by_target[0].get(strategy, np.nan)  # Blanket (target=0)
    g_t = gini_by_target[1].get(strategy, np.nan)  # Targeted (target=1)

    gb_txt = f"{g_b:.2f}" if np.isfinite(g_b) else "NA"
    gt_txt = f"{g_t:.2f}" if np.isfinite(g_t) else "NA"

    handle = Line2D([0], [0], color=strategy_colors[strategy], lw=2)
    label = f"{short_label} (B={gb_txt}, T={gt_txt})"

    legend_handles.append(handle)
    legend_labels.append(label)

fig.legend(
    legend_handles,
    legend_labels,
    title="Strategy (Gini)",
    loc="center left",
    bbox_to_anchor=(0.77, 0.5),
    frameon=False
)

plt.tight_layout(rect=[0, 0, 0.80, 1])
plt.show()


# ============================================================
# Figure 9, parallel coordinates for support, satisfaction, PI, Cluster, and DG
# # Each plot represent one strategy
# # ============================================================
variables = {
    "satisfaction": "OS",
    "Bsupp": "SR",
    "cons": "CI",
    "PI": "PI*",
    "DG": "DG*"
}

# ---- Strategy map (None removed from plots) ----
strategy_map = {
    "S1-Cognition improvement strategy": "S1",
    "S2-Social identity strategy": "S2",
    "S3-Resistance mitigation strategy": "S3",
    "S4-Support strengthening strategy": "S4",
    "S5-Network reconstruction strategy": "S5",
}

# # Invert DG and PI before calling
df["DG"] = 1 - df["DG"]
df["PI"] = 1 - df["PI"]

# Base filter
BASE_FILTER = (
    (df["ThreAss"] == 0.5) &
    (df["ThreCon"] == 0.5) &
    (df["step"] == 40)
)

TIMING = 35    # Intervention timing

scale_min = {}
scale_max = {}
for col in variables.keys():
    q_low, q_high = df[col].quantile([0.05, 0.95])
    scale_min[col] = q_low
    scale_max[col] = q_high

def get_group_means_for_strategy(df, strategy, condition):
    """
    condition: 'Blanket', 'Targeted', or 'None'
    """
    base = BASE_FILTER & (df["timing"] == TIMING)

    if condition == "Blanket":
        mask = (
            base &
            (df["intervention"] == 1) &
            (df["target"] == 0) &
            (df["strategy"] == strategy)
        )
    elif condition == "Targeted":
        mask = (
            base &
            (df["intervention"] == 1) &
            (df["target"] == 1) &
            (df["strategy"] == strategy)
        )
    elif condition == "None":
        mask = base & (df["intervention"] == 0)
    else:
        raise ValueError("Unknown condition")

    sub = df.loc[mask, list(variables.keys())]
    if sub.empty:
        return None

    means = sub.mean()

    scaled = {}
    for col in variables.keys():
        mn = scale_min[col]
        mx = scale_max[col]
        val = (means[col] - mn) / (mx - mn) if mx != mn else 0.5
        scaled[col] = np.clip(val, 0.0, 1.0)

    return scaled

def plot_parallel_by_strategy_timing15(df):
    metric_cols = list(variables.keys())
    metric_labels = [variables[c] for c in metric_cols]
    x = np.arange(len(metric_cols))

    fig, axes = plt.subplots(2, 3, figsize=(10, 6), sharey=True)
    axes = axes.flatten()

    axis_order = {
        "S1": axes[0],
        "S2": axes[1],
        "S3": axes[2],
        "S4": axes[3],
        "S5": axes[4],
        "Legend": axes[5]
    }

    conditions = ["Blanket", "Targeted", "None"]
    colors = {"Blanket": "#F9554A", "Targeted": "#002AC4", "None": "#000000" }
    linestyles = {"Blanket": "-", "Targeted": "-", "None": "--"}

    for strategy_full, short_label in strategy_map.items():
        ax = axis_order[short_label]

        for cond in conditions:
            vals = get_group_means_for_strategy(df, strategy_full, cond)
            if vals is None:
                continue
            y = [vals[c] for c in metric_cols]
            ax.plot(
                x, y,
                label=cond,
                color=colors[cond],
                linestyle=linestyles[cond],
                marker="o",
                linewidth=2,
            )

        ax.set_title(short_label, fontsize=13)
        ax.set_xticks(x)
        ax.set_xticklabels(metric_labels, fontsize=10)
        ax.set_ylim(0, 1)
        ax.grid(True, axis="y", linestyle=":", alpha=0.6)

    # ---- Legend in bottom-right subplot ----
    legend_ax = axis_order["Legend"]
    legend_ax.axis("off")  # hide empty plot

    handles, labels = axes[0].get_legend_handles_labels()
    legend_ax.legend(
        handles,
        labels,
        loc="center",
        fontsize=11,
        title="Method",
        title_fontsize=12,
        frameon=False
    )

    plt.tight_layout(rect=[0, 0, 1, 0.96])
    plt.show()
plot_parallel_by_strategy_timing15(df)



# # ============================================================
# #  Fig.10 . Radar charts (each chart for one strategy), enlarge the difference of different lines, use different labels
# Radar chart: one subplot per strategy, 4 lines per chart
# # ============================================================

def radar_chart_by_strategy(df, target=0):
    filt_df = df.loc[
        (df["ThreAss"] == 0.5) &
        (df["ThreCon"] == 0.5) &
        (df["step"] == 40) &
        (df["target"] == target)
    ].copy()

    if filt_df.empty:
        raise ValueError("Filtered dataframe is empty for the given conditions.")

    # Variable labels & scales
    variables = {
        "satisfaction": "OS",
        "Bsupp": "SR",
        "cons": "CI",
        "PI": "PI*",
        "DG": "DG*",
    }
    var_keys = list(variables.keys())

    # Tuned ranges in *raw* metric space
    custom_scales = {
        "Bsupp": (0.43, 0.59),
        "satisfaction": (0.06, 0.25),
        "cons": (0.55, 0.60),
        "PI": (0.53, 0.60),
        "DG": (0.54, 0.69),
    }

    # Strategy and style setup
    strategy_labels = {
        "S1-Cognition improvement strategy": "S1",
        "S2-Social identity strategy": "S2",
        "S3-Resistance mitigation strategy": "S3",
        "S4-Support strengthening strategy": "S4",
        "S5-Network reconstruction strategy": "S5",
    }

    # Styling for the three intervention timings
    combo_styles = {
        15: {"color": "#F8766D", "linestyle": "-", "marker": "o"},  # Early
        25: {"color": "#7CAE00", "linestyle": "-", "marker": "s"},  # Mid-term
        35: {"color": "#00BFC4", "linestyle": "-", "marker": "D"},  # Late
    }
    timing_labels = {15: "Early", 25: "Mid-term", 35: "Late"}

    # Styling for the baseline (None)
    baseline_style = {"color": "black", "linestyle": "--", "marker": "x"}
    baseline_label = "None"

    data = filt_df.copy()
    data["DG"] = 1 - data["DG"]
    data["PI"] = 1 - data["PI"]

    fig, axes = plt.subplots(2, 3, subplot_kw=dict(polar=True), figsize=(12, 8))
    axes = axes.flatten()

    # Assign axes for each strategy and legend
    axis_order = {
        "S1": axes[0],
        "S2": axes[1],
        "S3": axes[2],
        "S4": axes[3],
        "S5": axes[4],
        "Legend": axes[5],
    }

    # 6th axis will be used for legend only
    axis_order["Legend"].set_axis_off()

    num_vars = len(var_keys)
    angles = np.linspace(0, 2 * np.pi, num_vars, endpoint=False).tolist()
    angles += angles[:1]  # close loop

    baseline_df = data[data["intervention"] == 0]

    for strategy_full, short_label in strategy_labels.items():
        ax = axis_order[short_label]

        strat_df = data[
            (data["intervention"] == 1) &
            (data["strategy"] == strategy_full)
        ]

        for timing, style in combo_styles.items():
            subset = strat_df[strat_df["timing"] == timing]
            if subset.empty:
                continue

            means = subset[var_keys].mean()

            norm_values = []
            for var in var_keys:
                min_val, max_val = custom_scales[var]
                if max_val != min_val:
                    val = (means[var] - min_val) / (max_val - min_val)
                else:
                    val = 0.0
                norm_values.append(val)

            values = norm_values + [norm_values[0]]   
            label = timing_labels.get(timing, f"T={timing}")

            ax.plot(
                angles,
                values,
                label=label,
                color=style["color"],
                linestyle=style["linestyle"],
                marker=style["marker"],
                markersize=5,
                linewidth=1.5,
            )
            ax.fill(angles, values, color=style["color"], alpha=0.15)

        if not baseline_df.empty:
            base_means = baseline_df[var_keys].mean()

            base_norm_values = []
            for var in var_keys:
                min_val, max_val = custom_scales[var]
                if max_val != min_val:
                    val = (base_means[var] - min_val) / (max_val - min_val)
                else:
                    val = 0.0
                base_norm_values.append(val)

            base_values = base_norm_values + [base_norm_values[0]]

            ax.plot(
                angles,
                base_values,
                label=baseline_label,
                color=baseline_style["color"],
                linestyle=baseline_style["linestyle"],
                marker=baseline_style["marker"],
                markersize=5,
                linewidth=1.5,
            )

        # --- Titles and axis labels ---
        ax.set_title(short_label, fontsize=13, y=1.1, color="darkmagenta")
        ax.set_xticks(angles[:-1])
        ax.set_xticklabels([variables[v] for v in var_keys], fontsize=11)
        ax.set_ylim(0, 1)
        ax.set_yticklabels([])
        ax.grid(True)

        # Optional: numeric radial scale in raw units
        radial_tick_pos = np.linspace(0, 1, 5)
        for j, var in enumerate(var_keys):
            angle = angles[j]
            min_val, max_val = custom_scales[var]
            for r in radial_tick_pos:
                if r == 0:
                    continue
                real_val = min_val + r * (max_val - min_val)
                text_r = r + 0.05 if r > 0.8 else r
                ax.text(
                    angle,
                    text_r,
                    f"{real_val:.2f}",
                    ha="center",
                    va="center",
                    fontsize=8,
                    color="gray",
                )

    legend_ax = axis_order["Legend"]
    legend_ax.set_axis_off()

    handles, labels = axis_order["S1"].get_legend_handles_labels()
    legend_ax.legend(
        handles,
        labels,
        loc="center",      
        bbox_to_anchor=(0.5, 0.5),
        fontsize=11,
        title="Timing",
        title_fontsize=12,
        frameon=False,
    )

    plt.tight_layout(rect=[0, 0, 1, 1], w_pad=0.5, h_pad=0.5)
    plt.show()

radar_chart_by_strategy(df, target=0)


# # ============================================================
# Figure 11-15 all together, Sensitivity analysis, heatmap+contour
# # 2D heat map, with thre_asse and thre_conf as axises
# distinguish major and minor, light-weight smoothing (no SciPy needed) ---
# # ============================================================
def _gaussian_smooth(arr, sigma=0.8):
    if sigma <= 0:
        return arr
    rad = max(1, int(3 * sigma))
    x = np.arange(-rad, rad + 1)
    g = np.exp(-(x**2) / (2 * sigma**2))
    g /= g.sum()
    tmp = np.apply_along_axis(lambda m: np.convolve(m, g, mode="same"), axis=1, arr=arr)
    out = np.apply_along_axis(lambda m: np.convolve(m, g, mode="same"), axis=0, arr=tmp)
    return out

def heatmap_with_contours_by_strategy(
    df,
    metric_col='PI',          # ####'Bsupp', 'satisfaction', 'PI','cons','DG'
    timing=15,
    target=1,
    step=40,
    threass=np.round(np.arange(0.1, 1.0, 0.2), 2),
    threcon=np.round(np.arange(0.1, 1.0, 0.2), 2),
    cmap="viridis",
    n_contours=8,                # total levels (minor+major)
    vmin=None, vmax=None,
    annot=False,
    rename_map=None,             # raw->pretty labels for display only
    upsample=4,                  # finer grid for smoother contours
    smooth_sigma=0.9,            # smoothing strength for contours (0 disables)
    major_every=2,               # every Nth level is "major" (labeled/bolder)
    minor_color="#1a0240",     # soft teal-green (fits viridis)
    major_color="#1a0240",     # warm amber/orange
):
    # pretty label for UI
    default_map = {"Bsupp":"SR","satisfaction":"OS","PI":"PI","cons":"CI","DG":"DG"}

    rename_map = {**default_map, **(rename_map or {})}
    display_label = rename_map.get(metric_col, metric_col)
    display_label_tex = f"${display_label}$"

    # --- checks & prep ---
    need = {"strategy","timing","target","intervention","step","ThreAss","ThreCon", metric_col}
    miss = need - set(df.columns)
    if miss:
        raise KeyError(f"Missing columns: {sorted(miss)}")

    w = df.copy()
    w["ThreAss"] = pd.to_numeric(w["ThreAss"], errors="coerce").round(2)
    w["ThreCon"] = pd.to_numeric(w["ThreCon"], errors="coerce").round(2)

    # strategy order and labels
    uniq = sorted(w["strategy"].dropna().unique().tolist())
    strategies = ["None"] + uniq
    labels = ["None"] + [f"$S_{{{i+1}}}$" for i in range(len(uniq))]

    # build pivot per strategy on requested grid
    def pivot_for(s):
        if s == "None":
            m = (w.timing.eq(timing) & w.target.eq(target) & w.intervention.eq(0) & w.step.eq(step))
        else:
            m = (w.timing.eq(timing) & w.target.eq(target) & w.intervention.eq(1) & w.step.eq(step) & w.strategy.eq(s))
        sub = w.loc[m, ["ThreAss","ThreCon", metric_col]]
        p = sub.pivot_table(index="ThreCon", columns="ThreAss", values=metric_col, aggfunc="mean")
        return p.reindex(index=threcon, columns=threass)

    pivots = [pivot_for(s) for s in strategies]

    # global color range
    if vmin is None or vmax is None:
        vals = np.concatenate([p.values[np.isfinite(p.values)] for p in pivots if p.size])
        if vals.size == 0:
            raise ValueError("No data available to compute color scale.")
        if vmin is None: vmin = float(vals.min())
        if vmax is None: vmax = float(vals.max())
        if not np.isfinite(vmin) or not np.isfinite(vmax) or vmin == vmax:
            vmax = vmin + 1e-9

    # layout with shared colorbar
    n = len(strategies); n_cols = 3; n_rows = (n + n_cols - 1)//n_cols
    fig, axes = plt.subplots(n_rows, n_cols, figsize=(12, 8), squeeze=False)
    fig.subplots_adjust(right=0.88)
    cax = fig.add_axes([0.90, 0.15, 0.02, 0.7])

    mappable = None
    levels = np.linspace(vmin, vmax, n_contours)
    major_levels = levels[::max(1, int(major_every))]
    minor_levels = np.setdiff1d(levels, major_levels)

    for i, (lab, p) in enumerate(zip(labels, pivots)):
        r, c = divmod(i, n_cols)
        ax = axes[r, c]

        # heatmap (slightly transparent so contours pop)
        hm = sns.heatmap(
            p, ax=ax, cmap=cmap, vmin=vmin, vmax=vmax, cbar=False,
            annot=annot, fmt=".2f" if annot else "", square=True
        )
        if mappable is None and hm.collections:
            mappable = hm.collections[0]
        # reduce opacity of the colored patches
        for coll in hm.collections:
            coll.set_alpha(0.88)

        # smooth contours (upsample + gaussian)
        Z = p.values.astype(float)
        if np.isfinite(Z).any():
            k = max(1, int(upsample))
            Zf = np.kron(Z, np.ones((k, k)))
            if smooth_sigma and smooth_sigma > 0:
                Zf = _gaussian_smooth(Zf, sigma=float(smooth_sigma))

            ny, nx = Z.shape
            Xf, Yf = np.meshgrid(
                np.linspace(0.5, nx - 0.5, Zf.shape[1]),
                np.linspace(0.5, ny - 0.5, Zf.shape[0])
            )

            levels = np.linspace(vmin, vmax, n_contours)
            draw_levels = levels[::2]  # every second contour only

            cs = ax.contour(
                Xf, Yf, Zf,
                levels=draw_levels,
                colors=major_color, linewidths=1.1, alpha=0.95
            )

            # Label only every other contour line
            ax.clabel(cs, levels=levels[::2], fmt="%.2f", fontsize=10, 
                      inline=True, 
                    #   manual=[(4, 1), (3, 2.5), (3, 1.2), (5, 1)],
                    #   manual=[(1, 5), (2, 2), (3, 2), (3.5, 1.5), (4, 0.8)],  # list of (x, y) positions
                      inline_spacing=10)

        # ticks at cell centers with actual thresholds
        ax.set_xticks(np.arange(len(p.columns)) + 0.5)
        ax.set_yticks(np.arange(len(p.index)) + 0.5)
        ax.set_xticklabels([f"{x:.1f}" for x in p.columns], fontsize=10)
        ax.set_yticklabels([f"{y:.1f}" for y in p.index], fontsize=10)

        # natural orientation: ThreCon increases upward
        ax.invert_yaxis()

        ax.set_xlabel(r"$\mu(\mathrm{SA})$", fontsize=12)
        ax.set_ylabel(r"$\mu(\mathrm{SI})$", fontsize=12)
        ax.set_title(lab, fontsize=12, pad=6)

    # remove unused axes
    for j in range(n, n_rows*n_cols):
        fig.delaxes(axes[j//n_cols, j % n_cols])

    # shared colorbar
    if mappable is not None:
        cb = fig.colorbar(mappable, cax=cax)
        cb.set_label(display_label_tex, fontsize=12)

    plt.show()

# Example
heatmap_with_contours_by_strategy(
    df,
    metric_col='PI',       # ####'Bsupp', 'satisfaction', 'PI','cons','DG'
    timing=15,
    target=1,
    cmap="viridis",  
    n_contours=6,    # more total levels; majors drawn every 2
    vmin=0.38,       # target=1#'SR' (0.26, 0.55), OS(0.06, 0.24), PI (0.38, 0.46), CI(0.5, 0.8), DG(0.18, 0.44)
    vmax=0.46,       # target=0#'SR' (0.26, 0.55), OS(0.06, 0.24), PI (0.38, 0.46), CI(0.5, 0.8), DG(0.3, 0.46)
    upsample=4,
    smooth_sigma=0.9,
    major_every=2,      # label every 2nd level
    minor_color= "#1a0240",      # soft teal-green (fits viridis)
    major_color= "#1a0240",      # warm amber/orange
)
    


# ============================================================
# Figure 16, Sensitivity analysis for Gini coefficient of ind_satis
# 2D heatmap + contour over (ThreAss, ThreCon), faceted by strategy
# using the individual data, "equality.csv",
# ============================================================
def _gaussian_smooth(arr, sigma=0.8):
    if sigma <= 0:
        return arr
    rad = max(1, int(3 * sigma))
    x = np.arange(-rad, rad + 1)
    g = np.exp(-(x**2) / (2 * sigma**2))
    g /= g.sum()
    tmp = np.apply_along_axis(lambda m: np.convolve(m, g, mode="same"), axis=1, arr=arr)
    out = np.apply_along_axis(lambda m: np.convolve(m, g, mode="same"), axis=0, arr=tmp)
    return out

def gini_coefficient(x):
    x = np.asarray(x, dtype=float)
    x = x[~np.isnan(x)]
    if x.size == 0:
        return np.nan

    min_x = np.min(x)
    if min_x < 0:
        x = x - min_x

    if np.all(x == 0):
        return 0.0

    x = np.sort(x)
    n = x.size
    cumx = np.cumsum(x)
    return float((n + 1 - 2 * np.sum(cumx) / cumx[-1]) / n)


def heatmap_gini_sensitivity_by_strategy(
    df,
    outcome_col="ind_satis",
    timing=35,
    target=1,
    threass=np.round(np.arange(0.1, 1.0, 0.2), 2),
    threcon=np.round(np.arange(0.1, 1.0, 0.2), 2),
    cmap="viridis",
    n_contours=8,
    vmin=0.02, 
    vmax=0.23,
    annot=False,
    upsample=4,
    smooth_sigma=1.0,
    major_every=2,
    contour_color="#1a0240",
):
    # --- checks ---
    need = {"humat_id", "ThreAss", "ThreCon", "timing", "target",
            "intervention", "strategy", outcome_col}
    miss = need - set(df.columns)
    if miss:
        raise KeyError(f"Missing columns: {sorted(miss)}")

    w = df.copy()

    # numeric + rounding so grid keys match
    w["ThreAss"] = pd.to_numeric(w["ThreAss"], errors="coerce").round(2)
    w["ThreCon"] = pd.to_numeric(w["ThreCon"], errors="coerce").round(2)
    w[outcome_col] = pd.to_numeric(w[outcome_col], errors="coerce")

    # strategy list: show "None" + all observed strategies
    uniq = sorted(w["strategy"].dropna().unique().tolist())
    strategies = ["None"] + uniq
    labels = ["None"] + [f"$S_{{{i+1}}}$" for i in range(len(uniq))]

    # ---- core computation: build a Gini pivot per strategy ----
    def pivot_gini_for(strategy_name):
        if strategy_name == "None":
            m = (
                w["timing"].eq(timing) &
                w["target"].eq(target) &
                w["intervention"].eq(0)
            )
        else:
            m = (
                w["timing"].eq(timing) &
                w["target"].eq(target) &
                w["intervention"].eq(1) &
                w["strategy"].eq(strategy_name)
            )

        sub = w.loc[m, ["ThreAss", "ThreCon", "humat_id", outcome_col]].dropna()

        if sub.empty:
            return pd.DataFrame(index=threcon, columns=threass, dtype=float)

        # 1) average repetitions within each humat_id per (ThreAss,ThreCon)
        humat_means = (
            sub.groupby(["ThreAss", "ThreCon", "humat_id"], as_index=False)[outcome_col]
            .mean()
            .rename(columns={outcome_col: "humat_mean"})
        )

        # 2) compute gini across humat_id for each (ThreAss,ThreCon)
        gini_by_cell = (
            humat_means.groupby(["ThreAss", "ThreCon"])["humat_mean"]
            .apply(gini_coefficient)
            .reset_index(name="gini")
        )

        # 3) pivot into matrix
        p = gini_by_cell.pivot(index="ThreCon", columns="ThreAss", values="gini")

        # force full grid
        return p.reindex(index=threcon, columns=threass)

    pivots = [pivot_gini_for(s) for s in strategies]

    # ---- global color range ----
    if vmin is None or vmax is None:
        vals = np.concatenate([p.values[np.isfinite(p.values)] for p in pivots if p.size])
        if vals.size == 0:
            raise ValueError("No data available to compute Gini heatmap.")
        if vmin is None:
            vmin = float(vals.min())
        if vmax is None:
            vmax = float(vals.max())
        if not np.isfinite(vmin) or not np.isfinite(vmax) or np.isclose(vmin, vmax):
            vmax = vmin + 1e-9

    # ---- layout ----
    n = len(strategies)
    n_cols = 3
    n_rows = (n + n_cols - 1) // n_cols
    fig, axes = plt.subplots(n_rows, n_cols, figsize=(12, 8), squeeze=False)
    fig.subplots_adjust(right=0.88)
    cax = fig.add_axes([0.90, 0.15, 0.02, 0.7])

    mappable = None

    for i, (lab, p) in enumerate(zip(labels, pivots)):
        r, c = divmod(i, n_cols)
        ax = axes[r, c]

        hm = sns.heatmap(
            p, ax=ax, cmap=cmap, vmin=vmin, vmax=vmax, cbar=False,
            annot=annot, fmt=".2f" if annot else "", square=True
        )
        if mappable is None and hm.collections:
            mappable = hm.collections[0]
        for coll in hm.collections:
            coll.set_alpha(0.90)

        # ---- smooth contours ----
        Z = p.values.astype(float)
        if np.isfinite(Z).any():
            k = max(1, int(upsample))
            Zf = np.kron(Z, np.ones((k, k)))
            if smooth_sigma and smooth_sigma > 0:
                Zf = _gaussian_smooth(Zf, sigma=float(smooth_sigma))

            ny, nx = Z.shape
            Xf, Yf = np.meshgrid(
                np.linspace(0.5, nx - 0.5, Zf.shape[1]),
                np.linspace(0.5, ny - 0.5, Zf.shape[0])
            )

            levels = np.linspace(vmin, vmax, n_contours)

            # draw only every 2nd contour level
            draw_levels = levels[::2]   # or levels[::major_every] since major_every=2

            if draw_levels.size:
                cs = ax.contour(
                    Xf, Yf, Zf,
                    levels=draw_levels,
                    colors=contour_color,
                    linewidths=1.3,
                    alpha=0.95
                )
                ax.clabel(cs, fmt="%.2f", fontsize=9,
                        inline=True, inline_spacing=10)
                
        # ticks at cell centers
        ax.set_xticks(np.arange(len(p.columns)) + 0.5)
        ax.set_yticks(np.arange(len(p.index)) + 0.5)
        ax.set_xticklabels([f"{x:.1f}" for x in p.columns], fontsize=10)
        ax.set_yticklabels([f"{y:.1f}" for y in p.index], fontsize=10)

        ax.invert_yaxis()
        ax.set_xlabel(r"$\mu(\mathrm{SA})$", fontsize=12)
        ax.set_ylabel(r"$\mu(\mathrm{SI})$", fontsize=12)
        ax.set_title(lab, fontsize=12, pad=6)

    # remove unused axes
    for j in range(n, n_rows * n_cols):
        fig.delaxes(axes[j // n_cols, j % n_cols])

    # shared colorbar
    if mappable is not None:
        cb = fig.colorbar(mappable, cax=cax)
        cb.set_label(r"$Gini(\mathrm{Satisfaction})$", fontsize=12)

    plt.show()

heatmap_gini_sensitivity_by_strategy(
    df,
    outcome_col="ind_satis",
    timing=35,
    target=1,
    threass=np.round(np.arange(0.1, 1.0, 0.2), 2),
    threcon=np.round(np.arange(0.1, 1.0, 0.2), 2),
    cmap="viridis",
    n_contours=10,
    vmin=0.02, 
    vmax=0.23,
    upsample=4,
    smooth_sigma=1.0,
    major_every=2,
    contour_color="#1a0240",
)
