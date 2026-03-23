"""
Module 2: Database Design and Normalization
PNG Diagram Generator — Normalization Journey (UNF → 1NF → 2NF → 3NF)
Database Management with AI Integration | General Assembly
"""

import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
from matplotlib.patches import FancyArrowPatch
import numpy as np

BG     = "#0D1117"
CARD   = "#161B22"
BORDER = "#30363D"
BLUE   = "#58A6FF"
GREEN  = "#3FB950"
ORANGE = "#F78166"
PURPLE = "#BC8CFF"
YELLOW = "#E3B341"
TEAL   = "#39D353"
WHITE  = "#E6EDF3"
MUTED  = "#8B949E"
RED    = "#F85149"

fig, ax = plt.subplots(figsize=(16, 9))
fig.set_facecolor(BG)
ax.set_facecolor(BG)
ax.set_xlim(0, 16)
ax.set_ylim(0, 9)
ax.axis("off")

# ── Stage definitions ──────────────────────────────────────────
stages = [
    {
        "x": 0.5, "label": "UNF",
        "full": "Unnormalized",
        "color": RED,
        "rule": "No structure",
        "problems": ["Repeating groups", "Nested lists", "Mixed concerns"],
        "example_cols": ["order_id", "customer_name", "customer_email",
                         "product_id", "product_name", "category",
                         "unit_price", "quantity"],
        "dim_cols": [2, 3, 5, 6],
    },
    {
        "x": 4.5, "label": "1NF",
        "full": "First Normal Form",
        "color": ORANGE,
        "rule": "Atomic values · Unique rows",
        "problems": ["Partial dependencies", "Repeated customer data"],
        "example_cols": ["order_id *", "product_id *", "customer_name",
                         "customer_email", "product_name", "category",
                         "unit_price", "quantity"],
        "dim_cols": [2, 3, 5, 6],
    },
    {
        "x": 8.5, "label": "2NF",
        "full": "Second Normal Form",
        "color": YELLOW,
        "rule": "No partial dependencies",
        "problems": ["Transitive dependencies", "category → manager"],
        "example_cols": ["orders(order_id, customer_id)",
                         "customers(customer_id, name, email)",
                         "order_items(order_id, product_id, qty)",
                         "products(product_id, name, category, price)"],
        "dim_cols": [],
    },
    {
        "x": 12.5, "label": "3NF",
        "full": "Third Normal Form",
        "color": GREEN,
        "rule": "No transitive dependencies",
        "problems": [],
        "example_cols": ["orders", "customers",
                         "order_items", "products",
                         "categories"],
        "dim_cols": [],
    },
]

card_w = 3.2
card_h = 5.8
card_y = 1.4

# ── Draw stage cards ───────────────────────────────────────────
for s in stages:
    x = s["x"]
    col = s["color"]

    # Card background
    rect = mpatches.FancyBboxPatch(
        (x, card_y), card_w, card_h,
        boxstyle="round,pad=0.08", linewidth=2,
        facecolor=CARD, edgecolor=col, zorder=2
    )
    ax.add_patch(rect)

    # Colored header strip
    header = mpatches.FancyBboxPatch(
        (x, card_y + card_h - 1.1), card_w, 1.1,
        boxstyle="round,pad=0.08", linewidth=0,
        facecolor=col, zorder=3
    )
    ax.add_patch(header)

    # Stage badge label
    ax.text(x + card_w / 2, card_y + card_h - 0.38,
            s["label"], ha="center", va="center",
            fontsize=18, fontweight="bold", color=BG, zorder=4)

    # Full name below badge
    ax.text(x + card_w / 2, card_y + card_h - 0.85,
            s["full"], ha="center", va="center",
            fontsize=7.5, color=BG, zorder=4, style="italic")

    # Rule line
    ax.text(x + card_w / 2, card_y + card_h - 1.35,
            s["rule"], ha="center", va="center",
            fontsize=8, color=col, fontweight="bold", zorder=4)

    # Column list or table list
    col_y = card_y + card_h - 1.75
    for i, col_name in enumerate(s["example_cols"]):
        dim = i in s["dim_cols"]
        fc = MUTED if dim else WHITE
        bullet_col = MUTED if dim else col
        ax.text(x + 0.22, col_y - i * 0.42,
                "▸", ha="left", va="center",
                fontsize=8, color=bullet_col, zorder=4)
        ax.text(x + 0.45, col_y - i * 0.42,
                col_name, ha="left", va="center",
                fontsize=7.5, color=fc, zorder=4,
                fontfamily="monospace")

    # Problems badges
    prob_y = card_y + 0.25
    for prob in s["problems"]:
        ax.text(x + card_w / 2, prob_y,
                f"⚠ {prob}", ha="center", va="center",
                fontsize=6.8, color=RED, zorder=4,
                bbox=dict(boxstyle="round,pad=0.15", facecolor="#2A1010",
                          edgecolor=RED, linewidth=0.8))
        prob_y += 0.35

    if not s["problems"]:
        ax.text(x + card_w / 2, card_y + 0.4,
                "✓ Production ready", ha="center", va="center",
                fontsize=7.5, color=GREEN, zorder=4,
                bbox=dict(boxstyle="round,pad=0.18", facecolor="#0A1E12",
                          edgecolor=GREEN, linewidth=0.8))

# ── Arrows between stages ──────────────────────────────────────
arrow_labels = [
    "Atomic values\n+ unique rows",
    "Remove partial\ndependencies",
    "Remove transitive\ndependencies",
]
arrow_colors = [ORANGE, YELLOW, GREEN]

for i in range(3):
    x_start = stages[i]["x"] + card_w + 0.05
    x_end   = stages[i + 1]["x"] - 0.05
    y_mid   = card_y + card_h / 2

    ax.annotate("",
        xy=(x_end, y_mid), xytext=(x_start, y_mid),
        arrowprops=dict(arrowstyle="->", color=arrow_colors[i],
                        lw=2.0, connectionstyle="arc3,rad=0"),
        zorder=5)

    ax.text((x_start + x_end) / 2, y_mid + 0.42,
            arrow_labels[i], ha="center", va="center",
            fontsize=7, color=arrow_colors[i], zorder=5,
            multialignment="center")

# ── Title ──────────────────────────────────────────────────────
ax.text(8.0, 8.55, "The Normalization Journey",
        ha="center", va="center", fontsize=16,
        color=WHITE, fontweight="bold")
ax.text(8.0, 8.18,
        "Each normal form eliminates one class of data redundancy",
        ha="center", va="center", fontsize=9.5, color=MUTED)

# ── Legend ─────────────────────────────────────────────────────
legend_items = [
    mpatches.Patch(facecolor=RED,    edgecolor=RED,    label="UNF — No structure"),
    mpatches.Patch(facecolor=ORANGE, edgecolor=ORANGE, label="1NF — Atomic values"),
    mpatches.Patch(facecolor=YELLOW, edgecolor=YELLOW, label="2NF — No partial deps"),
    mpatches.Patch(facecolor=GREEN,  edgecolor=GREEN,  label="3NF — Production target"),
]
ax.legend(handles=legend_items, loc="lower center",
          ncol=4, frameon=True, framealpha=0.15,
          facecolor=CARD, edgecolor=BORDER,
          fontsize=8, labelcolor=WHITE,
          bbox_to_anchor=(0.5, 0.0))

import os
out_path = "/home/claude/M2-module/assets/normalization_journey.png"
fig.savefig(out_path, dpi=180, bbox_inches="tight",
            facecolor=BG, edgecolor="none")
print(f"Saved: {out_path}")
plt.close(fig)
