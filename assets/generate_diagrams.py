"""
Module 2: Database Design and Normalization
PNG Diagram Generator — Normalization Journey (1NF → 2NF → 3NF flow)
Database Management with AI Integration | General Assembly
"""

import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
from matplotlib.patches import FancyArrowPatch
import matplotlib.patheffects as pe
import os

# ── Color palette ──────────────────────────────────────────────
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

# ── Figure setup ───────────────────────────────────────────────
fig, ax = plt.subplots(figsize=(16, 10))
fig.set_facecolor(BG)
ax.set_facecolor(BG)
ax.set_xlim(0, 16)
ax.set_ylim(0, 10.5)
ax.axis("off")

# ── Helpers ────────────────────────────────────────────────────
def card(ax, x, y, w, h, color, title, rows, title_color=None, muted_rows=None):
    """Draw a table card with a header and rows."""
    title_color = title_color or color
    muted_rows = muted_rows or []
    # Card background
    rect = mpatches.FancyBboxPatch(
        (x, y), w, h,
        boxstyle="round,pad=0.05",
        facecolor=CARD, edgecolor=color, linewidth=1.5, zorder=2
    )
    ax.add_patch(rect)
    # Header strip
    header = mpatches.FancyBboxPatch(
        (x, y + h - 0.52), w, 0.52,
        boxstyle="round,pad=0.04",
        facecolor=color + "33", edgecolor=color, linewidth=1.5, zorder=3
    )
    ax.add_patch(header)
    ax.text(x + w / 2, y + h - 0.26, title,
            ha="center", va="center", fontsize=8.5, color=title_color,
            fontweight="bold", zorder=4)
    # Rows
    row_h = (h - 0.52) / max(len(rows), 1)
    for i, row in enumerate(rows):
        row_y = y + h - 0.52 - (i + 0.5) * row_h
        row_color = MUTED if row in muted_rows else WHITE
        ax.text(x + 0.18, row_y, row,
                ha="left", va="center", fontsize=7.5, color=row_color,
                fontfamily="monospace", zorder=4)


def arrow(ax, x0, y0, x1, y1, color=MUTED, lw=1.8):
    """Draw a curved arrow."""
    ax.annotate(
        "", xy=(x1, y1), xytext=(x0, y0),
        arrowprops=dict(
            arrowstyle="-|>",
            color=color,
            lw=lw,
            connectionstyle="arc3,rad=0.0",
        ),
        zorder=5
    )


def badge(ax, x, y, text, color):
    """Draw a small pill badge."""
    rect = mpatches.FancyBboxPatch(
        (x - 0.55, y - 0.18), 1.1, 0.36,
        boxstyle="round,pad=0.06",
        facecolor=color + "22", edgecolor=color, linewidth=1.3, zorder=6
    )
    ax.add_patch(rect)
    ax.text(x, y, text, ha="center", va="center",
            fontsize=8, color=color, fontweight="bold", zorder=7)


def problem_label(ax, x, y, text, color=RED):
    ax.text(x, y, f"✗  {text}", ha="left", va="center",
            fontsize=7, color=color, zorder=5)


def fix_label(ax, x, y, text, color=GREEN):
    ax.text(x, y, f"✓  {text}", ha="left", va="center",
            fontsize=7, color=color, zorder=5)


# ══════════════════════════════════════════════════════════════
# TITLE
# ══════════════════════════════════════════════════════════════
ax.text(8, 10.1, "The Normalization Journey",
        ha="center", va="center", fontsize=18, color=WHITE, fontweight="bold")
ax.text(8, 9.7, "Eliminating redundancy and anomalies step by step: Unnormalized → 1NF → 2NF → 3NF",
        ha="center", va="center", fontsize=9.5, color=MUTED)

# ══════════════════════════════════════════════════════════════
# STAGE 0 — Unnormalized (UNF)
# ══════════════════════════════════════════════════════════════
s0_x = 0.4

