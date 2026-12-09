"""Make two X-post charts (16:9, 3840x2160) from computed CSV inputs.

Stdout is ASCII only. All numbers shown in the figures are computed
from the input files listed below; no hand-typed data values.
"""
import math
import unicodedata
from decimal import ROUND_HALF_UP, Decimal
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.font_manager as fm
import matplotlib.patheffects as pe
import matplotlib.pyplot as plt
import pandas as pd
from matplotlib.lines import Line2D
from matplotlib.patches import Patch, Polygon, Rectangle
from matplotlib.text import Text
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "output"

# --- Japanese font: Yu Gothic -> Meiryo -> BIZ UDGothic -> Noto Sans JP ---
_available = {f.name for f in fm.fontManager.ttflist}
for _cand in ["Yu Gothic", "Meiryo", "BIZ UDGothic", "Noto Sans JP"]:
    if _cand in _available:
        plt.rcParams["font.family"] = _cand
        break
plt.rcParams["axes.unicode_minus"] = False

BLUE = "#0072B2"
ORANGE = "#E69F00"
GREEN = "#009E73"
VERM = "#D55E00"
GRAY = "#8C8C8C"
DARKGRAY = "#404040"

SOURCE = (
    "出典: 各行公式サイトの2026年12月適用金利・商品概要説明書（sources.md）"
    "/ モデル: 元利均等・円未満端数なし・各行の最優遇金利（審査や取引条件で変わります）"
    "/ 逆転の境界は Lean 4 + Mathlib で証明"
)
# The mandated source line is 16.4in wide at 12.5pt in Yu Gothic, i.e. wider
# than the 16in figure; 11.5pt keeps the full text inside the figure.
SOURCE_FONTSIZE = 11.5

_SHORT_BY_ID = {
    "hachijuni": "八十二長野",
    "netbk": "ドコモSMTBネット",
    "chuorokin": "中央ろうきん",
    "smtb": "三井住友信託",
}


def short_name(bank_id, bank_name):
    if bank_id in _SHORT_BY_ID:
        return _SHORT_BY_ID[bank_id]
    if bank_name.endswith("銀行"):
        return bank_name[:-2]
    return bank_name


def check_png(path):
    with Image.open(path) as im:
        assert im.size == (3840, 2160), (str(path), im.size)


def bbox_overlaps(b1, b2):
    return b1.x0 < b2.x1 and b2.x0 < b1.x1 and b1.y0 < b2.y1 and b2.y0 < b1.y1


# --- pixel-space geometry helpers (rects are (x0, y0, x1, y1) tuples) ---
def text_box_rect(t):
    """Window extent of a Text (label box used for placement checks)."""
    b = Text.get_window_extent(t)
    return (float(b.x0), float(b.y0), float(b.x1), float(b.y1))


def rects_overlap(r1, r2):
    return r1[0] < r2[2] and r2[0] < r1[2] and r1[1] < r2[3] and r2[1] < r1[3]


def expand_rect(r, d):
    return (r[0] - d, r[1] - d, r[2] + d, r[3] + d)


def closest_point_on_rect(px, py, r):
    return (min(max(px, r[0]), r[2]), min(max(py, r[1]), r[3]))


def point_rect_dist(px, py, r):
    qx, qy = closest_point_on_rect(px, py, r)
    return math.hypot(px - qx, py - qy)


def seg_point_dist(px, py, seg):
    x1, y1, x2, y2 = seg
    dx, dy = x2 - x1, y2 - y1
    denom = dx * dx + dy * dy
    if denom == 0:
        return math.hypot(px - x1, py - y1)
    t = ((px - x1) * dx + (py - y1) * dy) / denom
    t = min(max(t, 0.0), 1.0)
    return math.hypot(px - (x1 + t * dx), py - (y1 + t * dy))


def _seg_intersect(p, p2, q, q2):
    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    def on(o, a, b):
        return (min(o[0], b[0]) - 1e-9 <= a[0] <= max(o[0], b[0]) + 1e-9
                and min(o[1], b[1]) - 1e-9 <= a[1] <= max(o[1], b[1]) + 1e-9)

    d1, d2 = cross(q, q2, p), cross(q, q2, p2)
    d3, d4 = cross(p, p2, q), cross(p, p2, q2)
    if ((d1 > 0 and d2 < 0) or (d1 < 0 and d2 > 0)) and \
       ((d3 > 0 and d4 < 0) or (d3 < 0 and d4 > 0)):
        return True
    eps = 1e-9
    if abs(d1) <= eps and on(q, p, q2):
        return True
    if abs(d2) <= eps and on(q, p2, q2):
        return True
    if abs(d3) <= eps and on(p, q, p2):
        return True
    if abs(d4) <= eps and on(p, q2, p2):
        return True
    return False


def seg_rect_intersect(seg, r):
    x1, y1, x2, y2 = seg
    for (px, py) in ((x1, y1), (x2, y2)):
        if r[0] <= px <= r[2] and r[1] <= py <= r[3]:
            return True
    corners = [(r[0], r[1]), (r[2], r[1]), (r[2], r[3]), (r[0], r[3])]
    for i in range(4):
        if _seg_intersect((x1, y1), (x2, y2), corners[i], corners[(i + 1) % 4]):
            return True
    return False


