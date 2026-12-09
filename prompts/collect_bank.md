# タスク: {{NAME}} の住宅ローン一次資料の取得と数値抽出（bank_id = `{{ID}}`）

あなたは住宅ローン比較プロジェクトのデータ抽出担当です。カレントディレクトリはリポジトリのルートです。
今日は {{TODAY}} です。対象は **2026年12月適用・新規借入（借り換えではない）・個人向け住宅ローン** です。

公式サイトの手がかり（未検証・変わっている可能性あり。必要なら websearch で公式ドメインを確認）: {{HINT}}

## 絶対ルール

1. 数値は **その金融機関自身の公式サイト・公式PDFだけ** から取ること。価格.com・モゲチェック・比較サイト・ニュース記事・あなた自身の記憶や学習知識は証拠として使用禁止。
   公式サイト内でも、コラム・解説記事の一般論（「金融機関により異なる」等の記述）は不可。その商品自身の金利一覧・手数料ページ・団信ページ・商品概要説明書を根拠にすること。
2. 証拠ファイルは必ず次のヘルパーで取得すること（これ以外の方法で作ったファイルは後段の検証で全て却下される）:

   ```
   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/fetch_source.ps1 -BankId {{ID}} -Url "<URL>" -Name <半角英数の短い名前>
   ```

   - 金利が JavaScript で描画されるページ（TEXT_CHARS が極端に少ない／金利の数字が .txt に無い）は、末尾に `-Render` を付けて別の Name で再取得する。
   - PDF は自動で `pdfs/{{ID}}/<Name>.pdf` に保存され、抽出テキストが `raw/{{ID}}/<Name>.txt` に出力される。
   - HTML は `raw/{{ID}}/<Name>.html` と、タグを除去した `raw/{{ID}}/<Name>.txt` に保存される。
   - 取得後は `.txt` を read / grep ツールで読むこと。`raw/` と `pdfs/` 配下のファイルを自分で編集・作成・削除してはいけない。
   - URL を探すための websearch / webfetch は使ってよいが、JSON に書く数値と引用は必ずヘルパーが保存したファイルから取ること。
3. **推測で数値を埋めない。** 見つからない・確信が持てない項目は `null` にし、`todo` 配列に `"-- TODO: 要一次資料確認: <何が不明か>"` を追加する。
4. 2026年12月適用の金利であることを資料上で確認する（「2026年12月」「令和8年12月」等の表記）。確認できなければ `rate_month` は `null` にして todo に書く。
5. ヘルパーでの取得は最大 12 回まで。全体を 10 分以内に終える。`data/banks/{{ID}}.json` 以外のファイル（.lean、scripts/、他行のデータ等）を変更しない。

## 取得したい項目

- **金利タイプ**: 変動金利（必須）／当初10年固定（あれば）／全期間固定35年（あれば）。
  それぞれ「新規借入で最も優遇された**適用金利**（年%）」。店頭金利・基準金利ではない。幅がある場合は下限。
  `rate_pct` には保証料の金利上乗せ・団信特約の上乗せを**含めない**。
- **諸費用の方式**（提供されている方式すべて。方式ごとに金利が違う場合は別プランにする）:
  - `fee_pct`: 融資手数料型（借入額 × ◯%・税込。例 2.20%）→ `upfront_fee_pct`
  - `fee_fixed_yen`: 定額手数料型（◯円・税込）→ `upfront_fee_yen`
  - `guarantee_upfront`: 保証料一括前払い型（返済期間35年・借入100万円あたりの保証料（円）。複数ランクあれば最も低いもの）→ `guarantee_upfront_yen_per_million_35y`。別途の定額事務手数料があれば `upfront_fee_yen`
  - `guarantee_rate_addon`: 保証料金利上乗せ型（年◯%）→ `guarantee_rate_addon_pct`
  - `no_fee`: 手数料・保証料とも無し
- **団信**: 一般団信（通常は上乗せ 0）と、主な特約（がん50%・がん100%・3大疾病・全疾病・ワイド団信など）の金利上乗せ幅（年%）。
- **全額繰上返済手数料**（円・税込。変動金利期間中。ネット／窓口で違えば安い方）→ `full_prepay_fee_yen`
- **商品概要説明書 PDF** があれば 1 つ取得する（保証料・手数料の根拠になることが多い）。

## 出力: `data/banks/{{ID}}.json`（UTF-8、JSON のみ）

数値フィールドは `null` か、次の「証拠オブジェクト」のどちらか:

```json
{"value": 0.595, "file": "raw/{{ID}}/kinri.txt", "quote": "ファイルからそのままコピーした10〜200文字の一節（その数値を含む）"}
```

- `quote` はファイル本文の連続した一節を**一字一句そのまま**コピーする（要約・言い換え・補完は不可。空白と改行の差は無視される）。
- `quote` には `value` の数値そのものが含まれていること（例: value 2.2 に対し「2.20%」は可。0 は「上乗せなし」「無料」等の文言でも可）。
- できるだけ、何の数値か分かる見出し・ラベルを含む一節を選ぶ。

全体の形:

```json
{
  "bank_id": "{{ID}}",
  "bank_name": "{{NAME}}",
  "fetched_at": "{{TODAY}}",
  "rate_month": {"value": "2026-12", "file": "raw/{{ID}}/kinri.txt", "quote": "2026年12月適用金利"},
  "plans": [
    {
      "plan_label": "変動金利（融資手数料型）",
      "rate_type": "variable",
      "cost_type": "fee_pct",
      "rate_pct": {"value": 0.0, "file": "...", "quote": "..."},
      "upfront_fee_pct": {"value": 0.0, "file": "...", "quote": "..."},
      "upfront_fee_yen": null,
      "guarantee_upfront_yen_per_million_35y": null,
      "guarantee_rate_addon_pct": null,
      "note": "補足があれば"
    }
  ],
  "danshin": [
    {"name": "一般団信", "addon_pct": {"value": 0, "file": "...", "quote": "..."}},
    {"name": "がん保障特約100%", "addon_pct": {"value": 0.0, "file": "...", "quote": "..."}}
  ],
  "full_prepay_fee_yen": {"value": 0, "file": "...", "quote": "..."},
  "todo": ["-- TODO: 要一次資料確認: ..."]
}
```

- `rate_type` は `variable` / `fixed_2y` / `fixed_3y` / `fixed_5y` / `fixed_10y` / `fixed_15y` / `fixed_20y` / `fixed_full` のいずれか。
- `cost_type` は `fee_pct` / `fee_fixed_yen` / `guarantee_upfront` / `guarantee_rate_addon` / `no_fee` のいずれか。
- 上の例の数値（0.595 や 0.0）は書式の説明用であり、実データではない。そのまま使わないこと。
- 住宅ローンを取り扱っていない／公式サイトから何も取得できなかった場合も、`plans: []` と理由を書いた `todo` を持つ JSON を必ず書き出す。

## 自己検証（必須）

JSON を書いたら次を実行し、結果を読む:

```
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/verify_bank_data.ps1 -Only {{ID}}
```

- `FAIL` が出たら、該当ファイルを読み直して `quote` を正確にコピーし直す。
- 数値を変えてよいのは、資料を読み直して本当にその値が正しいと確認できた場合だけ。確認できなければ `null` にして todo に書く。
- 再検証は最大 3 回まで。それでも FAIL が残る項目は `null` + todo にする。

最後に、取得できたプラン数・検証 PASS/FAIL 数・todo を 5 行以内で報告して終了する。