# Badge + rule subtitle
badge(ax, s0_x + 1.35, 9.1, "UNF", RED)
ax.text(s0_x + 1.35, 8.72, "Repeating groups;\nnot atomic", ha="center",
        va="center", fontsize=7, color=MUTED, multialignment="center")

# Table card
card(ax, s0_x, 2.6, 2.7, 4.7,
     RED, "orders_flat",
     [
         "order_id",
         "customer_name",
         "customer_email",
         "customer_city",
         "product_ids",       # repeating group
         "product_names",     # repeating group
         "quantities",        # repeating group
         "order_date",
         "total_price",
     ],
     muted_rows=["product_ids", "product_names", "quantities"])

# Problems
problem_label(ax, s0_x, 2.3, "Repeating groups (multi-values in one cell)")
problem_label(ax, s0_x, 1.95, "No atomic values — violates 1NF")
problem_label(ax, s0_x, 1.60, "Cannot query individual products")

# ══════════════════════════════════════════════════════════════
# ARROW UNF → 1NF
# ══════════════════════════════════════════════════════════════
arrow(ax, 3.25, 5.0, 3.9, 5.0, color=ORANGE, lw=2.2)
ax.text(3.57, 5.35, "Atomize", ha="center", va="center",
        fontsize=7.5, color=ORANGE, fontweight="bold")
ax.text(3.57, 4.72, "one value\nper cell", ha="center", va="center",
        fontsize=7, color=MUTED)

# ══════════════════════════════════════════════════════════════
# STAGE 1 — 1NF
# ══════════════════════════════════════════════════════════════
s1_x = 4.0

badge(ax, s1_x + 1.35, 9.1, "1NF", ORANGE)
ax.text(s1_x + 1.35, 8.72, "Atomic values;\none value per cell", ha="center",
        va="center", fontsize=7, color=MUTED, multialignment="center")

card(ax, s1_x, 2.6, 2.7, 4.7,
     ORANGE, "orders_1nf",
     [
         "order_id",
         "product_id",     # composite PK
         "customer_name",
         "customer_email",
         "customer_city",
         "product_name",
         "quantity",
         "order_date",
         "total_price",
     ],
     title_color=ORANGE)

fix_label(ax, s1_x, 2.3, "Atomic values — one value per cell")
problem_label(ax, s1_x, 1.95, "Partial dependency: customer columns")
problem_label(ax, s1_x, 1.60, "depend only on order_id, not full PK")

# ══════════════════════════════════════════════════════════════
# ARROW 1NF → 2NF
# ══════════════════════════════════════════════════════════════
arrow(ax, 6.85, 5.0, 7.5, 5.0, color=YELLOW, lw=2.2)
ax.text(7.17, 5.35, "Remove", ha="center", va="center",
        fontsize=7.5, color=YELLOW, fontweight="bold")
ax.text(7.17, 4.72, "partial\ndependencies", ha="center", va="center",
        fontsize=7, color=MUTED)

# ══════════════════════════════════════════════════════════════
# STAGE 2 — 2NF  (two tables side by side)
# ══════════════════════════════════════════════════════════════
s2_x = 7.6

badge(ax, s2_x + 1.35, 9.1, "2NF", YELLOW)
ax.text(s2_x + 1.35, 8.72, "No partial\ndependencies", ha="center",
        va="center", fontsize=7, color=MUTED, multialignment="center")

# orders table
card(ax, s2_x, 4.3, 2.7, 3.1,
     YELLOW, "orders",
     [
         "order_id",
         "customer_id  FK",
         "order_date",
         "total_price",
     ],
     title_color=YELLOW)

# order_items table
card(ax, s2_x, 1.1, 2.7, 2.85,
     YELLOW, "order_items",
     [
         "order_id  FK",
         "product_id  FK",
         "quantity",
     ],
     title_color=YELLOW)