def assert_all_texts_inside(fig):
    fig_box = fig.bbox
    n_out = 0
    for t in fig.findobj(Text):
        b = Text.get_window_extent(t)
        if (b.x0 < fig_box.x0 - 1 or b.x1 > fig_box.x1 + 1
                or b.y0 < fig_box.y0 - 1 or b.y1 > fig_box.y1 + 1):
            n_out += 1
    assert n_out == 0, "text outside figure: %d" % n_out
    return n_out


# ============================================================
# Chart 1: surface-rate rank vs 5y total-cost rank scatter
# ============================================================
def make_chart1():
    base = pd.read_csv(OUT / "baseline_bank_ranks.csv")
    plans = pd.read_csv(ROOT / "data" / "plans_normalized.csv")
    need = plans[["plan_id", "upfront_fee_pct",
                 "guarantee_upfront_yen_per_million_35y"]].copy()
    df = base.merge(need, on="plan_id", how="left")
    assert df["upfront_fee_pct"].notna().all()

    def cost_group(row):
        if row["upfront_fee_pct"] >= 1:
            return "定率手数料型（借入額×2.2%など）"
        if row["guarantee_upfront_yen_per_million_35y"] > 0:
            return "保証料一括前払い型"
        return "定額手数料・金利上乗せ型（初期費用が小さい）"

    df["cost_type_group"] = df.apply(cost_group, axis=1)
    df["rank_shift"] = df["rank_cost_5y"] - df["rank_rate"]
    label_ids = ["daishihokuetsu", "kansaimirai", "mizuho", "mufg", "fukuoka",
                 "ashikaga", "chuorokin", "rakuten", "paypay", "aujibun"]
    df["labeled"] = df["bank_id"].isin(label_ids)
    n = len(df)

    out1 = df[["bank_id", "bank_name", "plan_id", "cost_type_group",
               "surface_rate_pct", "rank_rate", "cost_5y_yen",
               "rank_cost_5y", "rank_shift", "labeled"]].copy()
    out1.to_csv(OUT / "chart1_data.csv", index=False)

    # jitter identical (rank_rate, rank_cost_5y) points in x only, within +-0.18
    df["x_jit"] = df["rank_rate"].astype(float)
    for _, grp in df.groupby(["rank_rate", "rank_cost_5y"]):
        if len(grp) > 1:
            offs = [(-0.18 + 0.36 * i / (len(grp) - 1)) for i in range(len(grp))]
            df.loc[grp.index, "x_jit"] = grp["rank_rate"].astype(float).values + offs

    group_color = {
        "定率手数料型（借入額×2.2%など）": BLUE,
        "保証料一括前払い型": GREEN,
        "定額手数料・金利上乗せ型（初期費用が小さい）": ORANGE,
    }

    fig = plt.figure(figsize=(16, 9), dpi=240)
    fig.patch.set_facecolor("white")
    ax = fig.add_axes([0.065, 0.13, 0.915, 0.66])
    ax.set_facecolor("white")

    lo, hi = 0.5, n + 0.5
    ax.set_xlim(lo, hi)
    ax.set_ylim(hi, lo)  # rank 1 at top
    ticks = [1, 5, 10, 15, 20, 25, 30, 35, 40]
    ax.set_xticks(ticks)
    ax.set_yticks(ticks)
    ax.tick_params(labelsize=16)
    ax.grid(True, color="#CCCCCC", linewidth=0.8, alpha=0.7)
    ax.set_axisbelow(True)

    # regions: upper (cost rank better, y < x) green tint, lower vermilion tint
    ax.add_patch(Polygon([(lo, lo), (hi, lo), (hi, hi)], closed=True,
                         facecolor=GREEN, alpha=0.07, edgecolor="none", zorder=0))
    ax.add_patch(Polygon([(lo, lo), (lo, hi), (hi, hi)], closed=True,
                         facecolor=VERM, alpha=0.07, edgecolor="none", zorder=0))
    ax.plot([lo, hi], [lo, hi], color=GRAY, linestyle="--", linewidth=2.0, zorder=1)
    diag_text = ax.text(21.0, 18.6, "順位どおり", ha="center", va="center", fontsize=18,
            fontweight="bold", color="#555555", zorder=4,
            bbox=dict(boxstyle="round,pad=0.25", facecolor="white",
                      edgecolor="none", alpha=0.8))

    ax.scatter(df["x_jit"], df["rank_cost_5y"], s=240, c=df["cost_type_group"].map(group_color),
               edgecolors="white", linewidths=1.2, zorder=3)

    cheap_text = ax.text(40.3, 12.5, "見た目の金利より 実は安い", ha="right", va="center",
            fontsize=20, fontweight="bold", color=GREEN, zorder=4)
    costly_text = ax.text(1.0, 39.2, "見た目の金利より 実は高くつく", ha="left", va="center",
            fontsize=20, fontweight="bold", color=VERM, zorder=4)

    handles = [Line2D([0], [0], marker="o", color="none", markerfacecolor=c,
                      markeredgecolor="white", markersize=15, label=g)
               for g, c in group_color.items()]
    ax.legend(handles=handles, loc="upper right", fontsize=19, frameon=True,
              framealpha=0.95, edgecolor="#999999")

    ax.set_xlabel("表面金利の順位（1位 = 金利が低い）", fontsize=19)
    ax.set_ylabel("5年後に売ったときの実質コスト順位（上が安い）", fontsize=19)

    # --- label placement by pixel-space search, constraints (a)-(e) ---
    label_order = ["daishihokuetsu", "chuorokin", "ashikaga", "kansaimirai",
                   "mizuho", "mufg", "fukuoka", "paypay", "aujibun", "rakuten"]
    # Reference centres in data coords (x=rank_rate, y=rank_cost_5y), tried
    # as the first candidate for each label; the search result wins if a
    # reference centre violates a constraint.
    reference_centers = {
        "daishihokuetsu": (5.6, 3.0),
        "chuorokin": (12.4, 3.0),
        "ashikaga": (19.0, 4.7),
        "kansaimirai": (3.2, 13.7),
        "mizuho": (8.6, 19.7),
        "mufg": (11.8, 25.6),
        "fukuoka": (19.3, 25.6),
        "paypay": (26.5, 36.8),
        "aujibun": (36.6, 26.7),
        "rakuten": (38.3, 21.7),
    }
    by_id = df.set_index("bank_id")

    def label_color(row):
        shift = int(row["rank_shift"])
        if shift >= 3:
            return VERM
        if shift <= -3:
            return BLUE
        return DARKGRAY

    # Placeholder texts centred on their points; box sizes are measured
    # after a draw and then reused for every candidate of that label.
    label_texts = {}
    label_colors = {}
    for bid in label_ids:
        row = by_id.loc[bid]
        col = label_color(row)
        label_colors[bid] = col
        label = "{0} {1:.3f}%\n{2}位 → {3}位".format(
            short_name(bid, row["bank_name"]), float(row["surface_rate_pct"]),
            int(row["rank_rate"]), int(row["rank_cost_5y"]))
        label_texts[bid] = ax.text(
            float(row["x_jit"]), float(row["rank_cost_5y"]), label,
            ha="center", va="center", fontsize=15, fontweight="bold",
            color=col, zorder=6,
            bbox=dict(boxstyle="round,pad=0.25", facecolor="white",
                      edgecolor="none", alpha=0.85))

    fig.text(0.065, 0.948, "金利ランキングは、5年で売るとこう入れ替わる",
             ha="left", va="center", fontsize=34, fontweight="bold", color="#222222")
    fig.text(0.065, 0.902,
             f"変動金利 {n}行の最優遇プラン / 借入5,000万円・35年返済・5年後に売却(一括完済)",
             ha="left", va="center", fontsize=19, color="#333333")
    fig.text(0.065, 0.862,
             "手数料・保証料・繰上返済手数料込みの総コストで順位付け",
             ha="left", va="center", fontsize=19, color="#333333")
    fig.text(0.01, 0.012, SOURCE, ha="left", va="bottom",
             fontsize=SOURCE_FONTSIZE, color="#777777")

    fig.canvas.draw()

    ax_box = ax.bbox
    ax_rect = (float(ax_box.x0), float(ax_box.y0),
               float(ax_box.x1), float(ax_box.y1))
    ylabel_box = Text.get_window_extent(ax.yaxis.label)
    assert ylabel_box.y0 >= ax_rect[1] and ylabel_box.y1 <= ax_rect[3], \
        "ylabel extends beyond axes vertical range"

    leg = ax.get_legend()
    assert leg is not None
    lb = leg.get_window_extent()
    fixed_rects = [
        (float(lb.x0), float(lb.y0), float(lb.x1), float(lb.y1)),
        text_box_rect(diag_text),
        text_box_rect(cheap_text),
        text_box_rect(costly_text),
    ]

    point_px = {}
    for _, row in df.iterrows():
        px, py = ax.transData.transform(
            (float(row["x_jit"]), float(row["rank_cost_5y"])))
        point_px[row["bank_id"]] = (float(px), float(py))
    all_points = list(point_px.values())
    # scatter marker face radius in px: matplotlib scales the unit circle
    # (radius 0.5) by sqrt(s) -> path radius sqrt(s)/2 pt, minus half the
    # 1.2pt edge linewidth (the coloured face inside the white edge)
    marker_radius_px = (math.sqrt(240.0) / 2.0 - 1.2 / 2.0) \
        * float(fig.dpi) / 72.0

    label_wh = {}
    for bid in label_ids:
        r = text_box_rect(label_texts[bid])
        label_wh[bid] = (r[2] - r[0], r[3] - r[1])

    def leader_for(bid, cx, cy):
        px, py = point_px[bid]
        w, h = label_wh[bid]
        rect = (cx - w / 2.0, cy - h / 2.0, cx + w / 2.0, cy + h / 2.0)
        qx, qy = closest_point_on_rect(px, py, rect)
        return rect, (px, py, qx, qy), math.hypot(px - qx, py - qy)

    def independent_ok(bid, rect, leader):
        # (b) box vs every point (marker radius + 4 px)
        for (qx, qy) in all_points:
            if point_rect_dist(qx, qy, rect) < marker_radius_px + 4:
                return False
        # (d) box inside axes with >= 8 px margin
        if (rect[0] < ax_rect[0] + 8 or rect[2] > ax_rect[2] - 8
                or rect[1] < ax_rect[1] + 8 or rect[3] > ax_rect[3] - 8):
            return False
        # (e) box vs legend / fixed texts
        for fr in fixed_rects:
            if rects_overlap(rect, fr):
                return False
        # (c) leader vs other points (marker radius + 2 px)
        for qbid, (qx, qy) in point_px.items():
            if qbid == bid:
                continue
            if seg_point_dist(qx, qy, leader) < marker_radius_px + 2:
                return False
        # (e) leader vs legend / fixed texts
        for fr in fixed_rects:
            if seg_rect_intersect(leader, fr):
                return False
        return True

    distances_px = [110, 170, 240, 320, 420, 540]
    candidates = {}
    for bid in label_order:
        px, py = point_px[bid]
        raw = []
        if bid in reference_centers:
            rx, ry = ax.transData.transform(reference_centers[bid])
            raw.append((float(rx), float(ry)))
        grid = []
        for dist in distances_px:
            for k in range(16):
                theta = math.radians(k * 22.5)
                grid.append((px + dist * math.cos(theta),
                             py + dist * math.sin(theta)))
        # shortest leader first, then greedy + backtracking (DFS below)
        grid.sort(key=lambda c: leader_for(bid, c[0], c[1])[2])
        raw.extend(grid)
        seen = []
        lst = []
        for (cx, cy) in raw:
            if any(math.hypot(cx - sx, cy - sy) < 1.0 for (sx, sy) in seen):
                continue
            seen.append((cx, cy))
            rect, leader, llen = leader_for(bid, cx, cy)
            if independent_ok(bid, rect, leader):
                lst.append({"bank_id": bid, "cx": cx, "cy": cy,
                            "rect": rect, "leader": leader,
                            "leader_len": llen})
        candidates[bid] = lst
    print("chart1 candidates: {0}".format(
        " ".join("{0}={1}".format(b, len(candidates[b]))
                 for b in label_order)))
    assert all(len(candidates[b]) > 0 for b in label_order)

    placed = []
    solution = [None]

    def dfs(idx):
        if idx == len(label_order):
            solution[0] = list(placed)
            return True
        bid = label_order[idx]
        for cand in candidates[bid]:
            ok = True
            for other in placed:
                # (a) boxes expanded by 6 px must not overlap
                if rects_overlap(expand_rect(cand["rect"], 6),
                                 expand_rect(other["rect"], 6)):
                    ok = False
                    break
                # (c) leaders must not cross other label boxes
                if seg_rect_intersect(cand["leader"], other["rect"]):
                    ok = False
                    break
                if seg_rect_intersect(other["leader"], cand["rect"]):
                    ok = False
                    break
            if not ok:
                continue
            placed.append(cand)
            if dfs(idx + 1):
                return True
            placed.pop()
        return False

    assert dfs(0), "chart1 label search found no placement"
    chosen = {c["bank_id"]: c for c in solution[0]}

    inv = ax.transData.inverted()
    for bid in label_order:
        cand = chosen[bid]
        xd, yd = inv.transform((cand["cx"], cand["cy"]))
        label_texts[bid].set_position((float(xd), float(yd)))
        px, py, qx, qy = cand["leader"]
        llen = math.hypot(qx - px, qy - py)
        if llen > 0:
            sx = px + (qx - px) / llen * marker_radius_px
            sy = py + (qy - py) / llen * marker_radius_px
        else:
            sx, sy = px, py
        s_data = inv.transform((sx, sy))
        q_data = inv.transform((qx, qy))
        ax.plot([float(s_data[0]), float(q_data[0])],
                [float(s_data[1]), float(q_data[1])],
                color=label_colors[bid], linewidth=1.2, zorder=5,
                solid_capstyle="round")

    fig.canvas.draw()

    ylabel_box = Text.get_window_extent(ax.yaxis.label)
    assert ylabel_box.y0 >= ax_rect[1] and ylabel_box.y1 <= ax_rect[3], \
        "ylabel extends beyond axes vertical range"

    final_boxes = {bid: text_box_rect(label_texts[bid])
                   for bid in label_order}
    point_px_final = {}
    for _, row in df.iterrows():
        px, py = ax.transData.transform(
            (float(row["x_jit"]), float(row["rank_cost_5y"])))
        point_px_final[row["bank_id"]] = (float(px), float(py))

    def final_leader(bid):
        px, py = point_px_final[bid]
        qx, qy = closest_point_on_rect(px, py, final_boxes[bid])
        return (px, py, qx, qy)

    viol = {"a": 0, "b": 0, "c": 0, "d": 0, "e": 0}
    for i in range(len(label_order)):
        for j in range(i + 1, len(label_order)):
            bi, bj = label_order[i], label_order[j]
            if rects_overlap(expand_rect(final_boxes[bi], 6),
                             expand_rect(final_boxes[bj], 6)):
                viol["a"] += 1
    for bid in label_order:
        rect = final_boxes[bid]
        leader = final_leader(bid)
        for (qx, qy) in point_px_final.values():
            if point_rect_dist(qx, qy, rect) < marker_radius_px + 4:
                viol["b"] += 1
        if (rect[0] < ax_rect[0] + 8 or rect[2] > ax_rect[2] - 8
                or rect[1] < ax_rect[1] + 8 or rect[3] > ax_rect[3] - 8):
            viol["d"] += 1
        for other in label_order:
            if other == bid:
                continue
            if seg_rect_intersect(leader, final_boxes[other]):
                viol["c"] += 1
        for qbid, (qx, qy) in point_px_final.items():
            if qbid == bid:
                continue
            if seg_point_dist(qx, qy, leader) < marker_radius_px + 2:
                viol["c"] += 1
        for fr in fixed_rects:
            if rects_overlap(rect, fr):
                viol["e"] += 1
            if seg_rect_intersect(leader, fr):
                viol["e"] += 1
    print("chart1 violations a={0} b={1} c={2} d={3} e={4}".format(
        viol["a"], viol["b"], viol["c"], viol["d"], viol["e"]))
    assert viol == {"a": 0, "b": 0, "c": 0, "d": 0, "e": 0}, viol
    assert_all_texts_inside(fig)

    centers_data = {}
    for bid in label_order:
        r = final_boxes[bid]
        xd, yd = inv.transform(((r[0] + r[2]) / 2.0, (r[1] + r[3]) / 2.0))
        centers_data[bid] = (float(xd), float(yd))

    path = OUT / "mortgage_surface_vs_real.png"
    fig.savefig(path, dpi=240, facecolor="white")
    plt.close(fig)
    check_png(path)
    info1 = {"violations": viol, "centers_data": centers_data}
    return df, label_ids, info1


