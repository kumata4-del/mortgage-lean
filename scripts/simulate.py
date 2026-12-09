#!/usr/bin/env python3
"""Mortgage scenario simulation. ASCII stdout only; files are UTF-8."""

from __future__ import annotations

import csv
import gzip
import json
import math
from bisect import bisect_right, insort
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
VERIFIED = DATA / "verified"
OUTPUT = ROOT / "output"

LOANS = [30_000_000, 40_000_000, 50_000_000, 60_000_000, 80_000_000, 100_000_000]
TERMS = [20, 25, 30, 35]
RATE_RISES = [0.0, 0.5, 1.0, 1.5, 2.0]
DANSHINS = ["none", "cancer100"]
TAX_CREDITS = ["off", "on"]
REFUNDS = ["none", "prorata"]
ALLOWED_RATE_TYPES = {"variable", "fixed_10y", "fixed_full"}
REQUIRED_FIELD = {
    "fee_pct": "upfront_fee_pct",
    "fee_fixed_yen": "upfront_fee_yen",
    "guarantee_upfront": "guarantee_upfront_yen_per_million_35y",
    "guarantee_rate_addon": "guarantee_rate_addon_pct",
    "no_fee": None,
}
FEE_FIELDS = [
    "upfront_fee_pct",
    "upfront_fee_yen",
    "guarantee_upfront_yen_per_million_35y",
    "guarantee_rate_addon_pct",
]
TAX_CAP = 45_000_000.0
TODO_PREFIX = "-- TODO: \u8981\u4e00\u6b21\u8cc7\u6599\u78ba\u8a8d: "


def simulate_monthly_unit(surface_pct, is_variable, term_years, rate_rise_pct):
    """Per-1-yen monthly schedule facing a rate path adding delta_t."""
    n = 12 * int(term_years)
    balances = np.empty(n + 1, dtype=np.float64)
    cum_interest = np.empty(n + 1, dtype=np.float64)
    payments = np.empty(n, dtype=np.float64)
    balances[0] = 1.0
    cum_interest[0] = 0.0
    balance = 1.0
    cum = 0.0
    payment = 0.0
    prev_delta = None
    for t in range(1, n + 1):
        if is_variable:
            year = (t - 1) // 12 + 1
            if year == 1:
                factor = 0.0
            elif year == 2:
                factor = 0.25
            elif year == 3:
                factor = 0.5
            elif year == 4:
                factor = 0.75
            else:
                factor = 1.0
            delta = factor * float(rate_rise_pct)
        else:
            delta = 0.0
        r = (float(surface_pct) + delta) / 100.0 / 12.0
        if payment == 0.0 or delta != prev_delta:
            m = n - (t - 1)
            if r == 0.0:
                payment = balance / m if m else 0.0
            else:
                q = (1.0 + r) ** m
                payment = balance * r * q / (q - 1.0)
            prev_delta = delta
        interest = balance * r
        cum += interest
        balance = balance * (1.0 + r) - payment
        balances[t] = balance
        cum_interest[t] = cum
        payments[t - 1] = payment
    return balances, cum_interest, payments


def refund_ratios(balances, n):
    starts = balances[:n]
    total = float(np.sum(starts))
    ratios = np.zeros(n + 1, dtype=np.float64)
    if total == 0.0:
        return ratios
    suffix = np.cumsum(starts[::-1])[::-1]
    ratios[:n] = suffix / total
    ratios[n] = 0.0
    return ratios


def analyze_diff(diff):
    diff = np.asarray(diff, dtype=np.float64)
    signs = np.sign(diff)
    if len(diff) > 1:
        n_changes = int(np.sum(signs[1:] != signs[:-1]))
    else:
        n_changes = 0
    neg = diff < 0.0
    any_neg = bool(np.any(neg))
    if any_neg:
        first = int(np.argmax(neg))
        breakeven = first + 1
    else:
        first = None
        breakeven = None
    if bool(np.all(neg)):
        pattern = "a_always"
    elif not any_neg:
        pattern = "b_always"
    elif (not bool(neg[0])) and bool(np.all(neg[first:])):
        pattern = "b_then_a"
    else:
        pattern = "other"
    max_idx = int(np.argmax(diff)) if len(diff) else 0
    return {
        "breakeven_month": breakeven,
        "n_sign_changes": n_changes,
        "pattern": pattern,
        "max_b_advantage_yen": float(diff[max_idx]) if len(diff) else 0.0,
        "max_b_advantage_month": max_idx + 1 if len(diff) else 0,
        "cost_diff_at_maturity_yen": float(diff[-1]) if len(diff) else 0.0,
    }


def simple_cost_at(P, term_years, k, surface_pct, fee_pct):
    balances, cum_interest, _ = simulate_monthly_unit(surface_pct, False, term_years, 0.0)
    return P * fee_pct / 100.0 + cum_interest[k] * P


def run_self_tests():
    # Constant rate: final balance and interest identity.
    for surface, term in [(1.734, 35), (2.5, 20)]:
        P = 50_000_000.0
        n = 12 * term
        balances, cum_interest, payments = simulate_monthly_unit(surface, False, term, 0.0)
        assert abs(float(balances[-1]) * P) < 1.0
        assert abs(float(cum_interest[-1]) * P - (n * float(payments[0]) * P - P)) < 1.0

    # Lean-checked crossover: 1.734% + 2.2% fee vs 1.934% + 0 fee, P=50m, 35y.
    P = 50_000_000.0
    term = 35
    n = 12 * term
    _, cum_a, _ = simulate_monthly_unit(1.734, False, term, 0.0)
    _, cum_b, _ = simulate_monthly_unit(1.934, False, term, 0.0)

    def cost_a(k):
        return 0.022 * P + float(cum_a[k]) * P

    def cost_b(k):
        return float(cum_b[k]) * P

    assert cost_b(120) < cost_a(120)
    assert cost_a(180) < cost_b(180)

    # Prorata refund endpoints.
    balances, _, _ = simulate_monthly_unit(1.5, True, 35, 1.0)
    ratios = refund_ratios(balances, 420)
    assert abs(float(ratios[0]) - 1.0) < 1e-12
    assert float(ratios[420]) == 0.0

    # Breakeven-pair self-check on the same two plans (prepay fee 0).
    diff = np.array([cost_a(k) - cost_b(k) for k in range(1, n + 1)], dtype=np.float64)
    info = analyze_diff(diff)
    assert info["pattern"] == "b_then_a", info
    assert info["breakeven_month"] is not None and 121 <= info["breakeven_month"] <= 180, info
    print("self-tests passed")


def parse_override_value(text):
    if text is None or str(text).strip() == "":
        return None
    s = str(text).strip()
    try:
        if any(ch in s for ch in (".", "e", "E")):
            return float(s)
        return int(s)
    except ValueError:
        return float(s)


def danshin_category(name):
    name = str(name)
    if "がん" in name and "100" in name:
        return "cancer100"
    if "がん" in name and "50" in name:
        return "cancer50"
    if "一般" in name:
        return "general"
    return "other"


def rank_min(values):
    uniq, inv, counts = np.unique(values, return_inverse=True, return_counts=True)
    starts = np.cumsum(counts) - counts
    ranks = starts[np.asarray(inv).reshape(-1)] + 1
    return ranks.astype(np.int64), counts


