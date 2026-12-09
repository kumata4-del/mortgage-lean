# タスク: 検証済み銀行データによる大量シナリオ・バックテスト（task id = `{{ID}}`）

カレントディレクトリはリポジトリのルート。今日は {{TODAY}}。
あなたの仕事は **Python スクリプト `scripts/simulate.py` を書いて実行し、下記の出力ファイルを作ること**。
使えるライブラリ: Python 3.13 / numpy / pandas（インストール済み）。標準出力は ASCII のみにする（Windows コンソール対策。日本語はファイルにだけ書く。ファイルは UTF-8）。

## 触ってよいもの・いけないもの

- 入力（読み取り専用）: `data/verified/*.json` と `data/review_exclusions.csv`。**これらと `raw/`・`pdfs/`・`*.lean`・`scripts/*.ps1` は変更禁止。**
- 数値を補完・推測しない。入力に無い値（null）はルールに従って「除外」または「0 と仮定（フラグ付き）」にする。
- 作成してよいもの: `scripts/simulate.py`、`data/plans_normalized.csv`、`data/plans_excluded.csv`、`data/danshin_normalized.csv`、`output/` 配下。

## 入力スキーマ（`data/verified/<bank_id>.json`）

```
bank_id, bank_name, rate_month ("2026-12" or null), full_prepay_fee_yen (number|null),
plans: [{plan_label, rate_type, cost_type, rate_pct, upfront_fee_pct, upfront_fee_yen,
         guarantee_upfront_yen_per_million_35y, guarantee_rate_addon_pct, note}],
danshin: [{name, addon_pct}]
```

数値は検証済みの値か null。`rate_pct` は年%（保証料上乗せ・団信上乗せを含まない表面金利）。

## Step 1: 正規化

`data/plans_normalized.csv`（1 行 = 1 プラン）。列:
`plan_id`（= `<bank_id>#<plans配列の添字>`）, `bank_id`, `bank_name`, `plan_label`, `rate_type`, `cost_type`, `rate_pct`,
`upfront_fee_pct`, `upfront_fee_yen`, `guarantee_upfront_yen_per_million_35y`, `guarantee_rate_addon_pct`,
`full_prepay_fee_yen`, `rate_month_confirmed`（bool）, `danshin_cancer100_pct`, `assumed_zero_fields`, `derived_note`

採用ルール（満たさないプランは `data/plans_excluded.csv` に `plan_id, bank_name, plan_label, reason` で出力。reason は `-- TODO: 要一次資料確認: ...` で始める）:

1. `rate_pct` が null → 除外。
2. `cost_type` ごとの必須項目が null → 除外:
   `fee_pct` → `upfront_fee_pct` / `fee_fixed_yen` → `upfront_fee_yen` / `guarantee_upfront` → `guarantee_upfront_yen_per_million_35y` / `guarantee_rate_addon` → `guarantee_rate_addon_pct` / `no_fee` → なし。
3. 必須でない費用項目が null のときは 0 として扱い、その列名を `assumed_zero_fields`（`;` 区切り）に記録する。`full_prepay_fee_yen` が null のときも同様に 0 + 記録。
4. `rate_type` は `variable` / `fixed_10y` / `fixed_full` のみ使う（他は除外、reason に明記）。
5. ルール 1・2 の例外（どちらも「検証済みの値だけからの算術」であり推測ではない。該当したら列 `derived_note` に内容を書く）:
   - **(a) 上乗せ込み金利が掲示されているプラン**: `cost_type == guarantee_rate_addon` で `guarantee_rate_addon_pct` が null、かつ `rate_pct` が非 null、かつ `upfront_fee_yen` が検証済みの 0（初期費用 0 円と明記）の場合 → `rate_pct` を上乗せ込みの適用金利とみなし、上乗せ 0 として採用する（`derived_note = "rate_pct is all-in (zero-upfront plan)"`）。
   - **(b) 基準金利 + 上乗せ幅だけが明記されているプラン**: `cost_type == guarantee_rate_addon` で `rate_pct` が null、かつ `guarantee_rate_addon_pct` が非 null、かつ同じ銀行・同じ `rate_type` に `rate_pct` が非 null の `guarantee_upfront` プランがちょうど 1 つある場合 → その `rate_pct` を基準金利として採用する（`derived_note = "rate_pct taken from <plan_id> (same bank guarantee_upfront plan)"`）。
   - それ以外の null は例外なく除外。