# ============================================================
# Chart 2: breakeven heatmaps (2 banks x 2 refund assumptions)
# ============================================================
def em_width(s):
    total = 0.0
    for ch in s:
        if unicodedata.east_asian_width(ch) in ("W", "F"):
            total += 1.0
        else:
            total += 0.5
    return total


def format_man(yen):
    man = float(yen) / 10000.0
    if man >= 10:
        return str(int(math.floor(man + 0.5)))
    s = f"{man:.1f}"
    return s[:-2] if s.endswith(".0") else s


def format_man_1dec(yen):
    """Upfront yen -> man-yen string with exactly one decimal (half-up)."""
    man = (Decimal(str(float(yen))) / Decimal(10000)).quantize(
        Decimal("0.1"), rounding=ROUND_HALF_UP)
    return format(man, ".1f")


def segments_of(sub):
    """Winner segments along exit_year for one (bank, refund, D=0) slice."""
    g = sub.sort_values("exit_year")
    segs = []
    cur, start, prev = None, None, None
    for _, r in g.iterrows():
        if r["winner"] != cur:
            if cur is not None:
                segs.append((cur, int(start), int(prev)))
            cur, start = r["winner"], int(r["exit_year"])
        prev = int(r["exit_year"])
    if cur is not None:
        segs.append((cur, int(start), int(prev)))
    return segs