def count_reversal_pairs(surfaces, costs):
    m = len(surfaces)
    if m < 2:
        return 0
    order = np.argsort(surfaces, kind="mergesort")
    sorted_s = surfaces[order]
    sorted_c = [float(x) for x in costs[order]]
    prev_costs = []
    total = 0
    i = 0
    while i < m:
        j = i + 1
        si = sorted_s[i]
        while j < m and sorted_s[j] == si:
            j += 1
        for t in range(i, j):
            idx = bisect_right(prev_costs, sorted_c[t] + 1000.0)
            total += len(prev_costs) - idx
        for t in range(i, j):
            insort(prev_costs, sorted_c[t])
        i = j
    return int(total)


def pearson(x, y):
    x = np.asarray(x, dtype=np.float64)
    y = np.asarray(y, dtype=np.float64)
    if len(x) < 2:
        return float("nan")
    xc = x - float(np.mean(x))
    yc = y - float(np.mean(y))
    denom = math.sqrt(float(np.dot(xc, xc)) * float(np.dot(yc, yc)))
    if denom == 0.0:
        return float("nan")
    return float(np.dot(xc, yc) / denom)


def population_stats(surfaces, costs, plan_ids, n_reversal):
    m = len(surfaces)
    if m == 0:
        return {
            "rank_rate": np.empty(0, dtype=np.int64),
            "rank_cost": np.empty(0, dtype=np.int64),
            "n_pairs": 0,
            "n_reversal_pairs": 0,
            "top_rate_plan_id": "",
            "top_cost_plan_id": "",
            "top1_mismatch": False,
            "cost_rank_of_top_rate_plan": 0,
            "spearman": float("nan"),
        }
    rank_rate, surf_counts = rank_min(surfaces)
    rank_cost, _ = rank_min(costs)
    n_pairs = m * (m - 1) // 2 - int(sum(int(c) * (int(c) - 1) // 2 for c in surf_counts))

    surf_min = float(np.min(surfaces))
    cand = np.flatnonzero(surfaces == surf_min)
    if len(cand) == 1:
        top_rate_idx = int(cand[0])
    else:
        top_rate_idx = int(min((int(i) for i in cand), key=lambda i: (float(costs[i]), str(plan_ids[i]))))

    cost_min = float(np.min(costs))
    candc = np.flatnonzero(costs == cost_min)
    if len(candc) == 1:
        top_cost_idx = int(candc[0])
    else:
        top_cost_idx = int(min((int(i) for i in candc), key=lambda i: str(plan_ids[i])))

    top_rate_id = str(plan_ids[top_rate_idx])
    top_cost_id = str(plan_ids[top_cost_idx])
    return {
        "rank_rate": rank_rate,
        "rank_cost": rank_cost,
        "n_pairs": int(n_pairs),
        "n_reversal_pairs": int(n_reversal),
        "top_rate_plan_id": top_rate_id,
        "top_cost_plan_id": top_cost_id,
        "top1_mismatch": bool(top_rate_id != top_cost_id),
        "cost_rank_of_top_rate_plan": int(rank_cost[top_rate_idx]),
        "spearman": pearson(rank_rate, rank_cost),
    }


def fmt_num(value):
    if value is None:
        return ""
    if isinstance(value, float) and math.isnan(value):
        return ""
    return value