6. **レビュー除外リスト**: `data/review_exclusions.csv`（列 `plan_id, reason`、読み取り専用）に載っている `plan_id` は、他のルールより優先して除外し、その `reason` をそのまま `data/plans_excluded.csv` に書く（費用の帰属が一次資料上あいまいなプランを人手レビューで外したもの）。

団信の正規化 `data/danshin_normalized.csv`（`bank_id, name, addon_pct, category`）:
`category` は name のキーワードで機械的に決める: 「がん」かつ「100」を含む → `cancer100`、「がん」かつ「50」→ `cancer50`、「一般」→ `general`、それ以外 → `other`。
`danshin_cancer100_pct` は、その銀行の `cancer100` のうち addon_pct が非 null で最小のもの（無ければ空欄）。

## Step 2: コストモデル（Lean の形式モデル `Mortgage/MathModel.lean` と一致させること）

記号: 借入額 `P`（円）、返済回数 `n = 12 × 返済年数`、売却・一括返済月 `k = 12 × exit_year`。円未満の端数処理はしない（float64）。

- **適用金利（年%）** `i_t = rate_pct + (cost_type が guarantee_rate_addon なら guarantee_rate_addon_pct) + (団信シナリオの上乗せ) + Δ_t`
  - 金利上昇 `Δ_t` は `rate_type == variable` のプランだけに適用。上昇幅 `D`（%ポイント）に対し、1年目 0、2年目 `D/4`、3年目 `D/2`、4年目 `3D/4`、5年目以降 `D`。
  - `fixed_full` は全期間そのまま。`fixed_10y` は `exit_year ≤ 10` のシナリオにだけ参加させる（固定期間終了後の金利は入力に無いので推測しない）。
- **月利** `r_t = i_t / 100 / 12`。
- **返済**（元利均等・毎月末）: 月 `t`（1 始まり）の利息 = `B_{t-1} × r_t`。返済額は金利が変わるたびに残り回数 `m = n − (t−1)` で再計算: `A_t = B_{t-1} × r_t × (1+r_t)^m / ((1+r_t)^m − 1)`。`B_t = B_{t-1} × (1 + r_t) − A_t`。（5年ルール・125%ルールは無視）
- **借入時費用** `upfront = P × upfront_fee_pct/100 + upfront_fee_yen + (P / 1,000,000) × guarantee_upfront_yen_per_million_35y`。
  `guarantee_upfront` プランは **返済年数 35 年のシナリオにだけ** 参加させる（入力の保証料は 35 年のものなので他の年数に換算しない）。
- **保証料の返戻**（`guarantee_upfront` のみ、シナリオ変数 `refund`）:
  `none` = 返戻なし。`prorata` = 一括前払い保証料 × `(k 以降の残債の合計) / (全期間の残債の合計)`（= `∑_{j≥k} B_j / ∑_{j<n} B_j`、`B_j` は月初残債）。これはモデル上の仮定であり、各保証会社の実際の返戻額ではない。
- **全額繰上返済手数料**: `k < n` のとき `full_prepay_fee_yen` を加算。
- **住宅ローン控除**（シナリオ変数 `tax_credit`）: `on` のとき、`y = 1..13` のうち `12y < k` を満たす各年について `0.007 × min(B_{12y}, L)` を控除（コストから減算）。`L = 45,000,000`（借入限度額の一例。住宅区分で異なる仮定値）。所得税・住民税で全額控除しきれる前提。
- **総コスト** `total_cost = upfront + (k か月目までの利息合計) + 繰上返済手数料 − 返戻 − 控除合計`（元本以外に払った正味の金額）。

## Step 3: シナリオ格子（全組み合わせ）

- 借入額 `P` ∈ {3000万, 4000万, 5000万, 6000万, 8000万, 1億}
- 返済年数 ∈ {20, 25, 30, 35}
- exit_year ∈ {5, 6, …, 返済年数}
- 金利上昇幅 `D` ∈ {0, 0.5, 1.0, 1.5, 2.0}
- 団信 ∈ {`none`（上乗せ 0）, `cancer100`（`danshin_cancer100_pct` が入っている銀行のプランだけ参加）}
- tax_credit ∈ {`off`, `on`}、refund ∈ {`none`, `prorata`}

合計 6 × 94 × 5 × 2 × 2 × 2 = 22,560 シナリオ。利息は `P` に比例するので、(金利パス, 返済年数) ごとに「1円あたり」の月次配列を一度だけ計算して使い回すこと（numpy でベクトル化。全体で数分以内に終わるように）。

各シナリオで参加プランを 2 つの母集団で順位付けする: `all`（全プラン）と `variable`（`rate_type == variable` のみ）。