def make_chart2():
    tw = pd.read_csv(OUT / "threeway_breakeven.csv")
    banks = ["fukuoka", "kansaimirai"]
    df = tw[tw["bank_id"].isin(banks)].copy()
    df.to_csv(OUT / "chart2_data.csv", index=False)

    winner_color = {"fee_pct": BLUE, "guarantee_upfront": GREEN,
                    "guarantee_rate_addon": ORANGE}
    method_name = {"fee_pct": "手数料型", "guarantee_upfront": "一括型",
                   "guarantee_rate_addon": "上乗せ型"}

    fig = plt.figure(figsize=(16, 9), dpi=240)
    fig.patch.set_facecolor("white")

    # panel positions: [left, bottom, width, height]
    col_x = [0.075, 0.562]
    col_w = 0.415
    row_top = [0.752, 0.442]   # top edge of top / bottom panel rows
    panel_h = 0.232
    row_y = [row_top[0] - panel_h, row_top[1] - panel_h]
    panel_w_in = col_w * 16.0

    fig.text(0.055, 0.948, "何年で売るかで「一番安い方式」が入れ替わる",
             ha="left", va="center", fontsize=34, fontweight="bold", color="#222222")
    fig.text(0.055, 0.902,
             "同じ銀行の3方式を比較 / 借入5,000万円・35年返済・変動金利",
             ha="left", va="center", fontsize=19, color="#333333")
    fig.text(0.055, 0.862,
             "縦に見ても色はほぼ変わらない = 金利上昇より「何年住むか」が決め手",
             ha="left", va="center", fontsize=19, color="#333333")

    col_titles = ["保証料の返戻なし", "保証料が残高に比例して戻る仮定"]
    col_title_texts = []
    for c in range(2):
        col_title_texts.append(fig.text(
            col_x[c] + col_w / 2.0, 0.812, col_titles[c],
            ha="center", va="center", fontsize=20, fontweight="bold",
            color="#222222"))

    switch_info = {}
    all_texts = []
    axes_by_panel = {}
    heading_by_bank = {}
    band_records = []

    for ri, bank in enumerate(banks):
        for ci, refund in enumerate(["none", "prorata"]):
            ax = fig.add_axes([col_x[ci], row_y[ri], col_w, panel_h])
            axes_by_panel[(bank, refund)] = ax
            ax.set_facecolor("white")
            sub = df[(df["bank_id"] == bank) & (df["refund"] == refund)]
            for _, r in sub.iterrows():
                yidx = int(round(float(r["rate_rise_pct"]) * 4))
                margin = float(r["margin_yen"])
                alpha = 0.40 + 0.60 * min(margin, 300000.0) / 300000.0
                ax.add_patch(Rectangle(
                    (int(r["exit_year"]) - 0.5, yidx - 0.5), 1, 1,
                    facecolor=winner_color[r["winner"]], alpha=alpha,
                    edgecolor="white", linewidth=1.2))
            ax.set_xlim(0.5, 35.5)
            ax.set_ylim(-0.5, 8.5)
            ax.set_xticks([1, 5, 10, 15, 20, 25, 30, 35])
            ax.tick_params(labelsize=12.5)
            ax.set_yticks([0, 2, 4, 6, 8])
            ax.set_yticklabels(["据え置き", "+0.5%", "+1.0%", "+1.5%", "+2.0%"])
            for spine in ax.spines.values():
                spine.set_color("#555555")
                spine.set_linewidth(1.2)

            # Heading once per bank row (left panel only), left-aligned at
            # the left panel's left edge, spanning both panels in one line.
            # Rates from *_surface_rate_pct (3 dp), amounts from
            # *_upfront_yen / 10000 rounded to 1 dp.
            if ci == 0:
                first = sub.iloc[0]
                bname = str(first["bank_name"])
                cond = ("手数料型: 金利{0:.3f}% + 手数料等{1}万円 / "
                        "保証料一括型: {2:.3f}% + 保証料等{3}万円 / "
                        "金利上乗せ型: {4:.3f}% + {5}万円").format(
                    float(first["fee_surface_rate_pct"]),
                    format_man_1dec(first["fee_upfront_yen"]),
                    float(first["gu_surface_rate_pct"]),
                    format_man_1dec(first["gu_upfront_yen"]),
                    float(first["addon_surface_rate_pct"]),
                    format_man_1dec(first["addon_upfront_yen"]))
                cond_y = row_top[ri] + 0.020
                bank_t = fig.text(col_x[0], cond_y, bname, ha="left",
                                  va="center", fontsize=17,
                                  fontweight="bold", color="#222222")
                cond_t = fig.text(col_x[0] + 0.02, cond_y, cond, ha="left",
                                  va="center", fontsize=15, color="#222222")
                heading_by_bank[bank] = {
                    "row": ri, "y": cond_y, "bank_text": bank_t,
                    "cond_text": cond_t, "bank_name": bname, "cond": cond}
                all_texts.extend([bank_t, cond_t])

            # Band labels on the rate_rise_pct==0 slice: one 2-line label
            # per winner band [a, b], centred horizontally on the band and
            # vertically on the panel centre (+1.0% row, y=4). Line 1 is the
            # method name (21pt bold), line 2 the year range (16pt bold).
            sub0 = sub[sub["rate_rise_pct"] == 0.0]
            segs = segments_of(sub0)
            switch_info[(bank, refund)] = segs
            stroke = [pe.withStroke(linewidth=4, foreground="#222222")]
            pt_to_px = float(fig.dpi) / 72.0
            px_per_data_y = panel_h * 2160.0 / 9.0
            gap_pt = 4.0
            dy1 = (1.2 * 16 / 2.0 + gap_pt + 1.2 * 21 / 2.0) * pt_to_px \
                / px_per_data_y
            dy2 = (1.2 * 21 / 2.0 + gap_pt + 1.2 * 16 / 2.0) * pt_to_px \
                / px_per_data_y
            for (win, a, b) in segs:
                if a == 1:
                    range_str = "1~{0}年目".format(b)
                elif b == 35:
                    range_str = "{0}年目以降".format(a)
                else:
                    range_str = "{0}~{1}年目".format(a, b)
                x_mid = (a + b) / 2.0
                t1 = ax.text(x_mid, 4.0 + dy1, method_name[win],
                             ha="center", va="center", fontsize=21,
                             fontweight="bold", color="white",
                             path_effects=stroke, zorder=5)
                t2 = ax.text(x_mid, 4.0 - dy2, range_str,
                             ha="center", va="center", fontsize=16,
                             fontweight="bold", color="white",
                             path_effects=stroke, zorder=5)
                all_texts.extend([t1, t2])
                band_records.append({
                    "bank": bank, "refund": refund, "winner": win,
                    "method": method_name[win], "a": a, "b": b,
                    "range": range_str, "fs1": 21, "fs2": 16,
                    "drawn": True, "texts": (t1, t2), "ax": ax})

    fig.text(0.5, 0.142, "何年目に売却・完済するか（年）",
             ha="center", va="center", fontsize=19, color="#222222")
    fig.text(0.011, 0.48, "金利の上昇幅",
             ha="center", va="center", fontsize=19, rotation=90, color="#222222")

    legend_handles = [
        Patch(facecolor=BLUE, edgecolor="white", label="手数料型"),
        Patch(facecolor=GREEN, edgecolor="white", label="保証料一括型"),
        Patch(facecolor=ORANGE, edgecolor="white", label="金利上乗せ型"),
        Patch(facecolor="#BBBBBB", alpha=0.5, edgecolor="white",
              label="色が淡い = 2位との差が小さい"),
    ]
    fig.legend(handles=legend_handles, loc="lower center", bbox_to_anchor=(0.5, 0.050),
               ncol=4, fontsize=19, frameon=True, framealpha=0.95,
               edgecolor="#999999", handlelength=1.6, columnspacing=1.2)

    t = fig.text(0.01, 0.012, SOURCE, ha="left", va="bottom",
                 fontsize=SOURCE_FONTSIZE, color="#777777")
    all_texts.append(t)

    fig.canvas.draw()

    # --- headings: set the condition text just after the bank name ---
    fig_w_px = float(fig.bbox.x1 - fig.bbox.x0)
    gap_px = 3 * 0.5 * 17 * float(fig.dpi) / 72.0  # three spaces at 17pt
    for bank, hinfo in heading_by_bank.items():
        bb = Text.get_window_extent(hinfo["bank_text"])
        cond_x = (float(bb.x1) + gap_px - float(fig.bbox.x0)) / fig_w_px
        hinfo["cond_text"].set_position((float(cond_x), hinfo["y"]))
    fig.canvas.draw()

    col_title_rects = [text_box_rect(t) for t in col_title_texts]
    top_xtick_rects = []
    for refund_top in ["none", "prorata"]:
        ax_top = axes_by_panel[(banks[0], refund_top)]
        for lbl in ax_top.get_xticklabels():
            top_xtick_rects.append(text_box_rect(lbl))

    headings_info = {}
    for bank, hinfo in heading_by_bank.items():
        brect = text_box_rect(hinfo["bank_text"])
        crect = text_box_rect(hinfo["cond_text"])
        heading_rect = (min(brect[0], crect[0]), min(brect[1], crect[1]),
                        max(brect[2], crect[2]), max(brect[3], crect[3]))
        right_ax = axes_by_panel[(bank, "prorata")]
        right_edge_px = float(right_ax.bbox.x1)
        heading_right_px = float(crect[2])
        headings_info[bank] = {
            "heading_right_px": heading_right_px,
            "right_panel_right_px": right_edge_px}
        print("chart2 heading {0}: right={1:.1f} panel_right={2:.1f}".format(
            bank, heading_right_px, right_edge_px))
        assert heading_right_px <= right_edge_px + 1, \
            "chart2 heading exceeds right panel"
        for tr in col_title_rects:
            assert not rects_overlap(heading_rect, tr), \
                "chart2 heading overlaps column title"
        if hinfo["row"] > 0:
            for tr in top_xtick_rects:
                assert not rects_overlap(heading_rect, tr), \
                    "chart2 heading overlaps upper panel tick labels"

    # --- band labels: shrink font by 1pt steps until the label fits ---
    for rec in band_records:
        ax = rec["ax"]
        t1, t2 = rec["texts"]
        band_x0_px, _ = ax.transData.transform((rec["a"] - 0.5, 0.0))
        band_x1_px, _ = ax.transData.transform((rec["b"] + 0.5, 0.0))
        band_w_px = float(band_x1_px - band_x0_px)
        fs1, fs2 = rec["fs1"], rec["fs2"]

        def label_widths(tt1=t1, tt2=t2):
            b1 = Text.get_window_extent(tt1)
            b2 = Text.get_window_extent(tt2)
            return float(b1.x1 - b1.x0), float(b2.x1 - b2.x0)

        w1, w2 = label_widths()
        while max(w1, w2) > band_w_px and (fs1 > 14 or fs2 > 12):
            if fs1 > 14:
                fs1 -= 1
            if fs2 > 12:
                fs2 -= 1
            t1.set_fontsize(fs1)
            t2.set_fontsize(fs2)
            fig.canvas.draw()
            w1, w2 = label_widths()
        rec["fs1"], rec["fs2"] = fs1, fs2
        if max(w1, w2) > band_w_px:
            t1.remove()
            t2.remove()
            rec["drawn"] = False

    # centre each 2-line label vertically on the +1.0% row (data y=4)
    for rec in band_records:
        if not rec["drawn"]:
            continue
        ax = rec["ax"]
        t1, t2 = rec["texts"]
        r1 = text_box_rect(t1)
        r2 = text_box_rect(t2)
        union_cy = (min(r1[1], r2[1]) + max(r1[3], r2[3])) / 2.0
        inv = ax.transData.inverted()
        union_y_data = float(inv.transform((0.0, union_cy))[1])
        dy = 4.0 - union_y_data
        for tt in (t1, t2):
            x_pos, y_pos = tt.get_position()
            tt.set_position((float(x_pos), float(y_pos + dy)))
    fig.canvas.draw()

    # assert band label boxes: inside panel, inside band x-range, disjoint
    panel_boxes = {}
    for rec in band_records:
        if not rec["drawn"]:
            continue
        ax = rec["ax"]
        t1, t2 = rec["texts"]
        r1 = text_box_rect(t1)
        r2 = text_box_rect(t2)
        union = (min(r1[0], r2[0]), min(r1[1], r2[1]),
                 max(r1[2], r2[2]), max(r1[3], r2[3]))
        ax_rect_c2 = (float(ax.bbox.x0), float(ax.bbox.y0),
                      float(ax.bbox.x1), float(ax.bbox.y1))
        assert union[0] >= ax_rect_c2[0] - 1 and union[2] <= ax_rect_c2[2] + 1 \
            and union[1] >= ax_rect_c2[1] - 1 and union[3] <= ax_rect_c2[3] + 1, \
            "chart2 band label outside panel"
        band_x0_px, _ = ax.transData.transform((rec["a"] - 0.5, 0.0))
        band_x1_px, _ = ax.transData.transform((rec["b"] + 0.5, 0.0))
        assert union[0] >= float(band_x0_px) - 1 \
            and union[2] <= float(band_x1_px) + 1, \
            "chart2 band label outside band x-range"
        panel_boxes.setdefault((rec["bank"], rec["refund"]), []).append(union)
    for key, boxes in panel_boxes.items():
        for i in range(len(boxes)):
            for j in range(i + 1, len(boxes)):
                assert not rects_overlap(boxes[i], boxes[j]), \
                    "chart2 band labels overlap in panel %s" % (key,)

    assert_all_texts_inside(fig)

    path = OUT / "mortgage_breakeven_heatmap.png"
    fig.savefig(path, dpi=240, facecolor="white")
    plt.close(fig)
    check_png(path)
    band_labels_info = [{
        "bank": r["bank"], "refund": r["refund"], "winner": r["winner"],
        "method": r["method"], "a": r["a"], "b": r["b"],
        "range": r["range"], "fs1": r["fs1"], "fs2": r["fs2"],
        "drawn": r["drawn"]} for r in band_records]
    info2 = {"switch_info": switch_info, "band_labels": band_labels_info,
             "headings": headings_info}
    return info2


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    df1, label_ids, info1 = make_chart1()
    info2 = make_chart2()

    viol = info1["violations"]
    centers = info1["centers_data"]
    label_order = ["daishihokuetsu", "chuorokin", "ashikaga", "kansaimirai",
                   "mizuho", "mufg", "fukuoka", "paypay", "aujibun", "rakuten"]

    lines = []
    lines.append("chart1 violations: a={0} b={1} c={2} d={3} e={4}".format(
        viol["a"], viol["b"], viol["c"], viol["d"], viol["e"]))
    lines.append("chart1 label centers (x=rank_rate, y=rank_cost_5y):")
    for bid in label_order:
        xd, yd = centers[bid]
        lines.append("{0} {1:.1f} {2:.1f}".format(bid, xd, yd))
    lines.append("chart2 headings:")
    for bank in ["fukuoka", "kansaimirai"]:
        h = info2["headings"][bank]
        lines.append("{0} heading_right_px={1:.1f} "
                     "right_panel_right_px={2:.1f}".format(
                         bank, h["heading_right_px"],
                         h["right_panel_right_px"]))
    lines.append("chart2 band labels:")
    for rec in info2["band_labels"]:
        lines.append("{0} {1} {2} {3} {4} fs={5}/{6} drawn={7}".format(
            rec["bank"], rec["refund"], rec["winner"], rec["method"],
            rec["range"], rec["fs1"], rec["fs2"], rec["drawn"]))
    (OUT / "charts2.done").write_text("\n".join(lines) + "\n", encoding="utf-8")

    print("chart1 violations a={0} b={1} c={2} d={3} e={4}".format(
        viol["a"], viol["b"], viol["c"], viol["d"], viol["e"]))
    for bid in label_order:
        xd, yd = centers[bid]
        print("chart1 center {0} {1:.1f} {2:.1f}".format(bid, xd, yd))
    for bank in ["fukuoka", "kansaimirai"]:
        h = info2["headings"][bank]
        print("chart2 heading {0} right={1:.1f} panel={2:.1f}".format(
            bank, h["heading_right_px"], h["right_panel_right_px"]))
    for rec in info2["band_labels"]:
        print("chart2 band {0} {1} {2} {3}-{4} fs={5}/{6}".format(
            rec["bank"], rec["refund"], rec["winner"], rec["a"], rec["b"],
            rec["fs1"], rec["fs2"]))
    print("size chart1/chart2: 3840x2160")


if __name__ == "__main__":
    main()