# connector between the two 2NF tables
ax.plot([s2_x + 1.35, s2_x + 1.35], [4.3, 3.95], color=YELLOW,
        linewidth=1.2, alpha=0.6, linestyle="--", zorder=3)

fix_label(ax, s2_x, 0.85, "No partial dependencies")
problem_label(ax, s2_x, 0.52, "Transitive dependency: city depends")
problem_label(ax, s2_x, 0.22, "on customer, not on order_id")

# ══════════════════════════════════════════════════════════════
# ARROW 2NF → 3NF
# ══════════════════════════════════════════════════════════════
arrow(ax, 10.45, 5.0, 11.1, 5.0, color=BLUE, lw=2.2)
ax.text(10.77, 5.35, "Remove", ha="center", va="center",
        fontsize=7.5, color=BLUE, fontweight="bold")
ax.text(10.77, 4.72, "transitive\ndependencies", ha="center", va="center",
        fontsize=7, color=MUTED)

# ══════════════════════════════════════════════════════════════
# STAGE 3 — 3NF  (three tables)
# ══════════════════════════════════════════════════════════════
s3_x = 11.2

badge(ax, s3_x + 1.35, 9.1, "3NF", BLUE)
ax.text(s3_x + 1.35, 8.72, "No transitive\ndependencies", ha="center",
        va="center", fontsize=7, color=MUTED, multialignment="center")

# customers
card(ax, s3_x, 5.6, 2.7, 2.0,
     BLUE, "customers",
     [
         "customer_id",
         "customer_name",
         "customer_email",
         "customer_city",
     ],
     title_color=BLUE)

# orders (simplified)
card(ax, s3_x, 3.2, 2.7, 2.05,
     BLUE, "orders",
     [
         "order_id",
         "customer_id  FK",
         "order_date",
         "total_price",
     ],
     title_color=BLUE)

# order_items
card(ax, s3_x, 1.1, 2.7, 1.8,
     BLUE, "order_items",
     [
         "order_id  FK",
         "product_id  FK",
         "quantity",
     ],
     title_color=BLUE)

# Connectors between 3NF tables
ax.plot([s3_x + 1.35, s3_x + 1.35], [5.6, 5.25], color=BLUE,
        linewidth=1.2, alpha=0.6, linestyle="--", zorder=3)
ax.plot([s3_x + 1.35, s3_x + 1.35], [3.2, 2.9], color=BLUE,
        linewidth=1.2, alpha=0.6, linestyle="--", zorder=3)

fix_label(ax, s3_x, 0.85, "No partial dependencies")
fix_label(ax, s3_x, 0.55, "No transitive dependencies")
fix_label(ax, s3_x, 0.25, "Every column depends only on the PK")


# ══════════════════════════════════════════════════════════════
# LEGEND
# ══════════════════════════════════════════════════════════════
legend_items = [
    mpatches.Patch(facecolor=RED,    edgecolor=RED,    label="Unnormalized (UNF)"),
    mpatches.Patch(facecolor=ORANGE, edgecolor=ORANGE, label="First Normal Form (1NF)"),
    mpatches.Patch(facecolor=YELLOW, edgecolor=YELLOW, label="Second Normal Form (2NF)"),
    mpatches.Patch(facecolor=BLUE,   edgecolor=BLUE,   label="Third Normal Form (3NF)"),
]
legend = ax.legend(
    handles=legend_items, loc="lower center",
    ncol=4, frameon=True, framealpha=0.15,
    facecolor=CARD, edgecolor=BORDER,
    fontsize=8, labelcolor=WHITE,
    bbox_to_anchor=(0.5, -0.04),
)

# ── Save ───────────────────────────────────────────────────────
out_dir = os.path.dirname(os.path.abspath(__file__))
out_path = os.path.join(out_dir, "normalization_journey.png")
fig.savefig(out_path, dpi=180, bbox_inches="tight",
            facecolor=BG, edgecolor="none")
print(f"Saved: {out_path}")
plt.close(fig)
