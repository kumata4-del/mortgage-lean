# タスク: X 投稿用グラフ 2 枚の作成（task id = `{{ID}}`）

カレントディレクトリはリポジトリのルート。今日は {{TODAY}}。
**Python スクリプト `scripts/make_charts.py` を書いて実行し、PNG を 2 枚作ること。** matplotlib / numpy / pandas はインストール済み。
標準出力は ASCII のみ（日本語は画像とファイルにだけ書く）。

## 触ってよいもの・いけないもの

- 入力（読み取り専用）: `output/sim_plan_costs.csv.gz`, `output/sim_scenarios.csv`, `output/threeway_breakeven.csv`, `output/sim_summary.json`, `data/plans_normalized.csv`, `data/danshin_normalized.csv`。
- 作成してよいもの: `scripts/make_charts.py`、`output/mortgage_surface_vs_real.png`、`output/mortgage_breakeven_heatmap.png`、`output/chart1_data.csv`、`output/chart2_data.csv`、`output/{{ID}}.done`。それ以外は変更禁止。
- **グラフに載せる数値はすべて入力ファイルから計算する。** 手入力の数値・推測値・ダミーデータは禁止。入力に無いものは描かない。

## 共通仕様

- 16:9、`figsize=(16, 9)`、`dpi=240`（= 3840×2160 px）、背景は白、`bbox_inches` は指定しない（16:9 を崩さない）。
- 日本語フォント: `matplotlib.font_manager` で `Yu Gothic` → `Meiryo` → `BIZ UDGothic` → `Noto Sans JP` の順に探して最初に見つかったものを `rcParams["font.family"]` に設定。`axes.unicode_minus = False`。豆腐（□）が出ないこと。
- スマホの X タイムラインで読める大きさ: タイトル 34pt 以上・太字、軸ラベル／凡例 20pt 以上、データラベル 15pt 以上。文字同士・文字と線が重ならないこと。
- 色は色覚多様性に配慮したパレットを使う: 青 `#0072B2`、橙 `#E69F00`、緑 `#009E73`、朱 `#D55E00`、灰 `#8C8C8C`。赤緑の対比だけに頼らない。
- 右下に小さく出典・前提を入れる（14pt 前後、灰色）:
  `出典: 各行公式サイトの2026年12月適用金利（sources.md）／モデル: 元利均等・円未満端数なし・最優遇金利・審査結果により異なる／Lean4 + Mathlib で逆転定理を検証`
- 銀行名は `data/plans_normalized.csv` の `bank_name` を使う（長い場合は「銀行」を省く等の短縮可。ただし別の銀行と紛れない形にする）。

## 図1: `output/mortgage_surface_vs_real.png` — 表面金利の順位 vs 実質コストの順位（逆転マップ）

対象シナリオ（`output/sim_plan_costs.csv.gz` から抽出）:
`loan_yen = 50,000,000`, `term_years = 35`, `rate_rise_pct = 0`, `tax_credit = on`, `refund = none`、`exit_year` は **10 と 15** の 2 つ。
団信は、`danshin = cancer100` のシナリオに参加している銀行が 15 行以上あれば `cancer100`、無ければ `none` を使う（どちらを使ったかを副題に明記）。

母集団: `rate_type == variable` のプランのうち、**銀行ごとに表面金利（`rate_pct`）が最も低い 1 プラン**（同率なら `exit_year = 10` の総コストが低い方）。

描くもの: 3 列のスロープチャート（バンプチャート）。
- 左列 = 表面金利の順位（1 位が上）。ラベル例「1位 ○○銀行 1.145%」
- 中列 = 10 年で売却・完済したときの実質コスト順位。ラベルは総コスト（万円、整数）
- 右列 = 15 年で売却・完済したときの実質コスト順位。ラベル例「○○銀行 612万円」
- 同じ銀行を線で結ぶ。左列→右列で順位が **3 つ以上悪化** した銀行は朱（太線）、**3 つ以上改善** した銀行は青（太線）、それ以外は灰（細線）。
- タイトル例: 「表面金利ランキングは、実質コストでこう入れ替わる」。副題に条件（借入5,000万円・35年・変動金利・金利据え置き・手数料/保証料/団信/住宅ローン控除込み）と対象行数を書く。
- 行数が多くてラベルが重なる場合は、表面金利の低い順に上位 20 行までに絞ってよい（絞ったことを副題に書く）。

図に使った表を `output/chart1_data.csv` に保存: `bank_id, bank_name, plan_id, plan_label, cost_type, rate_pct, rank_rate, total_cost_10y_yen, rank_cost_10y, total_cost_15y_yen, rank_cost_15y, danshin`。

## 図2: `output/mortgage_breakeven_heatmap.png` — 金利上昇幅 × 売却・完済年の損益分岐ヒートマップ

入力: `output/threeway_breakeven.csv`（3 方式 = 手数料型 `fee_pct` / 保証料一括型 `guarantee_upfront` / 金利上乗せ型 `guarantee_rate_addon` が揃う実在銀行ごとのデータ。借入 5,000万円・35年）。

- `refund = none` を主に使う。銀行が 1 行だけなら 1 枚の大きなヒートマップ、2〜4 行なら 2×2 までの小さなヒートマップを並べる（5 行以上あるときは、表面金利が低い順に 4 行）。
- 横軸 = 売却・完済年（1〜35 年）、縦軸 = 金利上昇幅（0 〜 +2.0%、0.25 刻み、上が +2.0%）。
- セルの色 = 総コストが最も安い方式（3 色: 手数料型 = 青、保証料一括型 = 緑、金利上乗せ型 = 橙）。2 位との差 `margin_yen` が小さいセルほど淡くする（例: 差 0 円で alpha 0.35、差 30 万円以上で alpha 1.0）。
- 方式が切り替わる境界に白い線を引き、金利据え置き（0%）の行の境界年を「◯年目から手数料型が逆転」のように注記する。
- 各パネルの見出しに銀行名と 3 方式の条件（例「手数料型 1.525%+2.2% ／ 一括型 1.575%+保証料 ／ 上乗せ型 1.575%+0.2%」。数値は入力から）。
- タイトル例: 「何年で売るかで、一番得な方式が変わる」。副題に条件を書く。凡例を付ける。
- `refund = prorata`（保証料が残高比例で返戻される仮定）で境界がどう動くかは、各パネル下に 1 行の注記で示す（例「返戻ありの仮定では一括型の勝ち範囲: ◯〜◯年」。データから計算）。

図に使った表を `output/chart2_data.csv` に保存（`threeway_breakeven.csv` のうち描画に使った行）。

## 仕上げ

- 2 枚とも保存後に PIL か matplotlib で読み直し、サイズが 3840×2160 であることを assert する。
- `output/{{ID}}.done` に、各図で使った銀行数・シナリオ・団信の種類・図2の各銀行の境界年（D=0）を書く。
- 最後に、図1で順位が最も悪化した 3 行と最も改善した 3 行（左列→右列）、図2の境界年を ASCII（bank_id と数値）で 12 行以内に報告する。