- **表面金利の順位** `rank_rate`: `rate_pct` の昇順（同率は同順位, method="min"）。
- **実質コストの順位** `rank_cost`: `total_cost` の昇順。
- **逆転ペア**: 同じ母集団内で `rate_pct(A) < rate_pct(B)` なのに `total_cost(A) > total_cost(B) + 1000`（1000 円超の差）となる順序付きペア (A, B)。

## 出力

1. `output/sim_plan_costs.csv.gz`: 全シナリオ × 全参加プラン（母集団 `all` の順位付き）。列:
   `scenario_id, loan_yen, term_years, exit_year, rate_rise_pct, danshin, tax_credit, refund, plan_id, bank_id, rate_type, cost_type, rate_pct, upfront_yen, interest_yen, prepay_fee_yen, refund_yen, tax_credit_yen, total_cost_yen, rank_rate, rank_cost`
2. `output/sim_scenarios.csv`: シナリオ × 母集団ごとに 1 行。列:
   `scenario_id, loan_yen, term_years, exit_year, rate_rise_pct, danshin, tax_credit, refund, population, n_plans, n_pairs, n_reversal_pairs, top_rate_plan_id, top_cost_plan_id, top1_mismatch, cost_rank_of_top_rate_plan, spearman`
   （`n_pairs` は `rate_pct` が異なる順序なしペア数。`top_rate_plan_id` が同率複数のときはその中で総コスト最小のもの）
3. `output/reversal_cases.csv`: **基準ファミリー**（`rate_rise_pct = 0, danshin = none, tax_credit = off, refund = none`、母集団 `variable`）の逆転ペアすべて。列:
   `loan_yen, term_years, exit_year, a_plan_id, a_bank_name, a_plan_label, a_cost_type, a_rate_pct, a_effective_rate_pct, a_upfront_yen, a_prepay_fee_yen, a_interest_yen, a_total_cost_yen, b_plan_id, b_bank_name, b_plan_label, b_cost_type, b_rate_pct, b_effective_rate_pct, b_upfront_yen, b_prepay_fee_yen, b_interest_yen, b_total_cost_yen, cost_diff_yen`
   （A = 表面金利が低いのに高くつく側。`effective_rate_pct` は保証料上乗せ込みの適用金利。`cost_diff_yen = a_total − b_total` の降順）
4. `output/threeway_breakeven.csv`: 変動金利で `fee_pct`・`guarantee_upfront`・`guarantee_rate_addon` の 3 方式すべてが採用済みの銀行ごとに、`P = 5000万`、35 年、`exit_year` = 1..35、`D` ∈ {0, 0.25, …, 2.0}、団信 none、tax_credit off、refund ∈ {none, prorata} の各セルについて:
   `bank_id, bank_name, refund, rate_rise_pct, exit_year, cost_fee_yen, cost_guarantee_upfront_yen, cost_rate_addon_yen, winner, margin_yen`（`winner` ∈ fee_pct / guarantee_upfront / guarantee_rate_addon、`margin_yen` = 2 位との差）。各方式が複数プランあるときは表面金利が最も低いもの。
5. `output/sim_summary.json`: `n_banks`, `n_plans`, `n_plans_excluded`, `n_scenarios`, `n_plan_evaluations`, 母集団ごとの `share_top1_mismatch`（表面金利1位 ≠ 実質コスト1位のシナリオ割合）・`total_reversal_pairs`・`mean_spearman`、変動金利の `rate_pct` の最小値・中央値・最大値とその銀行、`min_variable_rate_pct_all_banks`、および基準ファミリーで「表面金利1位のプランの実質コスト順位」が最も悪いシナリオ上位 20 件。
6. 最後に `output/{{ID}}.done` に終了時刻と行数サマリを書く（これが完了の合図）。

## 自己テスト（`scripts/simulate.py` 内で assert し、失敗したら出力を作らずに止める）

- 金利一定のとき `B_n` の絶対値が 1 円未満、かつ満期までの利息合計 = `n × A − P`（誤差 1 円未満）。
- Lean で証明済みの事実と一致すること（P = 5000万, 35 年, 金利一定, 団信・控除・返戻・繰上手数料なし）:
  - 「年 1.734%・手数料 2.2%」と「年 1.934%・手数料 0」を比べると、**120 か月目**の総コストは後者が安く、**180 か月目**は前者が安い。
- `prorata` の返戻は `k = 0` で保証料全額、`k = n` で 0。

終わったら、シナリオ数・評価数・母集団ごとの top1 mismatch 率・逆転ペア総数・`reversal_cases.csv` の先頭 5 行を 15 行以内（ASCII）で報告する。
