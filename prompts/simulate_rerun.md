# タスク: バックテストの再実行（task id = `{{ID}}`）

カレントディレクトリはリポジトリのルート。今日は {{TODAY}}。標準出力は ASCII のみ。
`scripts/simulate.py` は作成済み（仕様は `prompts/simulate.md`）。一次資料の再確認で `data/review_overrides.csv`（12 行）と `data/review_exclusions.csv`（9 行）が更新されたので、次を行う。

## 触ってよいもの
- 変更してよいのは `scripts/simulate.py` と、それが作る `data/plans_normalized.csv`・`data/plans_excluded.csv`・`data/danshin_normalized.csv`・`output/` 配下だけ。`data/verified/`・`data/review_*.csv`・`raw/`・`pdfs/`・`*.lean`・`scripts/*.ps1` は変更禁止。数値の補完・推測は禁止。

## やること
1. `scripts/simulate.py` を最小限修正する（コストモデル・シナリオ格子・既存の列は変えない）:
   - `output/sim_summary.json` の `n_banks` を「採用プラン（`plans_normalized.csv`）が 1 つ以上ある銀行数」に直し、`n_banks_input`（`data/verified` のファイル数）、`n_banks_variable`（変動金利の採用プランがある銀行数）、`n_plans_variable`、`n_overrides_applied`（上書きを適用したプラン数）を追加する。
   - `output/sim_summary.json` に `baseline_bank_rank_shift` を追加する: 基準ファミリー（`rate_rise_pct = 0, danshin = none, tax_credit = off, refund = none`）・`loan_yen = 50,000,000`・`term_years = 35`・母集団 `variable` で、銀行ごとに `surface_rate_pct` が最も低い 1 プラン（同率なら `exit_year = 10` の総コストが低い方）を代表にし、`exit_year` ∈ {5, 10, 15, 20, 35} のそれぞれについて代表プランどうしの `rank_rate`（表面金利順位）と `rank_cost`（実質コスト順位）を付け直した表（`bank_id, bank_name, plan_id, surface_rate_pct, rank_rate, cost_5y_yen, rank_cost_5y, cost_10y_yen, rank_cost_10y, cost_15y_yen, rank_cost_15y, cost_20y_yen, rank_cost_20y, cost_35y_yen, rank_cost_35y`）。同じ表を `output/baseline_bank_ranks.csv` にも保存する。
   - 完了ファイル名は `output/{{ID}}.done` にする（中身は従来どおり終了時刻と行数サマリ）。
2. `python scripts/simulate.py` を実行して全出力を作り直す（自己テストが通ること）。
3. 実行後に次を確認し、違っていたら原因を直して再実行する:
   - `data/plans_normalized.csv` で `kansaimirai#0` の `upfront_fee_yen` が 55000、`kansaimirai#6` が 88000、`saitamaresona#0` が 55000 で、`overrides_applied` に `upfront_fee_yen` が入っている。
   - `data/plans_excluded.csv` に `shiga#6`・`shiga#7`・`chuorokin#2` があり、reason が `data/review_exclusions.csv` の文面と同じ。
4. 最後に、`n_banks`・`n_banks_variable`・`n_plans`・`n_scenarios`・`n_plan_evaluations`・母集団ごとの top1 mismatch 率と逆転ペア総数・`breakeven_pairs.csv` の pattern 別件数を 12 行以内（ASCII）で報告する。