def main():
    run_self_tests()

    # ----- load review files -----
    exclusions = {}
    excl_path = DATA / "review_exclusions.csv"
    if excl_path.exists():
        with excl_path.open(encoding="utf-8", newline="") as f:
            for row in csv.DictReader(f):
                pid = (row.get("plan_id") or "").strip()
                if pid:
                    exclusions[pid] = row.get("reason") or ""

    overrides = []
    ovr_path = DATA / "review_overrides.csv"
    if ovr_path.exists():
        with ovr_path.open(encoding="utf-8", newline="") as f:
            for row in csv.DictReader(f):
                if not (row.get("plan_id") or "").strip():
                    continue
                overrides.append(row)

    bank_files = sorted(VERIFIED.glob("*.json"), key=lambda p: p.name)
    n_banks_input = len(bank_files)
    n_banks = 0
    danshin_rows = []
    normalized_rows = []
    excluded_rows = []
    plans = []

    for bank_path in bank_files:
        with bank_path.open(encoding="utf-8") as f:
            bank = json.load(f)
        bank_id = str(bank.get("bank_id") or bank_path.stem)
        bank_name = str(bank.get("bank_name") or "")
        rate_month = bank.get("rate_month")
        rate_month_confirmed = rate_month == "2026-12"

        # Danshin normalization.
        cancer_values = []
        for item in bank.get("danshin") or []:
            name = str(item.get("name") or "")
            addon = item.get("addon_pct")
            cat = danshin_category(name)
            danshin_rows.append([bank_id, name, fmt_num(addon), cat])
            if cat == "cancer100" and addon is not None:
                cancer_values.append(float(addon))
        danshin_cancer100_pct = min(cancer_values) if cancer_values else None

        raw_plans = bank.get("plans") or []
        # Deep-copy the mutable plan dicts before overrides.
        plans_after = [dict(p) for p in raw_plans]
        bank_full_prepay = bank.get("full_prepay_fee_yen")

        # Overrides: plan fields, plus bank-wide full_prepay_fee_yen.
        overrides_by_plan = defaultdict(list)  # plan index -> field names in file order
        for row in overrides:
            opid = str(row.get("plan_id") or "")
            field = str(row.get("field") or "").strip()
            value = parse_override_value(row.get("value"))
            if "#" not in opid:
                continue
            obank, oidx_text = opid.split("#", 1)
            if field == "full_prepay_fee_yen":
                if obank == bank_id:
                    bank_full_prepay = value
                    for pi in range(len(plans_after)):
                        overrides_by_plan[pi].append(field)
                continue
            if obank != bank_id:
                continue
            try:
                oi = int(oidx_text)
            except ValueError:
                continue
            if 0 <= oi < len(plans_after) and field in FEE_FIELDS + ["rate_pct"]:
                plans_after[oi][field] = value
                overrides_by_plan[oi].append(field)

        for idx, plan in enumerate(plans_after):
            plan_id = f"{bank_id}#{idx}"
            plan_label = str(plan.get("plan_label") or "")
            rate_type = str(plan.get("rate_type") or "")
            cost_type = str(plan.get("cost_type") or "")

            def exclude(reason):
                excluded_rows.append([plan_id, bank_name, plan_label, reason])

            if plan_id in exclusions:
                exclude(exclusions[plan_id])
                continue
            if rate_type not in ALLOWED_RATE_TYPES:
                exclude(TODO_PREFIX + f"rate_type '{rate_type}' is not variable/fixed_10y/fixed_full (plan {plan_id})")
                continue

            eff_rate = plan.get("rate_pct")
            eff_addon = plan.get("guarantee_rate_addon_pct")
            derived_note = ""

            # Exception (a): all-in rate on a verified zero-upfront plan.
            if (
                cost_type == "guarantee_rate_addon"
                and eff_addon is None
                and eff_rate is not None
                and plan.get("upfront_fee_yen") == 0
            ):
                eff_addon = 0
                derived_note = "rate_pct is all-in (zero-upfront plan)"
            # Exception (b): base rate from the sole same-bank/same-rate-type guarantee_upfront plan.
            elif (
                cost_type == "guarantee_rate_addon"
                and eff_rate is None
                and eff_addon is not None
            ):
                candidates = []
                for cj, cp in enumerate(plans_after):
                    if (
                        cp.get("cost_type") == "guarantee_upfront"
                        and cp.get("rate_type") == rate_type
                        and cp.get("rate_pct") is not None
                    ):
                        candidates.append((f"{bank_id}#{cj}", cp.get("rate_pct")))
                if len(candidates) == 1:
                    eff_rate = candidates[0][1]
                    derived_note = f"rate_pct taken from {candidates[0][0]} (same bank guarantee_upfront plan)"

            if eff_rate is None:
                exclude(TODO_PREFIX + f"rate_pct is null (plan {plan_id})")
                continue
            if cost_type not in REQUIRED_FIELD:
                exclude(TODO_PREFIX + f"unknown cost_type '{cost_type}' (plan {plan_id})")
                continue
            req_field = REQUIRED_FIELD[cost_type]
            if req_field is not None:
                req_value = eff_addon if req_field == "guarantee_rate_addon_pct" else plan.get(req_field)
                if req_value is None:
                    exclude(TODO_PREFIX + f"{req_field} is null for cost_type {cost_type} (plan {plan_id})")
                    continue

            eff_values = {}
            assumed_zero = []
            for field in FEE_FIELDS:
                if field == "guarantee_rate_addon_pct":
                    value = eff_addon
                else:
                    value = plan.get(field)
                if value is None:
                    assumed_zero.append(field)
                    value = 0
                eff_values[field] = value

            full_prepay_eff = bank_full_prepay
            if full_prepay_eff is None:
                assumed_zero.append("full_prepay_fee_yen")
                full_prepay_eff = 0

            rate_pct_f = float(eff_rate)
            addon_f = float(eff_values["guarantee_rate_addon_pct"])
            surface = round(rate_pct_f + addon_f, 10)

            applied = []
            for fld in overrides_by_plan.get(idx, []):
                if fld not in applied:
                    applied.append(fld)

            normalized_rows.append(
                [
                    plan_id,
                    bank_id,
                    bank_name,
                    plan_label,
                    rate_type,
                    cost_type,
                    rate_pct_f,
                    float(eff_values["upfront_fee_pct"]),
                    float(eff_values["upfront_fee_yen"]),
                    float(eff_values["guarantee_upfront_yen_per_million_35y"]),
                    addon_f,
                    float(full_prepay_eff),
                    rate_month_confirmed,
                    fmt_num(float(danshin_cancer100_pct) if danshin_cancer100_pct is not None else None),
                    ";".join(assumed_zero),
                    derived_note,
                    surface,
                    ";".join(applied),
                ]
            )
            plans.append(
                {
                    "plan_id": plan_id,
                    "bank_id": bank_id,
                    "bank_name": bank_name,
                    "plan_label": plan_label,
                    "rate_type": rate_type,
                    "cost_type": cost_type,
                    "rate_pct": rate_pct_f,
                    "upfront_fee_pct": float(eff_values["upfront_fee_pct"]),
                    "upfront_fee_yen": float(eff_values["upfront_fee_yen"]),
                    "guarantee_upfront_yen_per_million_35y": float(
                        eff_values["guarantee_upfront_yen_per_million_35y"]
                    ),
                    "guarantee_rate_addon_pct": addon_f,
                    "full_prepay_fee_yen": float(full_prepay_eff),
                    "surface_rate_pct": float(surface),
                    "danshin_cancer100_pct": (
                        float(danshin_cancer100_pct) if danshin_cancer100_pct is not None else None
                    ),
                }
            )

    OUTPUT.mkdir(parents=True, exist_ok=True)

    with (DATA / "plans_normalized.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(
            [
                "plan_id", "bank_id", "bank_name", "plan_label", "rate_type", "cost_type",
                "rate_pct", "upfront_fee_pct", "upfront_fee_yen",
                "guarantee_upfront_yen_per_million_35y", "guarantee_rate_addon_pct",
                "full_prepay_fee_yen", "rate_month_confirmed", "danshin_cancer100_pct",
                "assumed_zero_fields", "derived_note", "surface_rate_pct", "overrides_applied",
            ]
        )
        w.writerows(normalized_rows)

    with (DATA / "plans_excluded.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(["plan_id", "bank_name", "plan_label", "reason"])
        w.writerows(excluded_rows)

    with (DATA / "danshin_normalized.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(["bank_id", "name", "addon_pct", "category"])
        w.writerows(danshin_rows)

    n_plans = len(plans)
    n_excluded = len(excluded_rows)

    # ----- plan arrays -----
    surfaces_np = np.array([p["surface_rate_pct"] for p in plans], dtype=np.float64)
    fee_pct_np = np.array([p["upfront_fee_pct"] for p in plans], dtype=np.float64)
    fee_yen_np = np.array([p["upfront_fee_yen"] for p in plans], dtype=np.float64)
    guar_per_np = np.array([p["guarantee_upfront_yen_per_million_35y"] for p in plans], dtype=np.float64)
    full_prepay_np = np.array([p["full_prepay_fee_yen"] for p in plans], dtype=np.float64)
    is_var_np = np.array([p["rate_type"] == "variable" for p in plans], dtype=bool)
    is_fixed10_np = np.array([p["rate_type"] == "fixed_10y" for p in plans], dtype=bool)
    guar_pos_np = guar_per_np > 0.0
    has_cancer_np = np.array([p["danshin_cancer100_pct"] is not None for p in plans], dtype=bool)
    cancer_np = np.array(
        [p["danshin_cancer100_pct"] if p["danshin_cancer100_pct"] is not None else 0.0 for p in plans],
        dtype=np.float64,
    )
    plan_ids = [p["plan_id"] for p in plans]

    upfront_by_loan = {}
    lump_by_loan = {}
    for P in LOANS:
        lump = guar_per_np * (P / 1_000_000.0)
        lump_by_loan[P] = lump
        upfront_by_loan[P] = fee_pct_np * (P / 100.0) + fee_yen_np + lump

    sim_cache = {}

    def get_sim(eff_surface, is_variable, term_years, d_eff):
        key = (round(float(eff_surface), 10), bool(is_variable), int(term_years), round(float(d_eff), 10))
        hit = sim_cache.get(key)
        if hit is not None:
            return hit
        n = 12 * int(term_years)
        balances, cum_interest, _payments = simulate_monthly_unit(
            key[0], key[1], int(term_years), key[3]
        )
        ratios = refund_ratios(balances, n)
        year_end = np.zeros(14, dtype=np.float64)
        for y in range(14):
            if 12 * y <= n:
                year_end[y] = balances[12 * y]
        hit = (cum_interest, ratios, year_end)
        sim_cache[key] = hit
        return hit

    part_cache = {}

    def participating_idx(term_years, exit_year, danshin):
        key = (int(term_years), bool(exit_year > 10), danshin)
        hit = part_cache.get(key)
        if hit is not None:
            return hit
        mask = np.ones(n_plans, dtype=bool)
        if term_years != 35:
            mask &= ~guar_pos_np
        if exit_year > 10:
            mask &= ~is_fixed10_np
        if danshin == "cancer100":
            mask &= has_cancer_np
        idx = np.flatnonzero(mask)
        part_cache[key] = idx
        return idx

    # Variable-population ordered pairs (surfaceA < surfaceB).
    var_positions = np.flatnonzero(is_var_np)
    n_var = len(var_positions)
    var_index_of_planpos = np.full(n_plans, -1, dtype=np.int64)
    for vi, pp in enumerate(var_positions):
        var_index_of_planpos[int(pp)] = vi
    pair_a_var = []
    pair_b_var = []
    for i in range(n_var):
        si = float(surfaces_np[var_positions[i]])
        for j in range(n_var):
            if i == j:
                continue
            if si < float(surfaces_np[var_positions[j]]):
                pair_a_var.append(i)
                pair_b_var.append(j)
    pair_a_var = np.array(pair_a_var, dtype=np.int64)
    pair_b_var = np.array(pair_b_var, dtype=np.int64)
    pair_a_pos = var_positions[pair_a_var] if len(pair_a_var) else np.empty(0, dtype=np.int64)
    pair_b_pos = var_positions[pair_b_var] if len(pair_b_var) else np.empty(0, dtype=np.int64)
    n_pairs_var_global = len(pair_a_var)

    agg_n_both = np.zeros(n_pairs_var_global, dtype=np.int64)
    agg_n_rev = np.zeros(n_pairs_var_global, dtype=np.int64)
    agg_sum_rev = np.zeros(n_pairs_var_global, dtype=np.float64)
    agg_max_diff = np.full(n_pairs_var_global, -np.inf, dtype=np.float64)
    agg_max_sid = np.zeros(n_pairs_var_global, dtype=np.int64)

    pop_acc = {
        "all": {"mismatch": 0, "rev_total": 0, "spearman_sum": 0.0, "spearman_n": 0},
        "variable": {"mismatch": 0, "rev_total": 0, "spearman_sum": 0.0, "spearman_n": 0},
    }
    baseline_worst = []
    reversal_case_rows = []  # (sort keys..., row list)

    n_plan_evaluations = 0
    n_scenario_rows = 0

    plan_costs_path = OUTPUT / "sim_plan_costs.csv.gz"
    scenarios_path = OUTPUT / "sim_scenarios.csv"

    scenario_id = 0
    with gzip.open(plan_costs_path, "wt", encoding="utf-8", newline="", compresslevel=6) as pc_f, \
            scenarios_path.open("w", encoding="utf-8", newline="") as sc_f:
        pcw = csv.writer(pc_f)
        scw = csv.writer(sc_f)
        pcw.writerow(
            [
                "scenario_id", "loan_yen", "term_years", "exit_year", "rate_rise_pct",
                "danshin", "tax_credit", "refund", "plan_id", "bank_id", "rate_type",
                "cost_type", "rate_pct", "surface_rate_pct", "danshin_addon_pct",
                "upfront_yen", "interest_yen", "prepay_fee_yen", "refund_yen",
                "tax_credit_yen", "total_cost_yen", "rank_rate", "rank_cost",
            ]
        )
        scw.writerow(
            [
                "scenario_id", "loan_yen", "term_years", "exit_year", "rate_rise_pct",
                "danshin", "tax_credit", "refund", "population", "n_plans", "n_pairs",
                "n_reversal_pairs", "top_rate_plan_id", "top_cost_plan_id",
                "top1_mismatch", "cost_rank_of_top_rate_plan", "spearman",
            ]
        )

        for P in LOANS:
            upfront_all_plans = upfront_by_loan[P]
            lump_all_plans = lump_by_loan[P]
            for term in TERMS:
                n = 12 * term
                for exit_year in range(5, term + 1):
                    k = 12 * exit_year
                    for D in RATE_RISES:
                        for danshin in DANSHINS:
                            idx = participating_idx(term, exit_year, danshin)
                            m = len(idx)
                            if danshin == "cancer100":
                                danshin_addon_all = cancer_np[idx]
                            else:
                                danshin_addon_all = np.zeros(m, dtype=np.float64)
                            eff_surfaces = np.round(surfaces_np[idx] + danshin_addon_all, 10)
                            is_var_sub = is_var_np[idx]
                            upfront_sub = upfront_all_plans[idx]
                            lump_sub = lump_all_plans[idx]
                            prepay_sub = np.where(k < n, full_prepay_np[idx], 0.0)

                            interest_sub = np.empty(m, dtype=np.float64)
                            refund_sub = np.zeros(m, dtype=np.float64)
                            year_rows = []
                            tax_on = False  # set per tax scenario below; placeholder replaced in loop
                            # Interest/refund sims do not depend on tax_credit/refund modes
                            # beyond the refund toggle, so compute inside tax/refund loop
                            # through a small per-combo cache keyed by scenario inputs.
                            sims_by_plan = []
                            for pos in range(m):
                                plan_pos = int(idx[pos])
                                d_eff = D if bool(is_var_np[plan_pos]) else 0.0
                                sim = get_sim(float(eff_surfaces[pos]), bool(is_var_np[plan_pos]), term, d_eff)
                                sims_by_plan.append(sim)
                                interest_sub[pos] = float(sim[0][k]) * P
                                year_rows.append(sim[2])

                            idx_list = idx.tolist()
                            surfaces_sub_list = surfaces_np[idx].tolist()
                            upfront_list = upfront_sub.tolist()
                            interest_list = interest_sub.tolist()
                            prepay_list = prepay_sub.tolist()
                            lump_list = lump_sub.tolist()
                            addon_list = danshin_addon_all.tolist()
                            is_var_list = is_var_sub.tolist()

                            if year_rows:
                                year_end_mat = np.vstack(year_rows)
                            else:
                                year_end_mat = np.empty((0, 14), dtype=np.float64)

                            for tax_credit in TAX_CREDITS:
                                if tax_credit == "on" and m:
                                    tax_sub = np.zeros(m, dtype=np.float64)
                                    for y in range(1, 14):
                                        if 12 * y < k:
                                            tax_sub += 0.007 * np.minimum(year_end_mat[:, y] * P, TAX_CAP)
                                else:
                                    tax_sub = np.zeros(m, dtype=np.float64)
                                tax_list = tax_sub.tolist()
                                for refund_mode in REFUNDS:
                                    scenario_id += 1
                                    if refund_mode == "prorata":
                                        refund_sub = np.array(
                                            [lump_list[pos] * float(sims_by_plan[pos][1][k]) for pos in range(m)],
                                            dtype=np.float64,
                                        )
                                    else:
                                        refund_sub = np.zeros(m, dtype=np.float64)
                                    refund_list = refund_sub.tolist()
                                    total_sub = upfront_sub + interest_sub + prepay_sub - refund_sub - tax_sub

                                    surfaces_sub = surfaces_np[idx]
                                    plan_ids_sub = [plan_ids[int(pp)] for pp in idx_list]
                                    n_rev_all = count_reversal_pairs(surfaces_sub, total_sub)
                                    stats_all = population_stats(
                                        surfaces_sub, total_sub, plan_ids_sub, n_rev_all
                                    )

                                    # Variable population.
                                    var_pos_in_all = np.flatnonzero(is_var_sub)
                                    var_planpos_sub = idx[var_pos_in_all]
                                    costs_var = total_sub[var_pos_in_all]
                                    surfaces_var = surfaces_sub[var_pos_in_all]
                                    ids_var = [plan_ids_sub[int(v)] for v in var_pos_in_all]

                                    # Global variable-pair aggregates.
                                    if n_pairs_var_global:
                                        var_global_sub = var_index_of_planpos[var_planpos_sub]
                                        mask_var_global = np.zeros(n_var, dtype=bool)
                                        mask_var_global[var_global_sub] = True
                                        cost_var_global = np.full(n_var, np.nan, dtype=np.float64)
                                        cost_var_global[var_global_sub] = costs_var
                                        pair_both = mask_var_global[pair_a_var] & mask_var_global[pair_b_var]
                                        with np.errstate(invalid="ignore"):
                                            pair_diff = (
                                                cost_var_global[pair_a_var]
                                                - cost_var_global[pair_b_var]
                                            )
                                        is_rev = pair_both & (pair_diff > 1000.0)
                                        n_rev_var = int(np.sum(is_rev))
                                        agg_n_both += pair_both.astype(np.int64)
                                        agg_n_rev += is_rev.astype(np.int64)
                                        agg_sum_rev += np.where(is_rev, pair_diff, 0.0)
                                        improve = pair_both & (pair_diff > agg_max_diff)
                                        if np.any(improve):
                                            agg_max_diff[improve] = pair_diff[improve]
                                            agg_max_sid[improve] = scenario_id
                                    else:
                                        is_rev = np.empty(0, dtype=bool)
                                        pair_diff = np.empty(0, dtype=np.float64)
                                        n_rev_var = 0

                                    stats_var = population_stats(
                                        surfaces_var, costs_var, ids_var, n_rev_var
                                    )

                                    is_baseline = (
                                        D == 0.0
                                        and danshin == "none"
                                        and tax_credit == "off"
                                        and refund_mode == "none"
                                    )

                                    for pop_name, stats in (("all", stats_all), ("variable", stats_var)):
                                        scw.writerow(
                                            [
                                                scenario_id, P, term, exit_year, D, danshin,
                                                tax_credit, refund_mode, pop_name, m if pop_name == "all" else len(ids_var),
                                                stats["n_pairs"], stats["n_reversal_pairs"],
                                                stats["top_rate_plan_id"], stats["top_cost_plan_id"],
                                                stats["top1_mismatch"],
                                                stats["cost_rank_of_top_rate_plan"],
                                                fmt_num(stats["spearman"]),
                                            ]
                                        )
                                        n_scenario_rows += 1
                                        acc = pop_acc[pop_name]
                                        if stats["top1_mismatch"]:
                                            acc["mismatch"] += 1
                                        acc["rev_total"] += int(stats["n_reversal_pairs"])
                                        if not math.isnan(stats["spearman"]):
                                            acc["spearman_sum"] += float(stats["spearman"])
                                            acc["spearman_n"] += 1

                                    if is_baseline:
                                        baseline_worst.append(
                                            {
                                                "scenario_id": scenario_id,
                                                "loan_yen": P,
                                                "term_years": term,
                                                "exit_year": exit_year,
                                                "rate_rise_pct": D,
                                                "danshin": danshin,
                                                "tax_credit": tax_credit,
                                                "refund": refund_mode,
                                                "population": "variable",
                                                "top_rate_plan_id": stats_var["top_rate_plan_id"],
                                                "top_cost_plan_id": stats_var["top_cost_plan_id"],
                                                "cost_rank_of_top_rate_plan": stats_var[
                                                    "cost_rank_of_top_rate_plan"
                                                ],
                                            }
                                        )
                                        if n_pairs_var_global and np.any(is_rev):
                                            pos_map = {int(pp): pos for pos, pp in enumerate(idx_list)}
                                            total_list = total_sub.tolist()
                                            for pair_idx in np.flatnonzero(is_rev).tolist():
                                                a_pos_global = int(pair_a_pos[pair_idx])
                                                b_pos_global = int(pair_b_pos[pair_idx])
                                                a_all = pos_map[a_pos_global]
                                                b_all = pos_map[b_pos_global]
                                                pa = plans[a_pos_global]
                                                pb = plans[b_pos_global]
                                                c_diff = float(pair_diff[pair_idx])
                                                row = [
                                                    P, term, exit_year,
                                                    pa["plan_id"], pa["bank_name"], pa["plan_label"],
                                                    pa["cost_type"], pa["rate_pct"], pa["surface_rate_pct"],
                                                    upfront_list[a_all], prepay_list[a_all],
                                                    interest_list[a_all], total_list[a_all],
                                                    pb["plan_id"], pb["bank_name"], pb["plan_label"],
                                                    pb["cost_type"], pb["rate_pct"], pb["surface_rate_pct"],
                                                    upfront_list[b_all], prepay_list[b_all],
                                                    interest_list[b_all], total_list[b_all],
                                                    c_diff,
                                                ]
                                                reversal_case_rows.append((c_diff, P, term, exit_year, pa["plan_id"], pb["plan_id"], row))

                                    # sim_plan_costs rows (population all).
                                    rank_rate_list = stats_all["rank_rate"].tolist()
                                    rank_cost_list = stats_all["rank_cost"].tolist()
                                    total_list = total_sub.tolist()
                                    for pos in range(m):
                                        plan_pos = idx_list[pos]
                                        pp = plans[plan_pos]
                                        pcw.writerow(
                                            [
                                                scenario_id, P, term, exit_year, D, danshin,
                                                tax_credit, refund_mode, pp["plan_id"], pp["bank_id"],
                                                pp["rate_type"], pp["cost_type"], pp["rate_pct"],
                                                pp["surface_rate_pct"], addon_list[pos],
                                                upfront_list[pos], interest_list[pos], prepay_list[pos],
                                                refund_list[pos], tax_list[pos], total_list[pos],
                                                rank_rate_list[pos], rank_cost_list[pos],
                                            ]
                                        )
                                        n_plan_evaluations += 1

    n_scenarios = scenario_id

    # ----- reversal_cases.csv -----
    reversal_case_rows.sort(key=lambda x: (-x[0], x[1], x[2], x[3], x[4], x[5]))
    with (OUTPUT / "reversal_cases.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(
            [
                "loan_yen", "term_years", "exit_year",
                "a_plan_id", "a_bank_name", "a_plan_label", "a_cost_type", "a_rate_pct",
                "a_surface_rate_pct", "a_upfront_yen", "a_prepay_fee_yen", "a_interest_yen",
                "a_total_cost_yen",
                "b_plan_id", "b_bank_name", "b_plan_label", "b_cost_type", "b_rate_pct",
                "b_surface_rate_pct", "b_upfront_yen", "b_prepay_fee_yen", "b_interest_yen",
                "b_total_cost_yen", "cost_diff_yen",
            ]
        )
        for _cd, _P, _t, _e, _a, _b, row in reversal_case_rows:
            w.writerow(row)
    n_reversal_cases = len(reversal_case_rows)

    # ----- reversal_pairs_summary.csv -----
    summary_rows = []
    for pi in range(n_pairs_var_global):
        if int(agg_n_rev[pi]) <= 0:
            continue
        a_pos_global = int(pair_a_pos[pi])
        b_pos_global = int(pair_b_pos[pi])
        pa = plans[a_pos_global]
        pb = plans[b_pos_global]
        n_both = int(agg_n_both[pi])
        n_rev = int(agg_n_rev[pi])
        summary_rows.append(
            [
                pa["plan_id"], pa["bank_name"], pa["plan_label"], pa["surface_rate_pct"],
                pb["plan_id"], pb["bank_name"], pb["plan_label"], pb["surface_rate_pct"],
                n_both, n_rev, (n_rev / n_both if n_both else 0.0),
                float(agg_max_diff[pi]), int(agg_max_sid[pi]),
                (float(agg_sum_rev[pi]) / n_rev if n_rev else 0.0),
            ]
        )
    summary_rows.sort(key=lambda r: (-int(r[9]), str(r[0]), str(r[4])))
    with (OUTPUT / "reversal_pairs_summary.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(
            [
                "a_plan_id", "a_bank_name", "a_plan_label", "a_surface_rate_pct",
                "b_plan_id", "b_bank_name", "b_plan_label", "b_surface_rate_pct",
                "n_scenarios_both", "n_reversal", "share_reversal", "max_cost_diff_yen",
                "max_scenario_id", "mean_cost_diff_when_reversed_yen",
            ]
        )
        w.writerows(summary_rows)
    n_summary_rows = len(summary_rows)

    # ----- threeway_breakeven.csv -----
    P3 = 50_000_000
    term3 = 35
    n3 = 12 * term3
    by_bank_var = defaultdict(list)
    for p in plans:
        if p["rate_type"] == "variable":
            by_bank_var[p["bank_id"]].append(p)

    threeway_rows = 0
    with (OUTPUT / "threeway_breakeven.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(
            [
                "bank_id", "bank_name", "refund", "rate_rise_pct", "exit_year",
                "cost_fee_yen", "cost_guarantee_upfront_yen", "cost_rate_addon_yen",
                "winner", "margin_yen",
                "fee_plan_id", "fee_surface_rate_pct", "fee_upfront_yen",
                "gu_plan_id", "gu_surface_rate_pct", "gu_upfront_yen",
                "addon_plan_id", "addon_surface_rate_pct", "addon_upfront_yen",
            ]
        )
        for bank_id in sorted(by_bank_var.keys()):
            bank_plans = by_bank_var[bank_id]
            chosen = {}
            ok = True
            for cost_type, key_name in [
                ("fee_pct", "fee_pct"),
                ("guarantee_upfront", "guarantee_upfront"),
                ("guarantee_rate_addon", "guarantee_rate_addon"),
            ]:
                cand = [p for p in bank_plans if p["cost_type"] == cost_type]
                if not cand:
                    ok = False
                    break
                cand.sort(key=lambda p: (float(p["surface_rate_pct"]), str(p["plan_id"])))
                chosen[key_name] = cand[0]
            if not ok:
                continue
            bank_name = chosen["fee_pct"]["bank_name"]

            def upfront_of(p, P=P3):
                return (
                    float(p["upfront_fee_pct"]) * P / 100.0
                    + float(p["upfront_fee_yen"])
                    + float(p["guarantee_upfront_yen_per_million_35y"]) * (P / 1_000_000.0)
                )

            ups = {k: upfront_of(v) for k, v in chosen.items()}

            for refund_mode in REFUNDS:
                for di in range(9):
                    D3 = di * 0.25
                    sims = {}
                    for key_name, p in chosen.items():
                        sims[key_name] = get_sim(float(p["surface_rate_pct"]), True, term3, D3)
                    for exit_year in range(1, 36):
                        k = 12 * exit_year
                        costs = {}
                        for key_name, p in chosen.items():
                            sim = sims[key_name]
                            interest = float(sim[0][k]) * P3
                            prepay = float(p["full_prepay_fee_yen"]) if k < n3 else 0.0
                            refund_amt = 0.0
                            if refund_mode == "prorata":
                                lump = float(p["guarantee_upfront_yen_per_million_35y"]) * (P3 / 1_000_000.0)
                                refund_amt = lump * float(sim[1][k])
                            costs[key_name] = ups[key_name] + interest + prepay - refund_amt
                        ordered = sorted(
                            [
                                ("fee_pct", costs["fee_pct"]),
                                ("guarantee_upfront", costs["guarantee_upfront"]),
                                ("guarantee_rate_addon", costs["guarantee_rate_addon"]),
                            ],
                            key=lambda x: x[1],
                        )
                        winner = ordered[0][0]
                        margin = float(ordered[1][1] - ordered[0][1])
                        w.writerow(
                            [
                                bank_id, bank_name, refund_mode, D3, exit_year,
                                costs["fee_pct"], costs["guarantee_upfront"], costs["guarantee_rate_addon"],
                                winner, margin,
                                chosen["fee_pct"]["plan_id"], chosen["fee_pct"]["surface_rate_pct"], ups["fee_pct"],
                                chosen["guarantee_upfront"]["plan_id"],
                                chosen["guarantee_upfront"]["surface_rate_pct"], ups["guarantee_upfront"],
                                chosen["guarantee_rate_addon"]["plan_id"],
                                chosen["guarantee_rate_addon"]["surface_rate_pct"], ups["guarantee_rate_addon"],
                            ]
                        )
                        threeway_rows += 1

    # ----- breakeven_pairs.csv -----
    pattern_counts = Counter({k: 0 for k in ("a_always", "b_then_a", "b_always", "other")})
    pattern_counts_sub = Counter({k: 0 for k in ("a_always", "b_then_a", "b_always", "other")})
    breakeven_rows = 0
    var_plan_list = [p for p in plans if p["rate_type"] == "variable"]
    var_plan_positions_list = [i for i, p in enumerate(plans) if p["rate_type"] == "variable"]

    with (OUTPUT / "breakeven_pairs.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(
            [
                "loan_yen", "term_years", "rate_rise_pct", "a_plan_id", "b_plan_id",
                "a_surface_rate_pct", "b_surface_rate_pct", "a_upfront_yen", "b_upfront_yen",
                "a_prepay_fee_yen", "b_prepay_fee_yen", "breakeven_month", "n_sign_changes",
                "pattern", "max_b_advantage_yen", "max_b_advantage_month",
                "cost_diff_at_maturity_yen",
            ]
        )
        for P in LOANS:
            for term in TERMS:
                n = 12 * term
                months = np.arange(1, n + 1)
                prepay_mask = (months < n).astype(np.float64)
                # Variable plans participating at this term (danshin none).
                sub_positions = []
                sub_plans = []
                for pp, p in zip(var_plan_positions_list, var_plan_list):
                    if term != 35 and float(p["guarantee_upfront_yen_per_million_35y"]) > 0.0:
                        continue
                    sub_positions.append(pp)
                    sub_plans.append(p)
                m_sub = len(sub_plans)
                if m_sub < 2:
                    continue
                sub_surfaces = np.array([p["surface_rate_pct"] for p in sub_plans], dtype=np.float64)
                sub_upfront = upfront_by_loan[P][np.array(sub_positions, dtype=np.int64)]
                sub_prepay = np.array([p["full_prepay_fee_yen"] for p in sub_plans], dtype=np.float64)

                pa_list = []
                pb_list = []
                for i in range(m_sub):
                    for j in range(m_sub):
                        if sub_surfaces[i] < sub_surfaces[j]:
                            pa_list.append(i)
                            pb_list.append(j)
                if not pa_list:
                    continue
                pa_arr = np.array(pa_list, dtype=np.int64)
                pb_arr = np.array(pb_list, dtype=np.int64)

                for D in RATE_RISES:
                    cum_mat = np.vstack(
                        [
                            get_sim(float(sub_surfaces[i]), True, term, D)[0][1:]
                            for i in range(m_sub)
                        ]
                    )
                    cost_mat = (
                        sub_upfront[:, None]
                        + cum_mat * P
                        + sub_prepay[:, None] * prepay_mask[None, :]
                    )
                    diff = cost_mat[pa_arr] - cost_mat[pb_arr]
                    neg = diff < 0.0
                    any_neg = np.any(neg, axis=1)
                    all_neg = np.all(neg, axis=1)
                    first_neg = np.argmax(neg, axis=1)
                    suffix_all = np.logical_and.accumulate(neg[:, ::-1], axis=1)[:, ::-1]
                    suffix_at_first = suffix_all[np.arange(len(pa_arr)), first_neg]
                    signs = np.sign(diff)
                    if n > 1:
                        n_changes_arr = np.sum(signs[:, 1:] != signs[:, :-1], axis=1)
                    else:
                        n_changes_arr = np.zeros(len(pa_arr), dtype=np.int64)
                    max_adv_arr = np.max(diff, axis=1)
                    max_month_arr = np.argmax(diff, axis=1) + 1
                    maturity_arr = diff[:, -1]
                    not_neg_first = ~neg[:, 0]

                    is_subset = P == 50_000_000 and term == 35 and D == 0.0
                    for pi in range(len(pa_arr)):
                        ai = int(pa_arr[pi])
                        bi = int(pb_arr[pi])
                        if bool(all_neg[pi]):
                            pattern = "a_always"
                        elif not bool(any_neg[pi]):
                            pattern = "b_always"
                        elif bool(not_neg_first[pi]) and bool(suffix_at_first[pi]):
                            pattern = "b_then_a"
                        else:
                            pattern = "other"
                        pattern_counts[pattern] += 1
                        if is_subset:
                            pattern_counts_sub[pattern] += 1
                        breakeven_month = int(first_neg[pi]) + 1 if bool(any_neg[pi]) else ""
                        pa = sub_plans[ai]
                        pb = sub_plans[bi]
                        w.writerow(
                            [
                                P, term, D, pa["plan_id"], pb["plan_id"],
                                pa["surface_rate_pct"], pb["surface_rate_pct"],
                                float(sub_upfront[ai]), float(sub_upfront[bi]),
                                float(sub_prepay[ai]), float(sub_prepay[bi]),
                                breakeven_month, int(n_changes_arr[pi]), pattern,
                                float(max_adv_arr[pi]), int(max_month_arr[pi]),
                                float(maturity_arr[pi]),
                            ]
                        )
                        breakeven_rows += 1

    # ----- bank / plan counts for summary -----
    n_banks = len({p["bank_id"] for p in plans})
    n_banks_variable = len({p["bank_id"] for p in plans if p["rate_type"] == "variable"})
    n_plans_variable = sum(1 for p in plans if p["rate_type"] == "variable")
    n_overrides_applied = sum(1 for row in normalized_rows if str(row[17]).strip())

    # ----- baseline_bank_rank_shift -----
    baseline_loan = 50_000_000
    baseline_exits = [5, 10, 15, 20, 35]
    plan_pos_by_id = {p["plan_id"]: i for i, p in enumerate(plans)}

    def baseline_cost(plan, exit_year):
        pos = plan_pos_by_id[plan["plan_id"]]
        upfront = float(upfront_by_loan[baseline_loan][pos])
        sim = get_sim(float(plan["surface_rate_pct"]), True, 35, 0.0)
        interest = float(sim[0][12 * int(exit_year)]) * baseline_loan
        prepay = float(plan["full_prepay_fee_yen"]) if 12 * int(exit_year) < 12 * 35 else 0.0
        return upfront + interest + prepay

    by_bank_var_baseline = defaultdict(list)
    for p in plans:
        if p["rate_type"] == "variable":
            by_bank_var_baseline[p["bank_id"]].append(p)

    baseline_reps = []
    for bank_id in sorted(by_bank_var_baseline.keys()):
        cand = by_bank_var_baseline[bank_id]
        min_surf = min(float(p["surface_rate_pct"]) for p in cand)
        ties = [p for p in cand if float(p["surface_rate_pct"]) == min_surf]
        if len(ties) == 1:
            rep = ties[0]
        else:
            rep = min(ties, key=lambda p: (baseline_cost(p, 10), str(p["plan_id"])))
        baseline_reps.append(rep)

    baseline_bank_rank_shift = []
    if baseline_reps:
        rep_surfaces = np.array(
            [float(p["surface_rate_pct"]) for p in baseline_reps], dtype=np.float64
        )
        rep_rank_rate, _ = rank_min(rep_surfaces)
        rep_costs = {}
        rep_rank_cost = {}
        for ey in baseline_exits:
            costs_arr = np.array(
                [baseline_cost(p, ey) for p in baseline_reps], dtype=np.float64
            )
            rep_costs[ey] = costs_arr
            rc, _ = rank_min(costs_arr)
            rep_rank_cost[ey] = rc
        for i, p in enumerate(baseline_reps):
            baseline_bank_rank_shift.append(
                {
                    "bank_id": p["bank_id"],
                    "bank_name": p["bank_name"],
                    "plan_id": p["plan_id"],
                    "surface_rate_pct": float(p["surface_rate_pct"]),
                    "rank_rate": int(rep_rank_rate[i]),
                    "cost_5y_yen": float(rep_costs[5][i]),
                    "rank_cost_5y": int(rep_rank_cost[5][i]),
                    "cost_10y_yen": float(rep_costs[10][i]),
                    "rank_cost_10y": int(rep_rank_cost[10][i]),
                    "cost_15y_yen": float(rep_costs[15][i]),
                    "rank_cost_15y": int(rep_rank_cost[15][i]),
                    "cost_20y_yen": float(rep_costs[20][i]),
                    "rank_cost_20y": int(rep_rank_cost[20][i]),
                    "cost_35y_yen": float(rep_costs[35][i]),
                    "rank_cost_35y": int(rep_rank_cost[35][i]),
                }
            )
        baseline_bank_rank_shift.sort(
            key=lambda r: (int(r["rank_rate"]), str(r["bank_id"]), str(r["plan_id"]))
        )

    with (OUTPUT / "baseline_bank_ranks.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(
            [
                "bank_id", "bank_name", "plan_id", "surface_rate_pct", "rank_rate",
                "cost_5y_yen", "rank_cost_5y", "cost_10y_yen", "rank_cost_10y",
                "cost_15y_yen", "rank_cost_15y", "cost_20y_yen", "rank_cost_20y",
                "cost_35y_yen", "rank_cost_35y",
            ]
        )
        for r in baseline_bank_rank_shift:
            w.writerow(
                [
                    r["bank_id"], r["bank_name"], r["plan_id"], r["surface_rate_pct"],
                    r["rank_rate"], r["cost_5y_yen"], r["rank_cost_5y"],
                    r["cost_10y_yen"], r["rank_cost_10y"], r["cost_15y_yen"],
                    r["rank_cost_15y"], r["cost_20y_yen"], r["rank_cost_20y"],
                    r["cost_35y_yen"], r["rank_cost_35y"],
                ]
            )

    # ----- sim_summary.json -----
    def pop_summary(name):
        acc = pop_acc[name]
        total = n_scenarios if n_scenarios else 0
        return {
            "share_top1_mismatch": (acc["mismatch"] / total if total else 0.0),
            "total_reversal_pairs": int(acc["rev_total"]),
            "mean_spearman": (acc["spearman_sum"] / acc["spearman_n"] if acc["spearman_n"] else None),
            "n_scenarios": total,
        }

    pop_all = pop_summary("all")
    pop_var = pop_summary("variable")

    var_surfaces_all = surfaces_np[is_var_np] if n_var else np.empty(0, dtype=np.float64)
    if n_var:
        var_min = float(np.min(var_surfaces_all))
        var_max = float(np.max(var_surfaces_all))
        var_median = float(np.median(var_surfaces_all))
        sorted_var = sorted(
            [p for p in plans if p["rate_type"] == "variable"],
            key=lambda p: (float(p["surface_rate_pct"]), str(p["plan_id"])),
        )
        min_plan = next(p for p in sorted_var if float(p["surface_rate_pct"]) == var_min)
        max_candidates = [p for p in sorted_var if float(p["surface_rate_pct"]) == var_max]
        max_plan = max_candidates[0]
        median_plan = sorted_var[len(sorted_var) // 2] if len(sorted_var) % 2 == 1 else sorted_var[len(sorted_var) // 2 - 1]
        median_plan_ids = [p["plan_id"] for p in sorted_var[len(sorted_var) // 2 - 1: len(sorted_var) // 2 + 1]] if len(sorted_var) % 2 == 0 else [median_plan["plan_id"]]
    else:
        var_min = var_max = var_median = None
        min_plan = max_plan = median_plan = None
        median_plan_ids = []

    baseline_sorted = sorted(
        baseline_worst,
        key=lambda d: (-int(d["cost_rank_of_top_rate_plan"]), int(d["scenario_id"])),
    )[:20]

    summary = {
        "n_banks": int(n_banks),
        "n_banks_input": int(n_banks_input),
        "n_banks_variable": int(n_banks_variable),
        "n_plans_variable": int(n_plans_variable),
        "n_overrides_applied": int(n_overrides_applied),
        "n_plans": int(n_plans),
        "n_plans_excluded": int(n_excluded),
        "n_scenarios": int(n_scenarios),
        "n_plan_evaluations": int(n_plan_evaluations),
        "populations": {"all": pop_all, "variable": pop_var},
        "share_top1_mismatch_all": pop_all["share_top1_mismatch"],
        "share_top1_mismatch_variable": pop_var["share_top1_mismatch"],
        "total_reversal_pairs_all": pop_all["total_reversal_pairs"],
        "total_reversal_pairs_variable": pop_var["total_reversal_pairs"],
        "mean_spearman_all": pop_all["mean_spearman"],
        "mean_spearman_variable": pop_var["mean_spearman"],
        "variable_surface_rate_pct": {
            "min": var_min,
            "median": var_median,
            "max": var_max,
            "min_bank_id": min_plan["bank_id"] if min_plan else None,
            "min_bank_name": min_plan["bank_name"] if min_plan else None,
            "min_plan_id": min_plan["plan_id"] if min_plan else None,
            "max_bank_id": max_plan["bank_id"] if max_plan else None,
            "max_bank_name": max_plan["bank_name"] if max_plan else None,
            "max_plan_id": max_plan["plan_id"] if max_plan else None,
            "median_bank_id": median_plan["bank_id"] if median_plan else None,
            "median_bank_name": median_plan["bank_name"] if median_plan else None,
            "median_plan_id": median_plan["plan_id"] if median_plan else None,
            "median_plan_ids": median_plan_ids,
        },
        "breakeven_pattern_counts": {
            "overall": {k: int(pattern_counts.get(k, 0)) for k in ("a_always", "b_then_a", "b_always", "other")},
            "loan_50000000_term_35_rate_rise_0": {
                k: int(pattern_counts_sub.get(k, 0)) for k in ("a_always", "b_then_a", "b_always", "other")
            },
        },
        "baseline_worst_top_rate_cost_rank_top20": baseline_sorted,
        "baseline_bank_rank_shift": baseline_bank_rank_shift,
    }
    with (OUTPUT / "sim_summary.json").open("w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=2)
        f.write("\n")

    finished_at = datetime.now(timezone.utc).astimezone().isoformat()
    done_lines = [
        f"finished_at={finished_at}\n",
        f"n_banks={n_banks}\n",
        f"n_plans={n_plans}\n",
        f"n_plans_excluded={n_excluded}\n",
        f"n_scenarios={n_scenarios}\n",
        f"n_plan_evaluations={n_plan_evaluations}\n",
        f"sim_plan_costs_rows={n_plan_evaluations}\n",
        f"sim_scenarios_rows={n_scenario_rows}\n",
        f"reversal_cases_rows={n_reversal_cases}\n",
        f"threeway_breakeven_rows={threeway_rows}\n",
        f"breakeven_pairs_rows={breakeven_rows}\n",
        f"reversal_pairs_summary_rows={n_summary_rows}\n",
        f"plans_normalized_rows={len(normalized_rows)}\n",
        f"plans_excluded_rows={len(excluded_rows)}\n",
        f"danshin_normalized_rows={len(danshin_rows)}\n",
        f"share_top1_mismatch_all={pop_all['share_top1_mismatch']}\n",
        f"share_top1_mismatch_variable={pop_var['share_top1_mismatch']}\n",
        f"total_reversal_pairs_all={pop_all['total_reversal_pairs']}\n",
        f"total_reversal_pairs_variable={pop_var['total_reversal_pairs']}\n",
    ]
    for done_name in ("simulate.done", "simulate2.done"):
        with (OUTPUT / done_name).open("w", encoding="utf-8", newline="") as f:
            f.writelines(done_lines)

    print(f"n_scenarios={n_scenarios}")
    print(f"n_plan_evaluations={n_plan_evaluations}")
    print(f"share_top1_mismatch_all={pop_all['share_top1_mismatch']:.6f}")
    print(f"share_top1_mismatch_variable={pop_var['share_top1_mismatch']:.6f}")
    print(f"total_reversal_pairs_all={pop_all['total_reversal_pairs']}")
    print(f"total_reversal_pairs_variable={pop_var['total_reversal_pairs']}")
    print(f"reversal_cases_rows={n_reversal_cases}")
    print(f"breakeven_pairs_rows={breakeven_rows}")
    print(f"threeway_breakeven_rows={threeway_rows}")
    print("done")


if __name__ == "__main__":
    main()
