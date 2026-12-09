# sources.md — 住宅ローン一次資料の取得記録

このファイルは `scripts/build_sources_md.ps1` が `raw/<bank_id>/manifest.jsonl`（取得ログ）と `data/verified/<bank_id>.json`（検証済みデータ）から自動生成します。手で編集しないでください。

- 取得方法: Muse Ember 1.1（`opencode run -m opencode-go/muse-ember-1.1-free`）が `scripts/fetch_source.ps1` 経由で各金融機関の公式サイト・公式PDFを取得。
- 採用条件（`scripts/verify_bank_data.ps1`）: ①取得ログに載っているファイルであること ②取得後に改変されていないこと（SHA-256 一致） ③引用がファイル本文に一字一句存在すること ④数値が引用の中に現れること。満たさない値は不採用（null）。
- 推測で埋めた数値はありません。取得できなかった銀行・項目は各行の「未取得・要確認」に `-- TODO: 要一次資料確認` として列挙しています。
- 引用の一致は機械検証ですが、「その数値がどの商品・条件のものか」の解釈は抽出担当（Muse）の読解に依存します。重要な意思決定の前に必ず原資料を確認してください。

- 生成日時: 2026-12-10 00:39 +09:00

## サマリー

合計: 候補 46 行 / 検証済み金利を1つ以上取得できたのは 45 行 / うち2026年12月適用を資料上で確認できたのは 45 行

| bank_id | 金融機関 | 2026年12月適用の確認 | 検証済み金利プラン数 | 採用値 | 不採用値 | 取得ファイル数 | 状態 |
|---|---|---|---|---|---|---|---|
| `mufg` | 三菱UFJ銀行 | 確認済み | 3 | 13 | 0 | 8 | 採用 |
| `smbc` | 三井住友銀行 | 確認済み | 3 | 11 | 0 | 7 | 採用 |
| `mizuho` | みずほ銀行 | 確認済み | 5 | 16 | 0 | 7 | 採用 |
| `resona` | りそな銀行 | 確認済み | 6 | 25 | 0 | 8 | 採用 |
| `saitamaresona` | 埼玉りそな銀行 | 確認済み | 6 | 18 | 0 | 5 | 採用 |
| `kansaimirai` | 関西みらい銀行 | 確認済み | 6 | 24 | 0 | 7 | 採用 |
| `netbk` | ドコモSMTBネット銀行 | 確認済み | 3 | 14 | 0 | 6 | 採用 |
| `aujibun` | auじぶん銀行 | 確認済み | 3 | 13 | 0 | 7 | 採用 |
| `paypay` | PayPay銀行 | 確認済み | 6 | 18 | 0 | 10 | 採用 |
| `sony` | ソニー銀行 | 確認済み | 5 | 18 | 0 | 7 | 採用 |
| `rakuten` | 楽天銀行 | 確認済み | 2 | 10 | 0 | 7 | 採用 |
| `sbishinsei` | SBI新生銀行 | 確認済み | 4 | 13 | 0 | 6 | 採用 |
| `aeon` | イオン銀行 | 確認済み | 2 | 13 | 0 | 5 | 採用 |
| `smtb` | 三井住友信託銀行 | 確認済み | 6 | 21 | 0 | 10 | 採用 |
| `flat35` | 住宅金融支援機構【フラット35】 | 確認済み | 1 | 6 | 0 | 8 | 採用 |
| `aruhi` | SBIアルヒ（フラット35） | 確認済み | 1 | 6 | 0 | 6 | 採用 |
| `yokohama` | 横浜銀行 | 確認済み | 5 | 27 | 0 | 10 | 採用 |
| `chiba` | 千葉銀行 | 確認済み | 6 | 30 | 0 | 12 | 採用 |
| `shizuoka` | 静岡銀行 | 確認済み | 3 | 21 | 0 | 9 | 採用 |
| `fukuoka` | 福岡銀行 | 確認済み | 9 | 30 | 0 | 8 | 採用 |
| `kyoto` | 京都銀行 | 確認済み | 6 | 24 | 0 | 11 | 採用 |
| `hiroshima` | 広島銀行 | 確認済み | 3 | 19 | 0 | 10 | 採用 |
| `joyo` | 常陽銀行 | 確認済み | 6 | 18 | 0 | 11 | 採用 |
| `ashikaga` | 足利銀行 | 確認済み | 3 | 16 | 0 | 8 | 採用 |
| `gunma` | 群馬銀行 | 確認済み | 6 | 27 | 0 | 5 | 採用 |
| `hachijuni` | 八十二長野銀行（旧 八十二銀行） | 確認済み | 6 | 27 | 0 | 4 | 採用 |
| `hokuyo` | 北洋銀行 | 確認済み | 7 | 33 | 0 | 20 | 採用 |
| `shichijushichi` | 七十七銀行 | 確認済み | 2 | 22 | 0 | 10 | 採用 |
| `ncb` | 西日本シティ銀行 | 確認済み | 6 | 25 | 0 | 8 | 採用 |
| `iyo` | 伊予銀行 | 確認済み | 4 | 23 | 0 | 7 | 採用 |
| `chugoku` | 中国銀行 | 確認済み | 9 | 30 | 0 | 18 | 採用 |
| `hokuriku` | 北陸銀行 | 確認済み | 14 | 46 | 0 | 15 | 採用 |
| `juroku` | 十六銀行 | 確認済み | 13 | 41 | 0 | 9 | 採用 |
| `shiga` | 滋賀銀行 | 確認済み | 6 | 29 | 0 | 13 | 採用 |
| `nanto` | 南都銀行 | 確認済み | 0 | 14 | 0 | 10 | 金利なし（諸費用等のみ） |
| `hyakugo` | 百五銀行 | 確認済み | 6 | 27 | 0 | 7 | 採用 |
| `tokyostar` | 東京スター銀行 | 確認済み | 6 | 21 | 0 | 10 | 採用 |
| `kiraboshi` | きらぼし銀行 | 確認済み | 8 | 33 | 0 | 16 | 採用 |
| `musashino` | 武蔵野銀行 | 確認済み | 6 | 23 | 0 | 4 | 採用 |
| `suruga` | スルガ銀行 | 確認済み | 3 | 9 | 0 | 6 | 採用 |
| `daishihokuetsu` | 第四北越銀行 | 確認済み | 7 | 22 | 0 | 10 | 採用 |
| `chuorokin` | 中央労働金庫 | 確認済み | 8 | 30 | 0 | 18 | 採用 |
| `ogaki` | 大垣共立銀行 | 確認済み | 4 | 18 | 0 | 9 | 採用 |
| `yamaguchi` | 山口銀行 | 確認済み | 11 | 40 | 0 | 16 | 採用 |
| `higo` | 肥後銀行 | 確認済み | 7 | 26 | 0 | 8 | 採用 |
| `hokkaido` | 北海道銀行 | 確認済み | 7 | 22 | 0 | 11 | 採用 |

## 金融機関別の記録

### 三菱UFJ銀行 (`mufg`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-09T23:57:43+09:00 | 200 | html | <https://www.bk.mufg.jp/kariru/jutaku/yuuguu/index.html> | raw/mufg/kinri.txt (+ raw/mufg/kinri.html) |
| 2026-12-09T23:57:50+09:00 | 200 | html | <https://www.bk.mufg.jp/kariru/jutaku/> | raw/mufg/top.txt (+ raw/mufg/top.html) |
| 2026-12-09T23:57:51+09:00 | 200 | pdf | <https://www.bk.mufg.jp/kariru/jutaku/shouhin/jloan/pdf/jl_setsumei_02.pdf> | pdfs/mufg/setsumei.pdf (+ raw/mufg/setsumei.txt) |
| 2026-12-09T23:57:52+09:00 | 200 | html | <https://www.bk.mufg.jp/tesuuryou/jutaku.html> | raw/mufg/tesuryo.txt (+ raw/mufg/tesuryo.html) |
| 2026-12-09T23:57:53+09:00 | 200 | html | <https://www.bk.mufg.jp/kariru/jutaku/kanren/widedanshin.html> | raw/mufg/wide.txt (+ raw/mufg/wide.html) |
| 2026-12-09T23:57:54+09:00 | 200 | html | <https://www.bk.mufg.jp/kariru/jutaku/sim/shinki/index.html> | raw/mufg/sim.txt (+ raw/mufg/sim.html) |
| 2026-12-09T23:58:16+09:00 | 200 | html | <https://www.bk.mufg.jp/kariru/jutaku/hoken/index.html> | raw/mufg/hoken.txt (+ raw/mufg/hoken.html) |
| 2026-12-09T23:58:17+09:00 | 200 | html | <https://www.bk.mufg.jp/kariru/jutaku/hoken/shippei/index.html> | raw/mufg/shippei.txt (+ raw/mufg/shippei.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/mufg/kinri.txt | ご利用の際には電話番号をお間違えのないようご注意ください。 （2026年12月1日現在） |
| full_prepay_fee_yen | 16500 | raw/mufg/tesuryo.txt | 期限前完済 期限前完済する場合には、次の手数料が必要です。 （消費税込） インターネット / 店頭窓口 / 16,500円 / 33,000円 / |
| 変動金利（融資手数料型） / rate_pct | 1.445 | raw/mufg/kinri.txt | 【ずーっと一律優遇コース】適用金利 / 変動金利 / 年1.445%（店頭表示金利 年3.625%） |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/mufg/kinri.txt | ■諸費用 借入時に借入金額の2.2％を当行へお支払いいただきます。 保証料は不要です。 |
| 当初10年固定（融資手数料型） / rate_pct | 3.59 | raw/mufg/kinri.txt | 固定10年 / 年3.59%（店頭表示金利 年6.37%） |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/mufg/kinri.txt | ■諸費用 借入時に借入金額の2.2％を当行へお支払いいただきます。 保証料は不要です。 |
| 全期間固定35年相当（融資手数料型） / rate_pct | 4.23 | raw/mufg/kinri.txt | 全期間固定31～35年 / 年4.23% / |
| 全期間固定35年相当（融資手数料型） / upfront_fee_pct | 2.2 | raw/mufg/kinri.txt | ■諸費用 借入時に借入金額の2.2％を当行へお支払いいただきます。 保証料は不要です。 |
| 一般団信 / addon_pct | 0 | raw/mufg/top.txt | 団信は0円！もしもに備える保険もご用意 団体信用生命保険（団信）の保険料は当行が負担。死亡または所定の高度障害状態時には、住宅ローン残高が0円になります。 |
| 3大疾病50% / addon_pct | 0.15 | raw/mufg/sim.txt | 3大疾病50％ 金利コースの金利＋0.15% |
| 7大疾病100% / addon_pct | 0.3 | raw/mufg/sim.txt | 7大疾病100％ 金利コースの金利＋0.3% |
| 全疾病100% / addon_pct | 0.5 | raw/mufg/sim.txt | 全疾病100% 金利コースの金利＋0.5% |
| ワイド団信 / addon_pct | 0.3 | raw/mufg/wide.txt | ワイド団信 健康上の理由で団信にご加入できないお客さま向けに、引受範囲を拡大した「ワイド団信」もご用意しています。 ワイド団信の特長 持病や病歴があっても ご加入いただける場合があります 【疾病の一例】 上記以外の疾病に... |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 疾病保障付住宅ローンの「保険料支払型」は金利上乗せではなく毎月の保険料支払型のため、addon_pctとして未収録`
- `-- TODO: 要一次資料確認: がん単独特約（がん50%・がん100%）は公式商品に見当たらず、がんは3大疾病・7大疾病・全疾病プランに含まれるため単独の団信プランとしては未収録`
- `-- TODO: 要一次資料確認: 当初固定3年・20年等の期間も提供されるが、本タスク指定の変動・当初10年・全期間固定35年相当以外の金利タイプは未収録`

### 三井住友銀行 (`smbc`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-09T23:57:26+09:00 | 200 | html | <https://www.smbc.co.jp/kojin/jutaku_loan/kinri/> | raw/smbc/kinri.txt (+ raw/smbc/kinri.html) |
| 2026-12-09T23:57:29+09:00 | 200 | html | <https://www.smbc.co.jp/kojin/kinri/loan.html> | raw/smbc/loan.txt (+ raw/smbc/loan.html) |
| 2026-12-09T23:57:31+09:00 | 200 | html | <https://www.smbc.co.jp/gadget/loan_shinki/> | raw/smbc/gadget.txt (+ raw/smbc/gadget.html) |
| 2026-12-09T23:57:32+09:00 | 200 | html | <https://www.smbc.co.jp/kojin/jutaku_loan/shinki/kakokinri.html> | raw/smbc/kakokinri.txt (+ raw/smbc/kakokinri.html) |
| 2026-12-09T23:58:15+09:00 | rendered | html (rendered) | <https://www.smbc.co.jp/kojin/jutaku_loan/kinri/> | raw/smbc/kinrir.txt (+ raw/smbc/kinrir.html) |
| 2026-12-09T23:58:22+09:00 | rendered | html (rendered) | <https://www.smbc.co.jp/gadget/loan_shinki/> | raw/smbc/gadgetr.txt (+ raw/smbc/gadgetr.html) |
| 2026-12-09T23:58:39+09:00 | 200 | pdf | <https://www.smbc.co.jp/setsumeisho/pdf/jutakuloan010.pdf> | pdfs/smbc/setsumei.pdf (+ raw/smbc/setsumei.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/smbc/kinrir.txt | 表示金利は2026年12月にお借り入れいただく場合の適用金利であり |
| full_prepay_fee_yen | 0 | raw/smbc/setsumei.txt | 手続方法 一部繰上返済 全額繰上返済 SMBCダイレクト（*） 無料 無料 |
| 変動金利（融資手数料型） / rate_pct | 1.775 | raw/smbc/kinrir.txt | 変動金利型 / 年 3.625% / 年 1.775% ～年 3.625% / |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/smbc/kinrir.txt | お借り入れの際、ご融資金額に対して2.2%（消費税込）の銀行手数料が必要です。 |
| 当初10年固定（融資手数料型） / rate_pct | 3.6 | raw/smbc/kinrir.txt | 固定10年 / 年 6.20% / 年 3.60% ～年 6.20% / |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/smbc/kinrir.txt | お借り入れの際、ご融資金額に対して2.2%（消費税込）の銀行手数料が必要です。 |
| 全期間固定35年（融資手数料型） / rate_pct | 4.41 | raw/smbc/kinrir.txt | 20年超～35年以内 / 年 5.21% / 年 4.41% ～年 5.21% / |
| 全期間固定35年（融資手数料型） / upfront_fee_pct | 2.2 | raw/smbc/kinrir.txt | お借り入れの際、ご融資金額に対して2.2%（消費税込）の銀行手数料が必要です。 |
| 一般団信 / addon_pct | 0 | raw/smbc/kinrir.txt | 団体信用生命保険 / 当行指定の団体信用生命保険にご加入いただきます。 保険料は当行が負担いたします。 |
| 8大疾病保障 / addon_pct | 0.3 | raw/smbc/kinrir.txt | 8大疾病保障 / ＋年 0.30% / |
| クロスサポート（連生団信） / addon_pct | 0.18 | raw/smbc/kinrir.txt | クロスサポート （連生団信） / ＋年 0.18% / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: バランスパック（ミックスプランで借入金額の50%以上を固定金利で借りる条件）の変動金利型は年1.575％～と表示されるが、純粋な変動金利のみの借入では利用できないため標準の変動金利プラン（年1.775％下限）には含めていない`
- `-- TODO: 要一次資料確認: 各金利プランの引下げ幅はお申込内容や審査結果等によって決定される範囲金利であり、採用した下限は最大引下げ適用時の金利`
- `-- TODO: 要一次資料確認: がん50%保障・がん100%保障等の団信特約の金利上乗せは金利一覧ページのオプション表に確認できず、8大疾病保障（年0.30％上乗せ）との関係は要一次資料確認`
- `-- TODO: 要一次資料確認: 借入期間が35年超となる場合の年0.15％上乗せ（超長期固定金利型は除く）等の条件付き上乗せは標準金利に含めていない`
- `-- TODO: 要一次資料確認: 自然災害時返済一部免除オプション（年0.10％上乗せ）は団信ではなく別オプションのため団信一覧には含めていない`

### みずほ銀行 (`mizuho`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-09T23:58:31+09:00 | rendered | html (rendered) | <https://www.mizuhobank.co.jp/loan_housing/customer/kinri.html> | raw/mizuho/kinri.txt (+ raw/mizuho/kinri.html) |
| 2026-12-09T23:59:17+09:00 | rendered | html (rendered) | <https://www.mizuhobank.co.jp/loan_housing/housingloancost/index.html> | raw/mizuho/kinriichiran.txt (+ raw/mizuho/kinriichiran.html) |
| 2026-12-09T23:59:37+09:00 | rendered | html (rendered) | <https://www.mizuhobank.co.jp/loan_housing/lineup/housingloan_lineup/index.html> | raw/mizuho/lineupbranch.txt (+ raw/mizuho/lineupbranch.html) |
| 2026-12-10T00:00:22+09:00 | rendered | html (rendered) | <https://www.mizuhobank.co.jp/loan_housing/housingloancost/guaranteecharge.html> | raw/mizuho/guarantee.txt (+ raw/mizuho/guarantee.html) |
| 2026-12-10T00:00:46+09:00 | rendered | html (rendered) | <https://www.mizuhobank.co.jp/loan_housing/housingloancost/structure.html> | raw/mizuho/structure.txt (+ raw/mizuho/structure.html) |
| 2026-12-10T00:01:05+09:00 | rendered | html (rendered) | <https://www.mizuhobank.co.jp/loan_housing/summary/index.html> | raw/mizuho/summary.txt (+ raw/mizuho/summary.html) |
| 2026-12-10T00:01:47+09:00 | rendered | html (rendered) | <https://www.mizuhobank.co.jp/loan_housing/lineup/tankikariire/index.html> | raw/mizuho/zerotype.txt (+ raw/mizuho/zerotype.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/mizuho/kinriichiran.txt | 2026年12月にお借り入れいただく場合の当初の金利を表示しています |
| full_prepay_fee_yen | 44000 | raw/mizuho/lineupbranch.txt | 【繰上返済手数料】 インターネットバンキング（みずほダイレクト）：無料 店舗：44,000円 ※全額繰上完済につきましては店舗でのみ取り扱っております（インターネットバンキングではお手続きできません）。 |
| 変動金利（ローン取扱手数料型） / rate_pct | 1.275 | raw/mizuho/kinriichiran.txt | / ローン取扱手数料型 / 借入時負担ゼロ型 / 金利 / 1.275％～ / 1.475％～ / |
| 変動金利（ローン取扱手数料型） / upfront_fee_pct | 2.2 | raw/mizuho/lineupbranch.txt | みずほ銀行へ借入日までにかかる事務費用相当としてローン取扱手数料(お借入金額の2.2%)をお借入時に一括してお支払いいただきます |
| 当初10年固定（ローン取扱手数料型） / rate_pct | 3.4 | raw/mizuho/kinriichiran.txt | 固定10年金利 / 3.40％～ / 3.60％～ |
| 当初10年固定（ローン取扱手数料型） / upfront_fee_pct | 2.2 | raw/mizuho/lineupbranch.txt | みずほ銀行へ借入日までにかかる事務費用相当としてローン取扱手数料(お借入金額の2.2%)をお借入時に一括してお支払いいただきます |
| 全期間固定金利35年（固定31～35年金利・ローン取扱手数料型） / rate_pct | 3.98 | raw/mizuho/kinriichiran.txt | 固定31～35年金利 / 3.98％～ / |
| 全期間固定金利35年（固定31～35年金利・ローン取扱手数料型） / upfront_fee_pct | 2.2 | raw/mizuho/lineupbranch.txt | みずほ銀行へ借入日までにかかる事務費用相当としてローン取扱手数料(お借入金額の2.2%)をお借入時に一括してお支払いいただきます |
| 変動金利（借入時負担ゼロ型） / rate_pct | 1.475 | raw/mizuho/kinriichiran.txt | 金利 / 1.275％～ / 1.475％～ / |
| 変動金利（借入時負担ゼロ型） / upfront_fee_yen | 0 | raw/mizuho/zerotype.txt | 初期費用 / 0円 |
| 当初10年固定（借入時負担ゼロ型） / rate_pct | 3.6 | raw/mizuho/kinriichiran.txt | 固定10年金利 / 3.40％～ / 3.60％～ |
| 当初10年固定（借入時負担ゼロ型） / upfront_fee_yen | 0 | raw/mizuho/zerotype.txt | 初期費用 / 0円 |
| 一般団信 / addon_pct | 0 | raw/mizuho/lineupbranch.txt | (1)団体信用生命保険（特約なし団信（一般団信）） 保証料のお支払方式に応じた金利に上乗せする金利はありません。 |
| がん団信 / addon_pct | 0.1 | raw/mizuho/lineupbranch.txt | (2)がん保障特約付リビング・ニーズ特約付団体信用生命保険（がん団信） 保証料のお支払方式に応じた金利に年率0.1％上乗せした金利が適用されます。 |
| ペアローン団信 / addon_pct | 0.2 | raw/mizuho/lineupbranch.txt | ①一般団信によるペア…年率0.2％の上乗せ（ペアとなるお二人とも） |
| ワイド団信 / addon_pct | 0.3 | raw/mizuho/lineupbranch.txt | ワイド団信をご用意しています。この場合、保証料のお支払方式に応じた金利に年率0.3％上乗せした金利が適用されます。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 借入時負担ゼロ型はローン取扱手数料型より変動・固定10年とも年0.20％高い適用金利であり保証料を金利経由で支払う方式とみられるが、取得した一次資料（金利一覧・保証料の支払方法・借入時負担ゼロ型ページ・商品概要）に保証料の金利上乗せ幅（年0.2％）の明示がなかったため、guarantee_rate_addon_pctはnullとしrate_pctには実効適用金利を採用した`
- `-- TODO: 要一次資料確認: 全期間固定金利は借入期間区分で金利が異なる（11～15年3.53％～、16～20年3.71％～、21～25年3.84％～、26～30年3.92％～、31～35年3.98％～）。fixed_fullには35年借入相当の3.98％を採用した`
- `-- TODO: 要一次資料確認: 商品概要説明書PDFは取得できなかった（商品概要はHTML版『みずほ住宅ローン商品概要』で確認した）。みずほネット住宅ローン（ネットチャネル）専用プランの金利・手数料は未収録`
- `-- TODO: 要一次資料確認: がん団信の保障割合（50％／100％等の区分）の明示を一次資料で確認できず『がん団信』として収録した。ローン返済支援保険（がん・7大疾病補償）は別途保険料負担のため団信上乗せには含めていない`
- `-- TODO: 要一次資料確認: 全額繰上返済は店舗でのみ取り扱い44,000円であり、インターネットバンキング無料は一部繰上返済向けであるため、全額分は44,000円を採用した。固定金利選択の2年・3年・5年・15年・20年コースは対象範囲外として未収録`

### りそな銀行 (`resona`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-09T23:57:36+09:00 | rendered | html (rendered) | <https://www.resonabank.co.jp/kojin/jutaku/kinri/> | raw/resona/kinriRender.txt (+ raw/resona/kinriRender.html) |
| 2026-12-09T23:58:52+09:00 | rendered | html (rendered) | <https://www.resonabank.co.jp/kojin/jutaku/fee/?bank=rb_unite> | raw/resona/feeRender.txt (+ raw/resona/feeRender.html) |
| 2026-12-09T23:59:07+09:00 | rendered | html (rendered) | <https://www.resonabank.co.jp/kojin/jutaku/danshin/danshin.html?bank=rb_unite> | raw/resona/danshinCompareRender.txt (+ raw/resona/danshinCompareRender.html) |
| 2026-12-09T23:59:58+09:00 | rendered | html (rendered) | <https://www.resonabank.co.jp/kojin/jutaku/danshin/gan.html?bank=rb_unite> | raw/resona/danshinGanRender.txt (+ raw/resona/danshinGanRender.html) |
| 2026-12-10T00:00:14+09:00 | rendered | html (rendered) | <https://www.resonabank.co.jp/kojin/jutaku/danshin/sandai.html?bank=rb_unite> | raw/resona/danshinSandaiRender.txt (+ raw/resona/danshinSandaiRender.html) |
| 2026-12-10T00:00:37+09:00 | rendered | html (rendered) | <https://www.resonabank.co.jp/kojin/jutaku/danshin/kakumei.html?bank=rb_unite> | raw/resona/danshinKakumeiRender.txt (+ raw/resona/danshinKakumeiRender.html) |
| 2026-12-10T00:01:03+09:00 | rendered | html (rendered) | <https://www.resonabank.co.jp/kojin/jutaku/danshin/wide_danshin/?bank=rb_unite> | raw/resona/danshinWideRender.txt (+ raw/resona/danshinWideRender.html) |
| 2026-12-10T00:01:35+09:00 | rendered | html (rendered) | <https://www.resonabank.co.jp/kojin/jutaku/> | raw/resona/topRender.txt (+ raw/resona/topRender.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/resona/kinriRender.txt | 2026年12月01日現在 金利（年利：％） |
| full_prepay_fee_yen | 11000 | raw/resona/feeRender.txt | ＜全額繰上返済手数料＞（消費税等込） インターネット お取扱いできません。 店頭受付・テレビ電話※1 金利 タイプ / 変動金利型（全期間 固定金利型含む） / 11,000円 / |
| 変動金利（融資手数料型） / rate_pct | 1.25 | raw/resona/kinriRender.txt | 変動金利 金利タイプ / 店頭表示 金利 / 引下げ後金利 （融資手数料型） / 変動金利 / 3.375% / 1.250% / |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/resona/feeRender.txt | 融資手数料 / お借入金額×2.2％（消費税等込） / |
| 変動金利（融資手数料型） / upfront_fee_yen | 55000 | raw/resona/feeRender.txt | 保証会社事務取扱手数料 / 55,000円（消費税等込） / |
| 変動金利（（融資手数料）金利上乗せ型） / rate_pct | 1.25 | raw/resona/kinriRender.txt | 変動金利 金利タイプ / 店頭表示 金利 / 引下げ後金利 （融資手数料型） / 変動金利 / 3.375% / 1.250% / |
| 変動金利（（融資手数料）金利上乗せ型） / upfront_fee_yen | 55000 | raw/resona/feeRender.txt | 保証会社事務取扱手数料 / 55,000円（消費税等込） / |
| 変動金利（（融資手数料）金利上乗せ型） / guarantee_rate_addon_pct | 0.3 | raw/resona/kinriRender.txt | ※「（融資手数料）金利上乗せ型」の場合は、「融資手数料型」の金利に年0.3％を加えた金利となります。 |
| 当初10年固定（融資手数料型） / rate_pct | 3.815 | raw/resona/kinriRender.txt | 固定金利特約 期間10年 / 5.940% / 3.815% / |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/resona/feeRender.txt | 融資手数料 / お借入金額×2.2％（消費税等込） / |
| 当初10年固定（融資手数料型） / upfront_fee_yen | 55000 | raw/resona/feeRender.txt | 保証会社事務取扱手数料 / 55,000円（消費税等込） / |
| 当初10年固定（（融資手数料）金利上乗せ型） / rate_pct | 3.815 | raw/resona/kinriRender.txt | 固定金利特約 期間10年 / 5.940% / 3.815% / |
| 当初10年固定（（融資手数料）金利上乗せ型） / upfront_fee_yen | 55000 | raw/resona/feeRender.txt | 保証会社事務取扱手数料 / 55,000円（消費税等込） / |
| 当初10年固定（（融資手数料）金利上乗せ型） / guarantee_rate_addon_pct | 0.3 | raw/resona/kinriRender.txt | ※「（融資手数料）金利上乗せ型」の場合は、「融資手数料型」の金利に年0.3％を加えた金利となります。 |
| 全期間固定35年相当（融資手数料型） / rate_pct | 4.22 | raw/resona/kinriRender.txt | 30年超 35年以内 / 5.520% / 4.220% / |
| 全期間固定35年相当（融資手数料型） / upfront_fee_pct | 2.2 | raw/resona/feeRender.txt | 融資手数料 / お借入金額×2.2％（消費税等込） / |
| 全期間固定35年相当（融資手数料型） / upfront_fee_yen | 55000 | raw/resona/feeRender.txt | 保証会社事務取扱手数料 / 55,000円（消費税等込） / |
| 全期間固定35年相当（（融資手数料）金利上乗せ型） / rate_pct | 4.22 | raw/resona/kinriRender.txt | 30年超 35年以内 / 5.520% / 4.220% / |
| 全期間固定35年相当（（融資手数料）金利上乗せ型） / upfront_fee_yen | 55000 | raw/resona/feeRender.txt | 保証会社事務取扱手数料 / 55,000円（消費税等込） / |
| 全期間固定35年相当（（融資手数料）金利上乗せ型） / guarantee_rate_addon_pct | 0.3 | raw/resona/kinriRender.txt | ※「（融資手数料）金利上乗せ型」の場合は、「融資手数料型」の金利に年0.3％を加えた金利となります。 |
| 一般団信 / addon_pct | 0 | raw/resona/danshinGanRender.txt | 死亡や高度障害を保障する一般団信は上乗せ金利なしで加入でき、死亡や所定の高度障害に該当した場合は、保険会社から銀行に保険金が支払われ、住宅ローン残高が0円になります。 |
| がん保障特約付団信 / addon_pct | 0.1 | raw/resona/danshinGanRender.txt | 上記対象商品の店頭金利 ＋年0.20％ （加入時年齢40歳以上） ＋年0.10％ （加入時年齢40歳未満） |
| 3大疾病保障特約付団信 / addon_pct | 0.2 | raw/resona/danshinSandaiRender.txt | 上記対象商品の店頭金利 ＋年0.25％ （加入時年齢40歳以上） ＋年0.20％ （加入時年齢40歳未満） |
| 団信革命（特定状態保障特約付団信） / addon_pct | 0.25 | raw/resona/danshinKakumeiRender.txt | 上記対象商品の店頭金利 ＋年0.30％ （加入時年齢40歳以上） ＋年0.25％ （加入時年齢40歳未満） |
| ワイド団信 / addon_pct | 0.3 | raw/resona/danshinWideRender.txt | お借入金利 / 上記対象商品の店頭表示金利＋年0.3％ ※各種金利プラン等をご利用の場合も年0.3％を上乗せさせていただきます。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 団信特約の上乗せ幅は加入時年齢40歳未満の最下限を収録した。40歳以上の場合はがん保障特約付+0.20%・3大疾病保障特約付+0.25%・団信革命+0.30%となるため、年齢区分のモデル化要確認`
- `-- TODO: 要一次資料確認: ペアローン団信（ペア一般団信・ペアがん団信）は比較表に年0.15%・年0.35%の上乗せ表示があるが、個別商品概要で年齢区分と金利の対応を確認できていないため未収録`
- `-- TODO: 要一次資料確認: 保証料一括前払い型（35年・100万円あたり20,614円）および保証料金利上乗せ型（+0.2%）は2025年1月31日以前に正式審査申込のお客さま向けの方式であり、2026年12月の新規申込では融資手数料型・（融資手数料）金利上乗せ型のみ確認できたため保証料型プランとしては未収録`
- `-- TODO: 要一次資料確認: SX金利プラン（環境等配慮型住宅向け、変動1.240%・固定10年3.805%等）およびエコ関連ローンは別商品・条件付き金利のため標準の金利プランには含めていない`
- `-- TODO: 要一次資料確認: 採用した適用金利は条件1（WEB完結）・条件2（商品・サービス利用）の最大金利引下げ時の金利であり、条件を満たさない場合の金利（変動1.330%～等）や審査結果による引下げ幅の違いは含めていない`
- `-- TODO: 要一次資料確認: 商品概要説明書PDF（housing.pdf）はヘルパー取得時に403となり取得できなかったため未収録。保証料不要（お借入金利に含まれる）の根拠は手数料・諸費用ページによった`
- `-- TODO: 要一次資料確認: 固定金利特約期間2年・3年・5年・7年・15年・20年等の金利も提供されるが、本タスク指定の変動・当初10年・全期間固定35年相当以外の金利タイプは未収録`

### 埼玉りそな銀行 (`saitamaresona`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-09T23:57:33+09:00 | rendered | html (rendered) | <https://www.saitamaresona.co.jp/kojin/loan_kinri.html> | raw/saitamaresona/kinrir.txt (+ raw/saitamaresona/kinrir.html) |
| 2026-12-09T23:58:22+09:00 | rendered | html (rendered) | <https://www.saitamaresona.co.jp/kojin/jutaku/fee/> | raw/saitamaresona/feer.txt (+ raw/saitamaresona/feer.html) |
| 2026-12-09T23:59:39+09:00 | rendered | html (rendered) | <https://www.saitamaresona.co.jp/kojin/jutaku/danshin/> | raw/saitamaresona/danshinr.txt (+ raw/saitamaresona/danshinr.html) |
| 2026-12-10T00:00:14+09:00 | rendered | html (rendered) | <https://www.resonabank.co.jp/kojin/jutaku/danshin/danshin.html?bank=sr_unite> | raw/saitamaresona/danshincmp.txt (+ raw/saitamaresona/danshincmp.html) |
| 2026-12-10T00:00:34+09:00 | rendered | html (rendered) | <https://www.saitamaresona.co.jp/pdf/housing.pdf> | raw/saitamaresona/gaiyor.txt (+ raw/saitamaresona/gaiyor.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/saitamaresona/kinrir.txt | 2026年12月01日現在 金利（年利：％） |
| full_prepay_fee_yen | 11000 | raw/saitamaresona/feer.txt | ＜全額繰上返済手数料＞（消費税等込） インターネット お取扱いできません。 店頭受付・テレビ電話※1 金利 タイプ / 変動金利型（全期間 固定金利型含む） / 11,000円 / |
| 変動金利（融資手数料型） / rate_pct | 1.25 | raw/saitamaresona/kinrir.txt | 変動金利 / 3.375% / 1.250% / |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/saitamaresona/feer.txt | 融資手数料 / お借入金額×2.2％（消費税等込） / |
| 当初10年固定（融資手数料型） / rate_pct | 3.815 | raw/saitamaresona/kinrir.txt | 期間10年 / 5.940% / 3.815% / |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/saitamaresona/feer.txt | 融資手数料 / お借入金額×2.2％（消費税等込） / |
| 全期間固定35年（融資手数料型） / rate_pct | 4.22 | raw/saitamaresona/kinrir.txt | 30年超 35年以内 / 5.520% / 4.220% / |
| 全期間固定35年（融資手数料型） / upfront_fee_pct | 2.2 | raw/saitamaresona/feer.txt | 融資手数料 / お借入金額×2.2％（消費税等込） / |
| 変動金利（（融資手数料）金利上乗せ型） / rate_pct | 1.25 | raw/saitamaresona/kinrir.txt | 変動金利 / 3.375% / 1.250% / |
| 変動金利（（融資手数料）金利上乗せ型） / guarantee_rate_addon_pct | 0.3 | raw/saitamaresona/feer.txt | （融資手数料）金利上乗せ型 融資手数料は月々の返済金利に+0.3％上乗せとなるため、初期費用を抑えたい方におすすめ |
| 当初10年固定（（融資手数料）金利上乗せ型） / rate_pct | 3.815 | raw/saitamaresona/kinrir.txt | 期間10年 / 5.940% / 3.815% / |
| 当初10年固定（（融資手数料）金利上乗せ型） / guarantee_rate_addon_pct | 0.3 | raw/saitamaresona/feer.txt | （融資手数料）金利上乗せ型 融資手数料は月々の返済金利に+0.3％上乗せとなるため、初期費用を抑えたい方におすすめ |
| 全期間固定35年（（融資手数料）金利上乗せ型） / rate_pct | 4.22 | raw/saitamaresona/kinrir.txt | 30年超 35年以内 / 5.520% / 4.220% / |
| 全期間固定35年（（融資手数料）金利上乗せ型） / guarantee_rate_addon_pct | 0.3 | raw/saitamaresona/kinrir.txt | ※「（融資手数料）金利上乗せ型」の場合は、「融資手数料型」の金利に年0.3％を加えた金利となります。 |
| 一般団信 / addon_pct | 0 | raw/saitamaresona/danshinr.txt | 死亡や高度障害を保障する一般団信は金利上乗せなしで全員加入となっており、自分が備えたい範囲を広げる追加のオプションの特約をつけることができます。 |
| がん保障特約 / addon_pct | 0.1 | raw/saitamaresona/danshinr.txt | がん保障特約がん保障特約 / 3大疾病 保障特約3大疾病 保障特約 / 団信革命団信革命 / 月々いくら上乗せになるのか調べよう 年齢 40歳未満 40歳以上 借りたい金額 万円 ※変動金利1.25％、返済期間35年で計... |
| 3大疾病保障特約 / addon_pct | 0.2 | raw/saitamaresona/danshinr.txt | がん保障特約がん保障特約 / 3大疾病 保障特約3大疾病 保障特約 / 団信革命団信革命 / 月々いくら上乗せになるのか調べよう 年齢 40歳未満 40歳以上 借りたい金額 万円 ※変動金利1.25％、返済期間35年で計... |
| 団信革命（特定状態保障特約付団信） / addon_pct | 0.25 | raw/saitamaresona/danshinr.txt | がん保障特約がん保障特約 / 3大疾病 保障特約3大疾病 保障特約 / 団信革命団信革命 / 月々いくら上乗せになるのか調べよう 年齢 40歳未満 40歳以上 借りたい金額 万円 ※変動金利1.25％、返済期間35年で計... |

**未取得・要確認**

- `-- TODO: 要一次資料確認: SX金利プラン（ZEH住宅・太陽光設備設置住宅・長期優良住宅等が対象）は変動1.240%・固定10年3.805%と標準金利プランより0.01%低いが対象住宅限定のため標準プランの金利を採用している`
- `-- TODO: 要一次資料確認: 団信の特約上乗せ金利は年齢区分（40歳未満／40歳以上）により異なり、今回は団信ページ表示値（がん0.10%・3大疾病0.20%・団信革命0.25%）を収録した。40歳以上側の数値とワイド団信の上乗せ金利は取得したページに数値記載がなかったため未収録`
- `-- TODO: 要一次資料確認: ペアローン団信（ペア一般団信・ペアがん団信、年齢区分あり）は単独団信として未収録`
- `-- TODO: 要一次資料確認: 商品概要説明書PDF（/pdf/housing.pdf）は403等によりヘルパーで取得できなかったため未収録。手数料・繰上返済手数料は公式の住宅ローン手数料・諸費用ページで確認した`
- `-- TODO: 要一次資料確認: 2025年1月31日以前の正式審査申込向けの保証料一括前払い型（35年・100万円あたり20,614円）および保証料金利上乗せ型（+0.2%）は現行の新規申込向け方式ではないため未収録`
- `-- TODO: 要一次資料確認: 保証会社事務取扱手数料55,000円（消費税等込）は融資手数料型・金利上乗せ型共通で別途必要だが、方式別フィールドがないため各プランのupfront_fee_yenには含めていない`

### 関西みらい銀行 (`kansaimirai`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-09T23:57:37+09:00 | rendered | html (rendered) | <https://www.kansaimiraibank.co.jp/kojin/loan_kinri.html> | raw/kansaimirai/kinriRender.txt (+ raw/kansaimirai/kinriRender.html) |
| 2026-12-09T23:58:05+09:00 | rendered | html (rendered) | <https://www.kansaimiraibank.co.jp/kojin/jutaku/> | raw/kansaimirai/jutakuRender.txt (+ raw/kansaimirai/jutakuRender.html) |
| 2026-12-09T23:58:34+09:00 | rendered | html (rendered) | <https://www.kansaimiraibank.co.jp/kojin/jutaku/danshin/> | raw/kansaimirai/danshinRender.txt (+ raw/kansaimirai/danshinRender.html) |
| 2026-12-09T23:59:24+09:00 | rendered | html (rendered) | <https://www.kansaimiraibank.co.jp/kojin/jutaku/fee/> | raw/kansaimirai/feeRender.txt (+ raw/kansaimirai/feeRender.html) |
| 2026-12-09T23:59:46+09:00 | rendered | html (rendered) | <https://www.kansaimiraibank.co.jp/kojin/jutaku/danshin/seikatsu/> | raw/kansaimirai/seikatsuRender.txt (+ raw/kansaimirai/seikatsuRender.html) |
| 2026-12-09T23:59:58+09:00 | rendered | html (rendered) | <https://www.kansaimiraibank.co.jp/kojin/jutaku/danshin/sandaisippei/> | raw/kansaimirai/megaRender.txt (+ raw/kansaimirai/megaRender.html) |
| 2026-12-10T00:00:36+09:00 | rendered | html (rendered) | <https://www.kansaimiraibank.co.jp/kojin/gaiyo/> | raw/kansaimirai/gaiyoRender.txt (+ raw/kansaimirai/gaiyoRender.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/kansaimirai/kinriRender.txt | 2026年12月01日現在 金利（年利：％） |
| full_prepay_fee_yen | 11000 | raw/kansaimirai/feeRender.txt | ＜全額繰上返済手数料＞（消費税等込） インターネット お取扱いできません。 店頭受付 金利 タイプ / 変動金利型 / 11,000円 |
| 変動金利（融資手数料型） / rate_pct | 1.145 | raw/kansaimirai/kinriRender.txt | 変動金利 / 3.575% / 1.145% / 1.175% / |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/kansaimirai/feeRender.txt | 融資手数料 / お借入金額×2.2％（消費税等込） |
| 当初10年固定（融資手数料型） / rate_pct | 3.42 | raw/kansaimirai/kinriRender.txt | 特約期間 10年 / 5.850% / 3.420% / 3.450% / |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/kansaimirai/feeRender.txt | 融資手数料 / お借入金額×2.2％（消費税等込） |
| 全期間固定35年以内（融資手数料型） / rate_pct | 3.86 | raw/kansaimirai/kinriRender.txt | 35年以内 / 3.860% / 3.890% / |
| 全期間固定35年以内（融資手数料型） / upfront_fee_pct | 2.2 | raw/kansaimirai/feeRender.txt | 融資手数料 / お借入金額×2.2％（消費税等込） |
| 変動金利（一括前払い型） / rate_pct | 1.175 | raw/kansaimirai/kinriRender.txt | 変動金利 / 3.575% / 1.145% / 1.175% / |
| 変動金利（一括前払い型） / upfront_fee_yen | 55000 | raw/kansaimirai/feeRender.txt | 保証会社事務取扱手数料 / 55,000円（消費税等込） |
| 変動金利（一括前払い型） / guarantee_upfront_yen_per_million_35y | 20610 | raw/kansaimirai/feeRender.txt | 20,610円（お借入期間35年、お借入金額100万円あたりの金額） |
| 当初10年固定（一括前払い型） / rate_pct | 3.45 | raw/kansaimirai/kinriRender.txt | 特約期間 10年 / 5.850% / 3.420% / 3.450% / |
| 当初10年固定（一括前払い型） / upfront_fee_yen | 55000 | raw/kansaimirai/feeRender.txt | 保証会社事務取扱手数料 / 55,000円（消費税等込） |
| 当初10年固定（一括前払い型） / guarantee_upfront_yen_per_million_35y | 20610 | raw/kansaimirai/feeRender.txt | 20,610円（お借入期間35年、お借入金額100万円あたりの金額） |
| 全期間固定35年以内（一括前払い型） / rate_pct | 3.89 | raw/kansaimirai/kinriRender.txt | 35年以内 / 3.860% / 3.890% / |
| 全期間固定35年以内（一括前払い型） / upfront_fee_yen | 55000 | raw/kansaimirai/feeRender.txt | 保証会社事務取扱手数料 / 55,000円（消費税等込） |
| 全期間固定35年以内（一括前払い型） / guarantee_upfront_yen_per_million_35y | 20610 | raw/kansaimirai/feeRender.txt | 20,610円（お借入期間35年、お借入金額100万円あたりの金額） |
| 変動金利（保証料金利上乗せ型） / upfront_fee_yen | 33000 | raw/kansaimirai/feeRender.txt | 銀行事務取扱手数料 / 33,000円（消費税等込） |
| 変動金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.2 | raw/kansaimirai/kinriRender.txt | ※「金利上乗せ型」の場合は、「一括前払い型」の金利に年0.2％を加えた金利となります。 |
| 当初10年固定（保証料金利上乗せ型） / upfront_fee_yen | 33000 | raw/kansaimirai/feeRender.txt | 銀行事務取扱手数料 / 33,000円（消費税等込） |
| 当初10年固定（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.2 | raw/kansaimirai/kinriRender.txt | ※「金利上乗せ型」の場合は、「一括前払い型」の金利に年0.2％を加えた金利となります。 |
| 全期間固定35年以内（保証料金利上乗せ型） / upfront_fee_yen | 33000 | raw/kansaimirai/feeRender.txt | 銀行事務取扱手数料 / 33,000円（消費税等込） |
| 全期間固定35年以内（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.2 | raw/kansaimirai/kinriRender.txt | ※「金利上乗せ型」の場合は、「一括前払い型」の金利に年0.2％を加えた金利となります。 |
| 入院保障付き一般団信 / addon_pct | 0 | raw/kansaimirai/jutakuRender.txt | 団体信用生命保険 / 当社の指定する団体信用生命保険に加入していただきます（保険料は当社が負担）。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 商品概要説明書PDF（/pdf/syohingaiyo/jutaku.pdf）は403で取得不可。住宅ローン（新規）ページ内の商品概要欄で保証料・手数料・繰上返済手数料を代替確認した`
- `-- TODO: 要一次資料確認: 保証料金利上乗せ型の合計適用金利は一括前払い型金利+0.2％と明記されるが合計値の明記がないためrate_pctはnullとした（算定値: 変動1.375％・当初10年固定3.650％・全期間固定4.090％）`
- `-- TODO: 要一次資料確認: 生活習慣病団信〈入院プラスα〉（あんしん11α）と団信メガMAXの金利上乗せ幅の明記はないためaddon_pctはnullとした。変動金利（融資手数料型）の団信別金利1.275％・1.345％と入院保障付き一般団信1.145％の差（+0.130％・+0.200％）が算定値として考えられるが一次資料での明記要確認`
- `-- TODO: 要一次資料確認: ワイド団信・スーパー団信およびペア型住宅ローン連生団信の金利上乗せ幅は今回取得資料に明記がなく未収録`
- `-- TODO: 要一次資料確認: 金利プランの引下げ後金利は2026年10月1日～2027年3月31日の事前審査申込分で、給与振込＋他2項目の条件クリア時の最下限金利。固定金利選択型・全期間固定では別途固定金利設定手数料11,000円がかかる旨が手数料ページに明記`

### ドコモSMTBネット銀行 (`netbk`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-09T23:59:37+09:00 | 200 | html | <https://www.netbk.co.jp/contents/lineup/home-loan/> | raw/netbk/top.txt (+ raw/netbk/top.html) |
| 2026-12-09T23:59:57+09:00 | rendered | html (rendered) | <https://www.netbk.co.jp/contents/lineup/home-loan/real/kinri/> | raw/netbk/kinriR.txt (+ raw/netbk/kinriR.html) |
| 2026-12-09T23:59:58+09:00 | 200 | html | <https://www.netbk.co.jp/contents/charge-homeloan/> | raw/netbk/charge.txt (+ raw/netbk/charge.html) |
| 2026-12-09T23:59:59+09:00 | 200 | html | <https://www.netbk.co.jp/contents/lineup/home-loan/danshin/> | raw/netbk/danshin.txt (+ raw/netbk/danshin.html) |
| 2026-12-10T00:00:28+09:00 | rendered | html (rendered) | <https://www.netbk.co.jp/contents/kinri-homeloan/> | raw/netbk/kinriGen.txt (+ raw/netbk/kinriGen.html) |
| 2026-12-10T00:00:30+09:00 | 200 | pdf | <https://www.netbk.co.jp/contents/resources/pdf/gaiyo_hl_260410p.pdf> | pdfs/netbk/gaiyo.pdf (+ raw/netbk/gaiyo.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/netbk/kinriR.txt | ※2026年12月1日現在の適用金利 |
| full_prepay_fee_yen | 0 | raw/netbk/charge.txt | 全額繰上返済手数料 / 変動金利期間中 / 無料 / |
| 変動金利（融資手数料型・対面相談コース通期引下げプラン） / rate_pct | 1.6 | raw/netbk/kinriR.txt | 当社人気No.1 「通期引下げプラン」変動金利 物件価格の80％以下でお借入れの場合 年1.60% |
| 変動金利（融資手数料型・対面相談コース通期引下げプラン） / upfront_fee_pct | 2.2 | raw/netbk/gaiyo.txt | 事務取扱手数料 融資金額の 2.2％に相当する金額（消費税込）がかかります。 |
| 当初10年固定（融資手数料型・対面相談コース当初引下げプラン） / rate_pct | 2.969 | raw/netbk/kinriR.txt | 固定10年 / 年2.969% / 年4.87% / 年-1.901% / |
| 当初10年固定（融資手数料型・対面相談コース当初引下げプラン） / upfront_fee_pct | 2.2 | raw/netbk/gaiyo.txt | 事務取扱手数料 融資金額の 2.2％に相当する金額（消費税込）がかかります。 |
| 全期間固定35年（融資手数料型・対面相談コース当初引下げプラン） / rate_pct | 3.899 | raw/netbk/kinriR.txt | 固定35年 / 年3.899% / 年7.31% / 年-3.411% / |
| 全期間固定35年（融資手数料型・対面相談コース当初引下げプラン） / upfront_fee_pct | 2.2 | raw/netbk/gaiyo.txt | 事務取扱手数料 融資金額の 2.2％に相当する金額（消費税込）がかかります。 |
| 一般団信（スゴ団信・3大疾病50プラン／基本プラン） / addon_pct | 0 | raw/netbk/danshin.txt | 3大疾病50プラン 上乗せ金利が発生しない、基本となるプランです。 / さらに安心 ３大疾病100プラン ガン、脳卒中、急性心筋梗塞の3大疾病のリスクをさらにカバーするためのプランです。 / / 40歳未満のかた / 4... |
| 3大疾病100プラン（50歳以下・40歳未満） / addon_pct | 0.2 | raw/netbk/danshin.txt | 3大疾病50プラン 上乗せ金利が発生しない、基本となるプランです。 / さらに安心 ３大疾病100プラン ガン、脳卒中、急性心筋梗塞の3大疾病のリスクをさらにカバーするためのプランです。 / / 40歳未満のかた / 4... |
| 3大疾病100プラン（50歳以下・40歳以上） / addon_pct | 0.4 | raw/netbk/danshin.txt | 3大疾病50プラン 上乗せ金利が発生しない、基本となるプランです。 / さらに安心 ３大疾病100プラン ガン、脳卒中、急性心筋梗塞の3大疾病のリスクをさらにカバーするためのプランです。 / / 40歳未満のかた / 4... |
| 3大疾病50プラン（50歳超） / addon_pct | 0.25 | raw/netbk/danshin.txt | 基本プラン 上乗せ金利が発生しない、基本となるプランです。 / さらに安心 3大疾病プラン ガン、脳卒中、急性心筋梗塞の3大疾病のリスクをさらにカバーするためのプランです。 / / 3大疾病 50 / 3大疾病 100 ... |
| 3大疾病100プラン（50歳超） / addon_pct | 0.4 | raw/netbk/danshin.txt | 基本プラン 上乗せ金利が発生しない、基本となるプランです。 / さらに安心 3大疾病プラン ガン、脳卒中、急性心筋梗塞の3大疾病のリスクをさらにカバーするためのプランです。 / / 3大疾病 50 / 3大疾病 100 ... |
| ワイド団信 / addon_pct | 0.3 | raw/netbk/danshin.txt | ワイド団信 上乗せ金利+0.3%/年 高血圧、糖尿病、肝炎などの健康上の理由から、団体信用生命保険への加入が認められないお客さまでも、「ワイド団信」なら年0.3%の金利を上乗せすることで、ご加入いただける場合があります。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: WEB申込コースは2026年10月30日に新規受付を終了しており、対面相談コースの金利とは異なる旨の記載があるため、WEB申込コースの適用金利は未収録（2026年12月の新規申込みは対面相談コースで判定）`
- `-- TODO: 要一次資料確認: 当社または保証会社の審査結果によっては表示金利に年0.1%～0.55%上乗せとなる場合があり、採用した最下限金利には含めていない`
- `-- TODO: 要一次資料確認: 物件価格の80%超で借り入れる場合の変動金利（年1.70%）および借入期間35年超の金利上乗せ（35年超～40年は年0.07%、40年超～50年は年0.15%）は標準金利に含めていない`
- `-- TODO: 要一次資料確認: フラット35（買取型）は機構団信を利用する別商品で金利・手数料体系が異なるため、対面相談コースの固定金利特約タイプのみを収録しフラット35は未収録`
- `-- TODO: 要一次資料確認: スゴ団信の上乗せ金利は50歳以下／50歳超および40歳未満／40歳以上の年齢区分により分かれており、区分ごとのプランとして収録した（がん50%・がん100%単独の特約名ではなく3大疾病50／100プランとして提供）`

### auじぶん銀行 (`aujibun`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-09T23:53:22+09:00 | 200 | html | <https://www.jibunbank.co.jp/products/homeloan/rate/> | raw/aujibun/kinri.txt (+ raw/aujibun/kinri.html) |
| 2026-12-09T23:53:25+09:00 | 200 | html | <https://www.jibunbank.co.jp/products/homeloan/insurance/> | raw/aujibun/danshin.txt (+ raw/aujibun/danshin.html) |
| 2026-12-09T23:53:26+09:00 | 200 | html | <https://www.jibunbank.co.jp/products/homeloan/plan_detail/charge/> | raw/aujibun/charge.txt (+ raw/aujibun/charge.html) |
| 2026-12-09T23:53:27+09:00 | 200 | html | <https://www.jibunbank.co.jp/products/homeloan/> | raw/aujibun/top.txt (+ raw/aujibun/top.html) |
| 2026-12-09T23:53:28+09:00 | 200 | html | <https://www.jibunbank.co.jp/products/homeloan/insurance/underfifty/> | raw/aujibun/underfifty.txt (+ raw/aujibun/underfifty.html) |
| 2026-12-09T23:53:29+09:00 | 200 | pdf | <https://www.jibunbank.co.jp/products/homeloan/plan_detail/pdf/hl_plan.pdf> | pdfs/aujibun/gaiyo.pdf (+ raw/aujibun/gaiyo.txt) |
| 2026-12-09T23:53:44+09:00 | 200 | html | <https://www.jibunbank.co.jp/column/article/00283/> | raw/aujibun/danshincol.txt (+ raw/aujibun/danshincol.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/aujibun/kinri.txt | 2026年12月にお借り入れの場合の金利 |
| full_prepay_fee_yen | 0 | raw/aujibun/charge.txt | 全額繰上返済（期日前完済） 変動金利適用中 / 無料 / |
| 変動金利（融資手数料型） / rate_pct | 1.734 | raw/aujibun/kinri.txt | 変動金利 全期間引下げプラン 借入金額割合80％以下 金利と当初期間 引下幅 当初期間終了後の 金利引下幅 借入金額割合 / 金利 / 当初期間引下幅 / 基準金利 / 80％以下 / 1.734% |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/aujibun/charge.txt | 事務手数料 住宅ローンをご契約の際にお支払いただく手数料です。 事務手数料 / 借入金額×2.20％（税込） / |
| 当初10年固定（融資手数料型） / rate_pct | 3.31 | raw/aujibun/kinri.txt | 固定10年 / 3.310% |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/aujibun/charge.txt | 事務手数料 住宅ローンをご契約の際にお支払いただく手数料です。 事務手数料 / 借入金額×2.20％（税込） / |
| 当初35年固定（融資手数料型） / rate_pct | 4.625 | raw/aujibun/kinri.txt | 固定35年 / 4.625% |
| 当初35年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/aujibun/charge.txt | 事務手数料 住宅ローンをご契約の際にお支払いただく手数料です。 事務手数料 / 借入金額×2.20％（税込） / |
| 一般団信 / addon_pct | 0 | raw/aujibun/danshincol.txt | ≪一般団信≫ いわゆる通常の団信です。主債務者が死亡・所定の高度障害状態となった場合、また「余命6ヶ月以内」と診断された場合に保険金が支払われます。保険金は住宅ローンの残高相当額が支払われ、残債と相殺されることをもって住... |
| がん50％保障団信 / addon_pct | 0 | raw/aujibun/top.txt | がん50 上乗せ金利なし*6 |
| がん100％保障団信 / addon_pct | 0.05 | raw/aujibun/danshincol.txt | 「がん保障団信」に加入できるのは満50歳までの方です。コスト負担については「がん50％保障団信」では特にありませんが、「がん100％保障団信」の場合は金利に年0.05％、「がん100％保障団信プレミアム」の場合は金利に年... |
| がん100％保障団信プレミアム / addon_pct | 0.15 | raw/aujibun/danshincol.txt | 「がん保障団信」に加入できるのは満50歳までの方です。コスト負担については「がん50％保障団信」では特にありませんが、「がん100％保障団信」の場合は金利に年0.05％、「がん100％保障団信プレミアム」の場合は金利に年... |
| ワイド団信 / addon_pct | 0.3 | raw/aujibun/danshincol.txt | ワイド団信に加入する際は、金利に0.3％（数字は金融機関により異なる）の上乗せが必要です。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 一般団信限定金利（50歳以下で一般団信・特約なし選択時）は通常金利より低い適用金利が提示される（変動1.680％・固定10年3.256％等）が、標準プラン金利と団信上乗せ0%との対応関係のモデル化要確認`
- `-- TODO: 要一次資料確認: 住宅ローン金利優遇割による最大年0.15％引下げ等の条件付き金利優遇は標準適用金利に含めていない`
- `-- TODO: 要一次資料確認: 保証付金利プラン（審査結果により保証会社を利用する場合）は保証料相当額を上乗せした個別金利となり標準の上乗せ幅がないため、guarantee_rate_addon型プランとしては未収録`
- `-- TODO: 要一次資料確認: 物件価格の80％超で借り入れる場合の年0.045％上乗せ、および借入期間35年1ヶ月以上の年0.1％上乗せ等の条件付き上乗せは標準金利に含めていない`
- `-- TODO: 要一次資料確認: 4疾病保障・全疾病長期入院保障はがん50％保障団信に上乗せ金利なしで付帯する旨の記載があるが、単独の団信プランとしては未収録`

### PayPay銀行 (`paypay`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-09T23:59:33+09:00 | 200 | html | <https://www.paypay-bank.co.jp/mortgage/> | raw/paypay/top.txt (+ raw/paypay/top.html) |
| 2026-12-10T00:00:02+09:00 | 200 | html | <https://www.paypay-bank.co.jp/mortgage/interest/index.html> | raw/paypay/kinri.txt (+ raw/paypay/kinri.html) |
| 2026-12-10T00:00:16+09:00 | rendered | html (rendered) | <https://www.paypay-bank.co.jp/mortgage/interest/index.html> | raw/paypay/kinriR.txt (+ raw/paypay/kinriR.html) |
| 2026-12-10T00:00:37+09:00 | 200 | html | <https://www.paypay-bank.co.jp/mortgage/fee/index.html> | raw/paypay/tesuryo.txt (+ raw/paypay/tesuryo.html) |
| 2026-12-10T00:00:38+09:00 | 200 | html | <https://www.paypay-bank.co.jp/mortgage/expenses/index.html> | raw/paypay/syohi.txt (+ raw/paypay/syohi.html) |
| 2026-12-10T00:00:44+09:00 | 200 | html | <https://www.paypay-bank.co.jp/mortgage/insurance/index.html> | raw/paypay/danshin.txt (+ raw/paypay/danshin.html) |
| 2026-12-10T00:00:45+09:00 | 200 | html | <https://www.paypay-bank.co.jp/mortgage/insurance/select.html> | raw/paypay/danshin2.txt (+ raw/paypay/danshin2.html) |
| 2026-12-10T00:00:57+09:00 | rendered | html (rendered) | <https://www.paypay-bank.co.jp/mortgage/insurance/select.html> | raw/paypay/danshin2R.txt (+ raw/paypay/danshin2R.html) |
| 2026-12-10T00:01:12+09:00 | 200 | html | <https://www.paypay-bank.co.jp/mortgage/detail/index.html> | raw/paypay/detail.txt (+ raw/paypay/detail.html) |
| 2026-12-10T00:01:31+09:00 | 200 | pdf | <https://www.paypay-bank.co.jp/regulation/agreements88.pdf> | pdfs/paypay/gaiyo.pdf (+ raw/paypay/gaiyo.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/paypay/kinriR.txt | 金利 （2026年12月10日現在） |
| full_prepay_fee_yen | 33000 | raw/paypay/gaiyo.txt | ○全額繰上返済 PayPay銀行住宅ローンセンターにお電話でお申し込みください。 手数料：33,000円（消費税含む） |
| 変動金利（事務手数料定率型） / rate_pct | 1.7 | raw/paypay/kinriR.txt | 変動金利（新規お借り入れ・お借り換え） / 1.700％ / 3.530％ / -1.830％ / |
| 変動金利（事務手数料定率型） / upfront_fee_pct | 2.2 | raw/paypay/gaiyo.txt | 【定率型】 お借入時、お借入金額に対して2.20％（消費税含む）の事務手数料がかかります。 |
| 当初10年固定（事務手数料定率型） / rate_pct | 3.57 | raw/paypay/kinriR.txt | 固定金利 / 2年 / 2.550％ / 4.500％ / -1.950％ / 固定金利→変動金利 -1.400％ 固定金利→固定金利 -1.100％ / 3年 / 2.780％ / 4.730％ / 5年 / 3.09... |
| 当初10年固定（事務手数料定率型） / upfront_fee_pct | 2.2 | raw/paypay/gaiyo.txt | 【定率型】 お借入時、お借入金額に対して2.20％（消費税含む）の事務手数料がかかります。 |
| 全期間固定35年相当（事務手数料定率型） / rate_pct | 4.27 | raw/paypay/kinriR.txt | 30年 / 4.160％ / 6.110％ / 35年 / 4.270％ / 6.220％ / |
| 全期間固定35年相当（事務手数料定率型） / upfront_fee_pct | 2.2 | raw/paypay/gaiyo.txt | 【定率型】 お借入時、お借入金額に対して2.20％（消費税含む）の事務手数料がかかります。 |
| 変動金利（事務手数料0円型） / rate_pct | 2 | raw/paypay/kinriR.txt | 変動金利（新規お借り入れ・お借り換え） / 2.000％ / 3.530％ / -1.530％ / |
| 変動金利（事務手数料0円型） / upfront_fee_pct | 0 | raw/paypay/tesuryo.txt | 【0円型】 事務手数料はかかりません。 |
| 当初10年固定（事務手数料0円型） / rate_pct | 3.87 | raw/paypay/kinriR.txt | 固定金利 / 2年 / 2.850％ / 4.500％ / -1.650％ / 固定金利→変動金利 -1.100％ 固定金利→固定金利 -0.800％ / 3年 / 3.080％ / 4.730％ / 5年 / 3.39... |
| 当初10年固定（事務手数料0円型） / upfront_fee_pct | 0 | raw/paypay/tesuryo.txt | 【0円型】 事務手数料はかかりません。 |
| 全期間固定35年相当（事務手数料0円型） / rate_pct | 4.57 | raw/paypay/kinriR.txt | 30年 / 4.460％ / 6.110％ / 35年 / 4.570％ / 6.220％ / |
| 全期間固定35年相当（事務手数料0円型） / upfront_fee_pct | 0 | raw/paypay/tesuryo.txt | 【0円型】 事務手数料はかかりません。 |
| 一般団信 / addon_pct | 0 | raw/paypay/danshin2R.txt | がん50％保障団信 / がん100％保障団信 / 一般団信※1 / 上乗せ金利 / ＋0.10％ / ＋0.15％ / なし / |
| がん50％保障団信 / addon_pct | 0.1 | raw/paypay/danshin2R.txt | がん50％保障団信 / がん100％保障団信 / 一般団信※1 / 上乗せ金利 / ＋0.10％ / ＋0.15％ / なし / |
| がん100％保障団信 / addon_pct | 0.15 | raw/paypay/danshin2R.txt | がん50％保障団信 / がん100％保障団信 / 一般団信※1 / 上乗せ金利 / ＋0.10％ / ＋0.15％ / なし / |
| ワイド団信 / addon_pct | 0.3 | raw/paypay/danshin2R.txt | ※1一般団信にご加入いただけない場合、保険会社が自動的にワイド団信の査定を行う場合があります。（保障内容は一般団信と同一。0.30％の上乗せ金利がかかります。） |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 住宅ローン金利優遇の条件付き引下げ（スマホ優遇割 年0.07％引き下げ、スマホ／ネット／でんき優遇割 年0.13％引き下げ）は標準適用金利に含めていない（例: 定率型変動1.700％→優遇適用時は年1.570％と金利ページ上部に表示）`
- `-- TODO: 要一次資料確認: 借入期間が35年を超える場合の年0.30％金利上乗せ、審査結果によって表示金利に年0.30％上乗せとなる場合等の条件付き上乗せは標準金利に含めていない`
- `-- TODO: 要一次資料確認: ペアローン連生団信の上乗せ金利（一般団信＋0.20％・がん50％保障団信＋0.30％・がん100％保障団信＋0.40％）は単独・収入合算向けの標準団信一覧には含めていない`
- `-- TODO: 要一次資料確認: 当初固定2年・3年・5年・15年・20年・30年も提供されるが、本タスク指定の変動金利・当初10年固定・全期間固定35年相当以外の金利タイプは未収録`
- `-- TODO: 要一次資料確認: 全額繰上返済の手続きチャネル表記は資料間で異なる（手数料ページはチャットでのお手続き33,000円／1回、商品概要説明書・商品要項は電話申込で手数料33,000円（消費税含む））が金額は一致するため33,000円を採用`

### ソニー銀行 (`sony`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:01:51+09:00 | rendered | html (rendered) | <https://sonybank.jp/products/housing-loan/> | raw/sony/top2.txt (+ raw/sony/top2.html) |
| 2026-12-10T00:02:07+09:00 | rendered | html (rendered) | <https://sonybank.jp/rate/hl01.html> | raw/sony/kinri.txt (+ raw/sony/kinri.html) |
| 2026-12-10T00:02:28+09:00 | rendered | html (rendered) | <https://sonybank.jp/guide/fee/05.html> | raw/sony/charge.txt (+ raw/sony/charge.html) |
| 2026-12-10T00:02:39+09:00 | rendered | html (rendered) | <https://sonybank.jp/products/hl/05.html> | raw/sony/danshin.txt (+ raw/sony/danshin.html) |
| 2026-12-10T00:02:56+09:00 | rendered | html (rendered) | <https://sonybank.jp/products/hl/04.html> | raw/sony/detail.txt (+ raw/sony/detail.html) |
| 2026-12-10T00:03:17+09:00 | rendered | html (rendered) | <https://sonybank.jp/products/hl/> | raw/sony/hl.txt (+ raw/sony/hl.html) |
| 2026-12-10T00:03:27+09:00 | 200 | pdf | <https://sonybank.jp/products/pdf/hl/guide01.pdf> | pdfs/sony/guide01.pdf (+ raw/sony/guide01.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/sony/kinri.txt | 住宅ローンを新規で借入するお客さまの適用金利です。 環境配慮型住宅ローンをご利用のかたへ 2026年12月9日適用中 2026年12月 |
| full_prepay_fee_yen | 0 | raw/sony/charge.txt | 繰上返済（*1） 一部繰上返済 毎月繰上返済 全額繰上返済 / 0円 |
| 変動金利（融資手数料型・変動セレクト住宅ローン） / rate_pct | 1.847 | raw/sony/kinri.txt | 金利タイプ・固定期間 / 変動セレクト住宅ローン / 固定セレクト住宅ローン （新規お借入時） / 住宅ローン / 変動金利 / 1.847% / - / 2.207% / |
| 変動金利（融資手数料型・変動セレクト住宅ローン） / upfront_fee_pct | 2.2 | raw/sony/detail.txt | 変動セレクト住宅ローン・固定セレクト住宅ローン お借入時に、融資金額に対して2.2％（税込）の取扱手数料がかかります。 |
| 当初10年固定（融資手数料型・固定セレクト住宅ローン） / rate_pct | 3.544 | raw/sony/kinri.txt | 変動金利 / 1.847% / - / 2.207% / 固定金利2年 / 3.053% / - / 2.953% / 固定金利3年 / 3.183% / - / 3.083% / 固定金利5年 / 3.426% / -... |
| 当初10年固定（融資手数料型・固定セレクト住宅ローン） / upfront_fee_pct | 2.2 | raw/sony/detail.txt | 変動セレクト住宅ローン・固定セレクト住宅ローン お借入時に、融資金額に対して2.2％（税込）の取扱手数料がかかります。 |
| 変動金利（定額手数料型・住宅ローン） / rate_pct | 2.207 | raw/sony/kinri.txt | 金利タイプ・固定期間 / 変動セレクト住宅ローン / 固定セレクト住宅ローン （新規お借入時） / 住宅ローン / 変動金利 / 1.847% / - / 2.207% / |
| 変動金利（定額手数料型・住宅ローン） / upfront_fee_yen | 44000 | raw/sony/detail.txt | 住宅ローン お借入時に、44,000円（税込）がかかります。 |
| 当初10年固定（定額手数料型・住宅ローン） / rate_pct | 3.844 | raw/sony/kinri.txt | 変動金利 / 1.847% / - / 2.207% / 固定金利2年 / 3.053% / - / 2.953% / 固定金利3年 / 3.183% / - / 3.083% / 固定金利5年 / 3.426% / -... |
| 当初10年固定（定額手数料型・住宅ローン） / upfront_fee_yen | 44000 | raw/sony/detail.txt | 住宅ローン お借入時に、44,000円（税込）がかかります。 |
| 当初35年固定（定額手数料型・住宅ローン） / rate_pct | 4.899 | raw/sony/kinri.txt | 固定金利20年超～35年 / 4.999% / - / 4.899% / |
| 当初35年固定（定額手数料型・住宅ローン） / upfront_fee_yen | 44000 | raw/sony/detail.txt | 住宅ローン お借入時に、44,000円（税込）がかかります。 |
| 一般団信 / addon_pct | 0 | raw/sony/danshin.txt | ［5］一般団信/ワイド団信（引受基準緩和型団信） 一般団信 上乗せ金利：なし / ワイド団信 上乗せ金利：0.2％（年利） |
| がん団信50 / addon_pct | 0 | raw/sony/danshin.txt | ［2］がん団信50 がん50％保障特約付き団信、上乗せ金利なし |
| がん団信100 / addon_pct | 0.1 | raw/sony/danshin.txt | ［1］がん団信100 がん100%保障特約付き団信、上乗せ金利：0.1％（年利） |
| 3大疾病団信 / addon_pct | 0.2 | raw/sony/danshin.txt | ［3］3大疾病団信 3大疾病保障特約付き団信、上乗せ金利：0.2％（年利） |
| 生活習慣病団信 / addon_pct | 0.2 | raw/sony/danshin.txt | ［4］生活習慣病団信 生活習慣病入院保障特約付き団信、上乗せ金利：0.2％（年利） |
| ワイド団信 / addon_pct | 0.2 | raw/sony/danshin.txt | ［5］一般団信/ワイド団信（引受基準緩和型団信） 一般団信 上乗せ金利：なし / ワイド団信 上乗せ金利：0.2％（年利） |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 商品概要説明書のPDF版は公式サイトにリンクがなく、住宅ローン早わかりガイドPDF（products/pdf/hl/guide01.pdf）を取得した。商品詳細説明書はHTML版（products/hl/04.html）で取扱手数料・保証料・繰上返済手数料を確認した`
- `-- TODO: 要一次資料確認: 新規購入時の条件付き金利上乗せ（物件の購入価格を超える借入で完済時年齢75歳以上は年0.2％・75歳未満は年0.1％、購入価格の90％超100％以内の借入で完済時75歳以上は年0.1％）は標準適用金利に含めていない`
- `-- TODO: 要一次資料確認: 環境配慮型住宅ローンは金利一覧に別枠の言及があるが、対象住宅限定の別商品として標準プランには含めていない`
- `-- TODO: 要一次資料確認: 固定金利2年・3年・5年・7年・15年・20年の金利も提供されるが、本タスク指定の変動金利・当初10年固定・全期間固定35年相当以外の金利タイプは未収録`

### 楽天銀行 (`rakuten`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:02:00+09:00 | 200 | html | <https://www.rakuten-bank.co.jp/home-loan/rate/index.html> | raw/rakuten/kinri.txt (+ raw/rakuten/kinri.html) |
| 2026-12-10T00:02:08+09:00 | 200 | html | <https://www.rakuten-bank.co.jp/home-loan/purchase/homeloan.html> | raw/rakuten/purchase.txt (+ raw/rakuten/purchase.html) |
| 2026-12-10T00:02:20+09:00 | rendered | html (rendered) | <https://www.rakuten-bank.co.jp/home-loan/rate/index.html> | raw/rakuten/kinri-Render.txt (+ raw/rakuten/kinri-Render.html) |
| 2026-12-10T00:03:08+09:00 | 200 | html | <https://www.rakuten-bank.co.jp/home-loan/purchase/homeloan_detail.html> | raw/rakuten/detail.txt (+ raw/rakuten/detail.html) |
| 2026-12-10T00:03:09+09:00 | 200 | html | <https://www.rakuten-bank.co.jp/home-loan/insurance/all-disease.html> | raw/rakuten/danshin.txt (+ raw/rakuten/danshin.html) |
| 2026-12-10T00:03:11+09:00 | 200 | html | <https://www.rakuten-bank.co.jp/home-loan/purchase/homeloan_charge.html> | raw/rakuten/charge.txt (+ raw/rakuten/charge.html) |
| 2026-12-10T00:03:38+09:00 | 200 | pdf | <https://www.rakuten-bank.co.jp/home-loan/application/pdf/home-loan-guidebook-240325.pdf> | pdfs/rakuten/guidebook.pdf (+ raw/rakuten/guidebook.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/rakuten/kinri-Render.txt | 金利は毎月見直します。お申込時ではなく、お借入時の金利が適用されます。2026年12月1日現在 |
| full_prepay_fee_yen | 0 | raw/rakuten/detail.txt | 繰上げ返済手数料 / 無料 （1回あたり1万円（1万円単位）から繰上返済可能です。） |
| 変動金利（定額融資事務手数料型） / rate_pct | 1.82 | raw/rakuten/kinri-Render.txt | 変動金利 / 年2.470％ / 年1.820％～年2.470％ / |
| 変動金利（定額融資事務手数料型） / upfront_fee_yen | 330000 | raw/rakuten/detail.txt | 融資事務手数料 / 単独申込、連帯債務の場合は330,000円（税込） |
| 当初10年固定（定額融資事務手数料型） / rate_pct | 3.929 | raw/rakuten/kinri-Render.txt | 10年 / 年4.579％ / 年3.929％～年4.579％ / |
| 当初10年固定（定額融資事務手数料型） / upfront_fee_yen | 330000 | raw/rakuten/detail.txt | 融資事務手数料 / 単独申込、連帯債務の場合は330,000円（税込） |
| 一般団信（特約なし） / addon_pct | 0 | raw/rakuten/purchase.txt | 団体信用生命保険料0円 |
| がん保障特約付団信（がん50％保障・全疾病特約付） / addon_pct | 0 | raw/rakuten/purchase.txt | がん保障特約（50％保障）・全疾病特約*付団信保険料0円 |
| 全疾病特約付団信（51歳以上・保険料負担なし） / addon_pct | 0 | raw/rakuten/danshin.txt | ※ 融資実行日の年齢が満51歳以上のかたは、保険料のご負担なしで全疾病特約*付団信にご加入いただけます。 |
| がん保障特約付団信（がん100％保障・全疾病特約付） / addon_pct | 0.2 | raw/rakuten/detail.txt | 100%保障がん団信（全疾病特約*付）に加入された場合は年0.2％の上乗せになります。（団体信用生命保険の項をご参照ください。） |

**未取得・要確認**

- `-- TODO: 要一次資料確認: フラット35／フラット50は金利・手数料体系の異なる別商品のため未収録。金利選択型に全期間固定35年相当のプランはなく、固定金利は2・3・5・7・10年まで`
- `-- TODO: 要一次資料確認: 返済口座に他行口座を指定した場合の年0.3%上乗せは、採用した最下限金利（楽天銀行口座指定前提）には含めていない`
- `-- TODO: 要一次資料確認: ペアローン連生型・夫婦連生型団信の年0.2%上乗せは単独申込向けの標準団信一覧には含めていない`
- `-- TODO: 要一次資料確認: ワイド団信およびがん以外の3大疾病の単独特約は金利選択型の団信比較表に確認できず未収録`

### SBI新生銀行 (`sbishinsei`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:05:05+09:00 | rendered | html (rendered) | <https://www.sbishinseibank.co.jp/retail/housing/interest/interest_rate_new/> | raw/sbishinsei/kinri.txt (+ raw/sbishinsei/kinri.html) |
| 2026-12-10T00:05:38+09:00 | rendered | html (rendered) | <https://www.sbishinseibank.co.jp/retail/housing/fee> | raw/sbishinsei/fee.txt (+ raw/sbishinsei/fee.html) |
| 2026-12-10T00:05:47+09:00 | rendered | html (rendered) | <https://www.sbishinseibank.co.jp/retail/housing/insurance.html> | raw/sbishinsei/danshin.txt (+ raw/sbishinsei/danshin.html) |
| 2026-12-10T00:07:29+09:00 | rendered | html (rendered) | <https://www.sbishinseibank.co.jp/retail/housing/pdf/loan_gosetsumei.pdf> | raw/sbishinsei/gaiyoR.txt (+ raw/sbishinsei/gaiyoR.html) |
| 2026-12-10T00:07:38+09:00 | rendered | html (rendered) | <https://www.sbishinseibank.co.jp/retail/housing/hyper_preferential/> | raw/sbishinsei/hyper.txt (+ raw/sbishinsei/hyper.html) |
| 2026-12-10T00:08:07+09:00 | rendered | html (rendered) | <https://www.sbishinseibank.co.jp/retail/housing/> | raw/sbishinsei/housingR.txt (+ raw/sbishinsei/housingR.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/sbishinsei/kinri.txt | 住宅ローンの金利一覧【2026年12月】新規でお借り入れをご検討の方 |
| full_prepay_fee_yen | 0 | raw/sbishinsei/fee.txt | 全額繰上返済手数料 / 安心パックW 借入日から5年以内に完済となった場合 / 165,000円 / 上記以外の場合 / 0円 / |
| 変動金利（半年型）（融資手数料型・自己資金優遇） / rate_pct | 1.66 | raw/sbishinsei/kinri.txt | 自己資金優遇金利※ 借入金利 年1.660％ |
| 変動金利（半年型）（融資手数料型・自己資金優遇） / upfront_fee_pct | 2.2 | raw/sbishinsei/fee.txt | 事務手数料は、借入金額に対して2.2％（消費税込み）を乗じた金額となります。 |
| 変動金利（半年型）（融資手数料型・SBIハイパー預金開設者限定） / rate_pct | 1.59 | raw/sbishinsei/housingR.txt | ハイパー預金開設者限定* 変動金利（半年型） 年1.590％ （当初借入金利） |
| 変動金利（半年型）（融資手数料型・SBIハイパー預金開設者限定） / upfront_fee_pct | 2.2 | raw/sbishinsei/fee.txt | 事務手数料は、借入金額に対して2.2％（消費税込み）を乗じた金額となります。 |
| 当初10年固定（融資手数料型・自己資金優遇） / rate_pct | 3.63 | raw/sbishinsei/kinri.txt | 10年 / 年3.630％ |
| 当初10年固定（融資手数料型・自己資金優遇） / upfront_fee_pct | 2.2 | raw/sbishinsei/fee.txt | 事務手数料は、借入金額に対して2.2％（消費税込み）を乗じた金額となります。 |
| 全期間固定35年（融資手数料型・自己資金優遇） / rate_pct | 4.33 | raw/sbishinsei/kinri.txt | 31-35年 / 年4.330％ |
| 全期間固定35年（融資手数料型・自己資金優遇） / upfront_fee_pct | 2.2 | raw/sbishinsei/fee.txt | 事務手数料は、借入金額に対して2.2％（消費税込み）を乗じた金額となります。 |
| 一般団信 / addon_pct | 0 | raw/sbishinsei/danshin.txt | 一般団信 / 全疾病保障付団信 / ガン団信 / 主契約・付加する特約 / 団体信用生命保険 / リビングニーズ特約付 重度がん保険金前払特約付 就業不能保障特約付 団体信用生命保険 / がん保障特約付 リビング・ニーズ... |
| 全疾病保障付団信 / addon_pct | 0 | raw/sbishinsei/danshin.txt | 一般団信 / 全疾病保障付団信 / ガン団信 / 主契約・付加する特約 / 団体信用生命保険 / リビングニーズ特約付 重度がん保険金前払特約付 就業不能保障特約付 団体信用生命保険 / がん保障特約付 リビング・ニーズ... |
| ガン団信（がん保障特約付リビング・ニーズ特約付団体信用生命保険） / addon_pct | 0.1 | raw/sbishinsei/danshin.txt | ガン団信につきましては、お選びいただいた金利タイプの利率に年0.1％上乗せされた金利が適用されます。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 商品概要説明書・お客様ご説明資料PDF（loan_gosetsumei.pdf）はfetch_source.ps1での取得を試みたがcurlタイムアウト／Render時テキスト空のため未取得。数値は金利一覧・手数料・団信の公式HTMLページで確認したため、PDF上の記載との照合は未実施`
- `-- TODO: 要一次資料確認: 自己資金優遇金利はお借り換え対象外で、条件の詳細は金利一覧ページの自己資金優遇の案内に委ねられており、採用した最下限金利は自己資金優遇適用時の借入金利。通常金利との差は変動・当初固定・長期固定とも年0.02％`
- `-- TODO: 要一次資料確認: SBIハイパー預金開設者限定プログラムは自己資金優遇や他のキャンペーン・プログラムとは併用できず、条件（契約内容確定までにハイパー預金を開設等）を満たす場合のみ適用されるため、標準プランとは別プランとして収録した`
- `-- TODO: 要一次資料確認: 変動金利（半年型）で新規借入し返済期間35年を超える場合は利率に上乗せがある旨の記載がある（金利一覧では年0.1％上乗せ、総合案内では所定金利上乗せと記載）が、35年以内の標準金利に含めていない`
- `-- TODO: 要一次資料確認: 審査結果によっては全国保証株式会社の保証を付ける提案をする場合があり、その保証料は審査結果により一律ではないため、保証料は標準金利・手数料に含めていない`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は手数料ページに安心パックWで借入日から5年以内に完済となった場合165,000円、上記以外の場合0円とあるため安い方の0円を採用。安心パックWが新規申込で現在も付帯できるかは未確認`
- `-- TODO: 要一次資料確認: ZEH住宅限定の金利優遇プログラムなど他の優遇プログラムは、採用した各金利タイプの最下限（自己資金優遇／ハイパー預金限定）より有利にはならない範囲で未収録とし、併用可否は未確認`

### イオン銀行 (`aeon`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:03:02+09:00 | rendered | html (rendered) | <https://www.aeonbank.co.jp/interest/housing-loan> | raw/aeon/kinri2.txt (+ raw/aeon/kinri2.html) |
| 2026-12-10T00:03:28+09:00 | rendered | html (rendered) | <https://www.aeonbank.co.jp/housing_loan/> | raw/aeon/top.txt (+ raw/aeon/top.html) |
| 2026-12-10T00:03:56+09:00 | rendered | html (rendered) | <https://www.aeonbank.co.jp/housing-loan/new> | raw/aeon/shinki.txt (+ raw/aeon/shinki.html) |
| 2026-12-10T00:04:08+09:00 | rendered | html (rendered) | <https://www.aeonbank.co.jp/housing-loan/fixed-rate/> | raw/aeon/fixed.txt (+ raw/aeon/fixed.html) |
| 2026-12-10T00:04:20+09:00 | rendered | html (rendered) | <https://www.aeonbank.co.jp/products_list/pdf/jyuutaku_loan.pdf> | raw/aeon/gaiyou2.txt (+ raw/aeon/gaiyou2.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/aeon/kinri2.txt | 住宅ローン 2026年12月1日現在 |
| full_prepay_fee_yen | 55000 | raw/aeon/top.txt | 全額繰上返済手数料 / 55,000円 / |
| 変動金利（融資手数料定率型） / rate_pct | 1.54 | raw/aeon/kinri2.txt | 新規お借入れ 変動金利※物件価格の80%以内でお借入れの場合 / 1.54%～ / |
| 変動金利（融資手数料定率型） / upfront_fee_pct | 2.2 | raw/aeon/top.txt | 手数料（定率型） / お借入れ金額の2.2%（税込） |
| 当初10年固定（融資手数料定率型） / rate_pct | 3.54 | raw/aeon/kinri2.txt | 当初固定金利 / 3年固定 / 2.77%～ / 5年固定 / 2.99%～ / 10年固定 / 3.54%～ / |
| 当初10年固定（融資手数料定率型） / upfront_fee_pct | 2.2 | raw/aeon/top.txt | 手数料（定率型） / お借入れ金額の2.2%（税込） |
| 変動金利（融資手数料定額型） / upfront_fee_yen | 110000 | raw/aeon/top.txt | 手数料（定額型） / 110,000円（税込） / |
| 当初10年固定（融資手数料定額型） / upfront_fee_yen | 110000 | raw/aeon/top.txt | 手数料（定額型） / 110,000円（税込） / |
| 一般団信 / addon_pct | 0 | raw/aeon/top.txt | 一般団信 / 死亡・高度障がい状態時に保障 上乗せ金利0% / |
| 全疾病団信 / addon_pct | 0 | raw/aeon/top.txt | 全疾病団信 / 病気・ケガでの就業不能状態を保障 上乗せ金利0% / |
| がん保障付 / addon_pct | 0.1 | raw/aeon/top.txt | がん保障付 / がんになったらローン残高が0円に 上乗せ金利0.10% / |
| 8疾病保障プラス付 / addon_pct | 0.3 | raw/aeon/top.txt | 8疾病保障プラス付 / がん・7つの特定疾病を保障 上乗せ金利0.30% / |
| ワイド団信付 / addon_pct | 0.3 | raw/aeon/top.txt | ワイド団信付 / 健康に不安のある方のための住宅ローン保障 上乗せ金利0.30% / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 融資手数料定額型の適用金利は定率型より年0.2%高い旨は明記されているが、絶対値（変動1.74%・当初10年固定3.74%）の明記が取得した一次資料（金利一覧・トップ・新規借入ページ・当初固定ページ）になかったため、定額型プランのrate_pctはnullとした（計算値は変動1.74%・10年固定3.74%）`
- `-- TODO: 要一次資料確認: 変動金利は物件価格80%超の場合1.62%～（定率型）とも表示されており、今回は下限である80%以内の1.54%～を採用した。借入期間35年超の年0.1%上乗せは標準の35年以内前提のため適用金利には含めていない`
- `-- TODO: 要一次資料確認: イオン銀行住宅ローン自体に全期間固定35年の取り扱いはなく（固定金利特約は最長10年で終了後は変動利率となり）、イオン【フラット35】は別商品のためfixed_fullとしては未収録とした`
- `-- TODO: 要一次資料確認: 商品概要説明書PDF（jyuutaku_loan.pdf）はヘルパーの通常取得で403、Render取得ではテキスト0文字となり取得できなかった。手数料・保証料・全額繰上返済手数料は公式トップ・新規借入・当初固定ページで確認した`
- `-- TODO: 要一次資料確認: がん保障付団信の保障割合の区分（50%・100%等）の明示を一次資料で確認できず、資料表記どおり『がん保障付』として収録した。当初3年固定2.77%～・5年固定2.99%～は対象範囲外として未収録`

### 三井住友信託銀行 (`smtb`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:03:05+09:00 | 200 | html | <https://www.smtb.jp/personal/loan/rates> | raw/smtb/kinri.txt (+ raw/smtb/kinri.html) |
| 2026-12-10T00:03:06+09:00 | 200 | html | <https://www.smtb.jp/personal/loan/charge> | raw/smtb/tesuryo.txt (+ raw/smtb/tesuryo.html) |
| 2026-12-10T00:03:07+09:00 | 200 | html | <https://www.smtb.jp/personal/loan/house> | raw/smtb/top.txt (+ raw/smtb/top.html) |
| 2026-12-10T00:03:17+09:00 | rendered | html (rendered) | <https://www.smtb.jp/personal/loan/rates> | raw/smtb/kinriRender.txt (+ raw/smtb/kinriRender.html) |
| 2026-12-10T00:03:28+09:00 | rendered | html (rendered) | <https://www.smtb.jp/personal/loan/house> | raw/smtb/topRender.txt (+ raw/smtb/topRender.html) |
| 2026-12-10T00:03:54+09:00 | rendered | html (rendered) | <https://www.smtb.jp/personal/loan/house/various-rates> | raw/smtb/variousRender.txt (+ raw/smtb/variousRender.html) |
| 2026-12-10T00:04:26+09:00 | 200 | html | <https://www.smtb.jp/personal/loan/house/shippei> | raw/smtb/shippei.txt (+ raw/smtb/shippei.html) |
| 2026-12-10T00:04:27+09:00 | 200 | html | <https://www.smtb.jp/personal/loan/house/disaster> | raw/smtb/disaster.txt (+ raw/smtb/disaster.html) |
| 2026-12-10T00:04:55+09:00 | 200 | html | <https://www.smtb.jp/personal/loan/house/shippei/under41> | raw/smtb/shippei41.txt (+ raw/smtb/shippei41.html) |
| 2026-12-10T00:04:56+09:00 | 200 | pdf | <https://www.smtb.jp/-/media/tb/personal/loan/pdf/house.pdf> | pdfs/smtb/gaiyo.pdf (+ raw/smtb/gaiyo.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/smtb/variousRender.txt | 「融資手数料型」か「保証料型」かを選べます！ 2026年12月1日現在 |
| full_prepay_fee_yen | 22000 | raw/smtb/tesuryo.txt | 全額繰上返済 （繰上完済）※1 / 22,000円 |
| 変動金利（融資手数料型） / rate_pct | 1.7 | raw/smtb/variousRender.txt | 変動金利コース / 年1.70％ / 年3.375％ / |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/smtb/tesuryo.txt | 融資手数料 お借入金額の2.2％(税込み)を住宅ローンお借入時に一括してお支払いいただきます。 |
| 当初10年固定（融資手数料型） / rate_pct | 4.305 | raw/smtb/variousRender.txt | 固定金利コース / 2年 / 年3.205％ / 年5.28％ / 3年 / 年3.405％ / 年5.58％ / 5年 / 年3.665％ / 年5.79％ / 10年 / 年4.305％ / |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/smtb/tesuryo.txt | 融資手数料 お借入金額の2.2％(税込み)を住宅ローンお借入時に一括してお支払いいただきます。 |
| 変動金利（保証料一括前払い型） / rate_pct | 1.7 | raw/smtb/variousRender.txt | 変動金利コース / 年1.70％ / 年3.375％ / |
| 変動金利（保証料一括前払い型） / upfront_fee_yen | 33000 | raw/smtb/tesuryo.txt | 保証取扱手数料（保証会社宛て） 1件につき33,000円（税込み） |
| 当初10年固定（保証料一括前払い型） / rate_pct | 4.305 | raw/smtb/variousRender.txt | 固定金利コース / 2年 / 年3.205％ / 年5.28％ / 3年 / 年3.405％ / 年5.58％ / 5年 / 年3.665％ / 年5.79％ / 10年 / 年4.305％ / |
| 当初10年固定（保証料一括前払い型） / upfront_fee_yen | 33000 | raw/smtb/tesuryo.txt | 保証取扱手数料（保証会社宛て） 1件につき33,000円（税込み） |
| 変動金利（保証料金利上乗せ型） / rate_pct | 1.7 | raw/smtb/variousRender.txt | 変動金利コース / 年1.70％ / 年3.375％ / |
| 変動金利（保証料金利上乗せ型） / upfront_fee_yen | 33000 | raw/smtb/tesuryo.txt | 保証取扱手数料（保証会社宛て） 1件につき33,000円（税込み） |
| 変動金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.25 | raw/smtb/variousRender.txt | 金利上乗せ方式 / 融資手数料型各金利コース適用金利 ＋年0.25％ |
| 当初10年固定（保証料金利上乗せ型） / rate_pct | 4.305 | raw/smtb/variousRender.txt | 固定金利コース / 2年 / 年3.205％ / 年5.28％ / 3年 / 年3.405％ / 年5.58％ / 5年 / 年3.665％ / 年5.79％ / 10年 / 年4.305％ / |
| 当初10年固定（保証料金利上乗せ型） / upfront_fee_yen | 33000 | raw/smtb/tesuryo.txt | 保証取扱手数料（保証会社宛て） 1件につき33,000円（税込み） |
| 当初10年固定（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.25 | raw/smtb/variousRender.txt | 金利上乗せ方式 / 融資手数料型各金利コース適用金利 ＋年0.25％ |
| 一般団信 / addon_pct | 0 | raw/smtb/gaiyo.txt | 団体信用生命保険にご加入いただきます。 ・保険料は当社が負担いたします。 |
| ガン保障（疾病保障特約） / addon_pct | 0.1 | raw/smtb/shippei41.html | 住宅ローンお借入利率に+年0.1％ ガン:診断されたら（＊1）住宅ローン残高0円に |
| 八大疾病保障（疾病保障特約） / addon_pct | 0.2 | raw/smtb/shippei41.html | 住宅ローンお借入利率に+年0.2％ ガン:診断されたら（＊1）住宅ローン残高0円に 急性心筋梗塞脳卒中・高血圧症・糖尿病・慢性腎不全・肝硬変・慢性膵炎:就業不能状態（＊2）が継続し、ローン返済日をむかえたら毎月のローン返... |
| 八大疾病保障ワイド（全入院保障付）（疾病保障特約） / addon_pct | 0.3 | raw/smtb/shippei41.html | 住宅ローンお借入利率に+年0.3％ ガン:診断されたら（＊1） 住宅ローン残高0円に 急性心筋梗塞:所定の状態（＊4）が60日以上継続したら住宅ローン残高0円に 高血圧症・糖尿病・慢性腎不全・肝硬変・慢性膵炎・脳卒中:就... |
| 自然災害保障特約 / addon_pct | 0.1 | raw/smtb/disaster.txt | ご契約の住宅ローンお借入利率に年0.1％上乗せ |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 全期間固定35年コースは公式資料に確認できなかった（固定金利コースの特約期間は2年・3年・5年・10年・15年・20年・30年のみで、特約終了後は金利コースの再選択・引下げ後金利となる）。30年固定を全期間固定35年相当として収録していない`
- `-- TODO: 要一次資料確認: 保証料一括前払い額は借入期間35年・借入金額1,000万円・元利均等返済で206,110円と明記されるが、借入100万円あたりの金額（換算20,611円）の直接記載がないためguarantee_upfront_yen_per_million_35yはnullとした`
- `-- TODO: 要一次資料確認: 保証料一括前払い方式の当初適用金利は融資手数料型適用金利＋年0.05％と記載されるが、rate_pctは保証料の金利上乗せを含めない指示のため融資手数料型金利を収録し、この+0.05％はguarantee_rate_addon_pctにも格納していない（格納方法の確認が必要）`
- `-- TODO: 要一次資料確認: 疾病保障特約の上乗せ幅（ガン保障+年0.1％・八大疾病保障+年0.2％・八大疾病保障ワイド+年0.3％）はお借入時41歳未満向けページの画像alt表記から収録した。41歳以上46歳未満および46歳以上56歳未満向けの上乗せ幅は今回取得しておらず、年齢区分による差異の確認が必要`
- `-- TODO: 要一次資料確認: 健康上の理由で一般団信に加入できない方向けのワイド団信の上乗せ幅は取得資料に確認できず未収録（八大疾病保障ワイド（全入院保障付）は疾病保障特約でありワイド団信とは別の商品）`
- `-- TODO: 要一次資料確認: 住宅ローンプレミアム金利引下プラン（ファンドラップ500万円以上または新型金銭信託1,000万円以上でさらに年0.1％引下げ）および住宅ローン特別金利（年収・金融資産条件）は標準の当初適用金利（変動年1.70％・当初10年固定年4.305％）には含めていない。引下げ後の絶対金利の明記は取得資料になく要確認`
- `-- TODO: 要一次資料確認: 固定金利コース2年・3年・5年・15年・20年・30年の当初適用金利および店頭表示金利は本タスク指定の変動・当初10年固定以外の金利タイプとして未収録`

### 住宅金融支援機構【フラット35】 (`flat35`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:02:54+09:00 | 200 | html | <https://www.flat35.com/kinri/index.php/rates/top> | raw/flat35/kinri.txt (+ raw/flat35/kinri.html) |
| 2026-12-10T00:03:10+09:00 | 200 | html | <https://www.flat35.com/loan/lineup/flat35/conditions> | raw/flat35/conditions.txt (+ raw/flat35/conditions.html) |
| 2026-12-10T00:03:21+09:00 | 200 | html | <https://www.flat35.com/danshin_menu/shin-danshin/kanyuu_3dai.html> | raw/flat35/danshin3.txt (+ raw/flat35/danshin3.html) |
| 2026-12-10T00:03:29+09:00 | 200 | html | <https://www.jhf.go.jp/danshin_menu/shin-danshin/kanyuu_3dai.html> | raw/flat35/danshin3jhf.txt (+ raw/flat35/danshin3jhf.html) |
| 2026-12-10T00:03:38+09:00 | 200 | html | <https://www.jhf.go.jp/danshin_menu/shin-danshin/index.html> | raw/flat35/danshinindex.txt (+ raw/flat35/danshinindex.html) |
| 2026-12-10T00:03:59+09:00 | 200 | html | <https://www.flat35.com/danshin_menu/shin-danshin/tetuduki.html> | raw/flat35/danshints.txt (+ raw/flat35/danshints.html) |
| 2026-12-10T00:05:00+09:00 | 200 | html | <https://www.flat35.com/topics/topics_20171002_danshin.html> | raw/flat35/danshinnojoin.txt (+ raw/flat35/danshinnojoin.html) |
| 2026-12-10T00:31:32+09:00 | 200 | pdf | <https://www.flat35.com/files/topics/6167_ext_99_0.pdf> | pdfs/flat35/kinrileaflet.pdf (+ raw/flat35/kinrileaflet.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/flat35/kinri.txt | 2026年12月資金受取分の新機構団信付きの【フラット３５】等の借入金利です。 |
| full_prepay_fee_yen | 0 | raw/flat35/conditions.txt | 保証料・繰上返済手数料 必要ありません。 |
| フラット35 全期間固定（融資手数料型・取扱金融機関ごとに異なる） / rate_pct | 3.85 | raw/flat35/kinri.txt | 新機構団信付きの【フラット３５】等の借入金利水準（2026年12月） <取扱金融機関が提供する金利の範囲と最も多い金利> 【フラット３５】 借入期間：21年以上35年以下 融資率 / 金利の範囲 / 最も多い金利 / ９... |
| ペア連生団信（デュエット） / addon_pct | 0.18 | raw/flat35/kinri.txt | 新機構団信（デュエット（ペア連生団信））の場合 / 掲載している借入金利＋0.18％ / |
| 新３大疾病付機構団信 / addon_pct | 0.24 | raw/flat35/kinri.txt | 新３大疾病付機構団信の場合 / 掲載している借入金利＋0.24％ / |
| デュエット（ペア連生団信） / addon_pct | 0.18 | raw/flat35/danshin3jhf.txt | 新機構団信（「デュエット」（ペア連生団信）） / 新機構団信付きの融資金利＋0.18％ / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 融資手数料の率（%）・定額（円）は取扱金融機関により異なるため、機構サイト・2026年12月金利チラシに単一の確定値がなく、upfront_fee_pct／upfront_fee_yenはnullとした`
- `-- TODO: 要一次資料確認: 一般団信（新機構団信）の金利上乗せについて、掲載金利は新機構団信付きが基準であり、デュエット+0.18%・新３大疾病付+0.24%の相対表記はあるが「0%」「上乗せなし」等の明示表記が公式ページで確認できなかったため addon_pct はnullとした`
- `-- TODO: 要一次資料確認: フラット35は全期間固定金利型であり、変動金利および当初10年固定のプランはないため、該当プランは含めていない（フラット20・フラット50は別商品タイプのため本JSONには含めていない）`
- `-- TODO: 要一次資料確認: 機構単独の商品概要説明書PDFでは手数料が確定しない（取扱金融機関ごとに異なる）ため、ご利用条件ページと2026年12月の借入金利チラシPDF（kinrileaflet.pdf）で金利・団信上乗せ・保証料／繰上返済手数料不要を確認した`

### SBIアルヒ（フラット35） (`aruhi`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:05:31+09:00 | 200 | html | <https://www.sbiaruhi.co.jp/rate> | raw/aruhi/kinri.txt (+ raw/aruhi/kinri.html) |
| 2026-12-10T00:05:36+09:00 | 200 | html | <https://www.sbiaruhi.co.jp/product/flat35> | raw/aruhi/flat35.txt (+ raw/aruhi/flat35.html) |
| 2026-12-10T00:05:41+09:00 | 200 | html | <https://www.sbiaruhi.co.jp/product/group_insurance/jhf> | raw/aruhi/danshinj.txt (+ raw/aruhi/danshinj.html) |
| 2026-12-10T00:06:09+09:00 | 200 | html | <https://www.sbiaruhi.co.jp/tesuryo/> | raw/aruhi/tesuryo.txt (+ raw/aruhi/tesuryo.html) |
| 2026-12-10T00:06:26+09:00 | 200 | pdf | <https://www.sbiaruhi.co.jp/pdf/product/conditions.pdf> | pdfs/aruhi/conditions.pdf (+ raw/aruhi/conditions.txt) |
| 2026-12-10T00:06:43+09:00 | 200 | html | <https://www.sbiaruhi.co.jp/product/group_insurance/jhf/summary.html> | raw/aruhi/danshinjsum.txt (+ raw/aruhi/danshinjsum.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/aruhi/kinri.txt | （2026年12月 実行金利） |
| full_prepay_fee_yen | 0 | raw/aruhi/flat35.txt | 繰上返済、繰上返済手数料 【一部繰上返済】 手数料：無料 【全額繰上返済】 手数料：無料 |
| フラット35 全期間固定（融資手数料型） / rate_pct | 3.85 | raw/aruhi/kinri.txt | 新規借り入れ（融資比率 9割以下） 借入期間：15年※1～50年 / 金利引き下げ期間中 （最大） / 引き下げ期間終了後 / 15年～20年 / 年2.530%※2 / 年3.530% / 21年～35年 / 年2.8... |
| フラット35 全期間固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/aruhi/flat35.txt | 事務手数料 借入額の2.2％（税込） |
| ペア連生団信（デュエット） / addon_pct | 0.18 | raw/aruhi/danshinj.txt | ペア連生団信 / 団信加入時の借入金利＋0.18% / |
| 3大疾病付団信 / addon_pct | 0.24 | raw/aruhi/danshinj.txt | 3大疾病付団信 / 団信加入時の借入金利＋0.24% / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: フラット35は全期間固定金利のみで、変動金利および当初10年固定のプランはない。変動金利・当初固定金利は住宅ローン【SBI信用保証】やユアセレクト等の別商品にあるため、本JSON（対象: フラット35）には含めていない`
- `-- TODO: 要一次資料確認: スーパーフラット（フラット35保証型・自己資金1割以上向け・団体信用生命保険C付き）はフラット35とは別カテゴリーの商品のため、本JSONには含めていない`
- `-- TODO: 要一次資料確認: 金利引き下げ制度の適用条件を満たす場合の期間中金利（最大4ポイント割引時、21年～35年・融資比率9割以下で年2.850%）は、rate_pct（引き下げ期間終了後の年3.850%）には含めていない`
- `-- TODO: 要一次資料確認: フラット35単独の商品概要説明書PDFは公式ページで確認できなかったため、融資条件ページ（HTML）と貸付条件表PDF（令和8年12月1日現在、conditions.pdf）で手数料・繰上返済手数料を確認した`
- `-- TODO: 要一次資料確認: 一般団信（団体信用生命保険J）の金利上乗せは公式表では「団信加入時の借入金利」とのみ示され、0%・上乗せなし等の明示表記がないため addon_pct は null とした（金利表自体が団信J付き表示であり、一般団信の相対上乗せは0%相当と考えられる）`

### 横浜銀行 (`yokohama`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:04:49+09:00 | 200 | html | <https://www.boy.co.jp/kojin/jutaku-loan/> | raw/yokohama/top.txt (+ raw/yokohama/top.html) |
| 2026-12-10T00:05:09+09:00 | 200 | html | <https://www.boy.co.jp/kojin/jutaku-loan/shinchiku/> | raw/yokohama/shinchiku.txt (+ raw/yokohama/shinchiku.html) |
| 2026-12-10T00:05:13+09:00 | 200 | html | <https://www.boy.co.jp/kojin/jutaku-loan/danshin/> | raw/yokohama/danshin.txt (+ raw/yokohama/danshin.html) |
| 2026-12-10T00:05:16+09:00 | 200 | html | <https://www.boy.co.jp/kojin/jutaku-loan/kariire/kuriage/> | raw/yokohama/kuriage.txt (+ raw/yokohama/kuriage.html) |
| 2026-12-10T00:05:50+09:00 | 200 | html | <https://www.boy.co.jp/master/include/rate/jyutaku/shintiku.html> | raw/yokohama/kinri_shinchiku.txt (+ raw/yokohama/kinri_shinchiku.html) |
| 2026-12-10T00:06:13+09:00 | 200 | html | <https://www.boy.co.jp/master/include/rate/jyutaku/hendo_kotei.html> | raw/yokohama/kinri_hendo_kotei.txt (+ raw/yokohama/kinri_hendo_kotei.html) |
| 2026-12-10T00:06:16+09:00 | 200 | html | <https://www.boy.co.jp/master/include/rate/jyutaku/kotei.html> | raw/yokohama/kinri_kotei.txt (+ raw/yokohama/kinri_kotei.html) |
| 2026-12-10T00:06:24+09:00 | 200 | html | <https://www.boy.co.jp/kojin/jutaku-loan/common/gaiyo_hendo.html> | raw/yokohama/gaiyo_hendo.txt (+ raw/yokohama/gaiyo_hendo.html) |
| 2026-12-10T00:06:39+09:00 | 200 | html | <https://www.boy.co.jp/kojin/jutaku-loan/common/gaiyo_kotei30.html> | raw/yokohama/gaiyo_kotei30.txt (+ raw/yokohama/gaiyo_kotei30.html) |
| 2026-12-10T00:07:01+09:00 | 200 | html | <https://www.boy.co.jp/kojin/jutaku-loan/common/otoku/> | raw/yokohama/otoku.txt (+ raw/yokohama/otoku.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/yokohama/kinri_shinchiku.txt | 2026年12月のお借入金利 |
| full_prepay_fee_yen | 0 | raw/yokohama/kuriage.txt | 全額繰り上げ返済 / 窓口 / インターネットバンキング / 44,000円 / 無料 / |
| 変動金利（融資手数料型） / rate_pct | 1.295 | raw/yokohama/kinri_shinchiku.txt | 横浜銀行の給与振込をご利用のお客さまは“さらにおトクな金利プラン”を併用でさらに▲0.03%おトク 変動金利型※1 年1.295% |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/yokohama/shinchiku.txt | 住宅ローン事務取扱手数料 お借入金額×2.20％（税込み） |
| 当初10年固定（融資手数料型） / rate_pct | 3.47 | raw/yokohama/kinri_shinchiku.txt | 横浜銀行の給与振込をご利用のお客さまは“さらにおトクな金利プラン”を併用でさらに▲0.03%おトク 変動金利型※1 年1.295% 店頭表示金利 年3.375%から 最大年▲2.080% 固定金利指定型10年※1 ※2 ... |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/yokohama/shinchiku.txt | 住宅ローン事務取扱手数料 お借入金額×2.20％（税込み） |
| 変動金利（標準型・保証料一括前払い） / rate_pct | 1.435 | raw/yokohama/kinri_hendo_kotei.txt | 変動金利型 / 固定金利指定型3年 / 固定金利指定型5年 / 固定金利指定型10年 / 店頭表示金利 / 3.375％ / 4.700％ / 5.000％ / 5.550％ / 融資手数料型 / 1.325％ / 2.... |
| 変動金利（標準型・保証料一括前払い） / upfront_fee_yen | 22000 | raw/yokohama/gaiyo_hendo.txt | 標準型 不動産担保取扱手数料 33,000円 住宅ローン事務取扱手数料 22,000円 |
| 変動金利（標準型・保証料一括前払い） / guarantee_upfront_yen_per_million_35y | 20681 | raw/yokohama/gaiyo_hendo.txt | お借入金額100万円あたりの保証料は下表のとおりです お借入金額・お借入期間により、金額が異なります 期間(年) / 5 / 10 / 15 / 20 / 25 / 30 / 35 / 保証料(円) / 4,580 / ... |
| 当初10年固定（標準型・保証料一括前払い） / rate_pct | 3.61 | raw/yokohama/kinri_hendo_kotei.txt | 変動金利型 / 固定金利指定型3年 / 固定金利指定型5年 / 固定金利指定型10年 / 店頭表示金利 / 3.375％ / 4.700％ / 5.000％ / 5.550％ / 融資手数料型 / 1.325％ / 2.... |
| 当初10年固定（標準型・保証料一括前払い） / upfront_fee_yen | 22000 | raw/yokohama/gaiyo_hendo.txt | 標準型 不動産担保取扱手数料 33,000円 住宅ローン事務取扱手数料 22,000円 |
| 当初10年固定（標準型・保証料一括前払い） / guarantee_upfront_yen_per_million_35y | 20681 | raw/yokohama/gaiyo_hendo.txt | お借入金額100万円あたりの保証料は下表のとおりです お借入金額・お借入期間により、金額が異なります 期間(年) / 5 / 10 / 15 / 20 / 25 / 30 / 35 / 保証料(円) / 4,580 / ... |
| 全期間固定35年（超長期固定金利型・保証料一括前払い） / rate_pct | 4.16 | raw/yokohama/kinri_shinchiku.txt | 超長期固定金利型※3 お借入時の金利が返済期間中ずっと変わらないプランです。 20年超35年以内 年4.160% |
| 全期間固定35年（超長期固定金利型・保証料一括前払い） / upfront_fee_yen | 22000 | raw/yokohama/gaiyo_kotei30.txt | 住宅ローン事務取扱手数料 22,000円 |
| 全期間固定35年（超長期固定金利型・保証料一括前払い） / guarantee_upfront_yen_per_million_35y | 20681 | raw/yokohama/gaiyo_kotei30.txt | お借入金額100万円あたりの保証料は下表のとおりです お借入金額・お借入期間により、金額が異なります 期間（年） / 25 / 30 / 35 / 保証料(円) / 17,254 / 19,137 / 20,681 |
| 変動金利（標準型・保証料なし金利上乗せ） / upfront_fee_yen | 22000 | raw/yokohama/gaiyo_hendo.txt | 標準型 不動産担保取扱手数料 33,000円 住宅ローン事務取扱手数料 22,000円 |
| 変動金利（標準型・保証料なし金利上乗せ） / guarantee_rate_addon_pct | 0.2 | raw/yokohama/gaiyo_hendo.txt | 一部、お使いみちにより保証料をお支払いにならない方式もご選択になれますが、お借入金利は年0.2％高くなります |
| 当初10年固定（標準型・保証料なし金利上乗せ） / upfront_fee_yen | 22000 | raw/yokohama/gaiyo_hendo.txt | 標準型 不動産担保取扱手数料 33,000円 住宅ローン事務取扱手数料 22,000円 |
| 当初10年固定（標準型・保証料なし金利上乗せ） / guarantee_rate_addon_pct | 0.2 | raw/yokohama/gaiyo_hendo.txt | 一部、お使いみちにより保証料をお支払いにならない方式もご選択になれますが、お借入金利は年0.2％高くなります |
| 全期間固定35年（超長期固定金利型・保証料なし金利上乗せ） / upfront_fee_yen | 22000 | raw/yokohama/gaiyo_kotei30.txt | 住宅ローン事務取扱手数料 22,000円 |
| 全期間固定35年（超長期固定金利型・保証料なし金利上乗せ） / guarantee_rate_addon_pct | 0.2 | raw/yokohama/gaiyo_kotei30.txt | 一部、お使いみちにより保証料をお支払いにならない方式もご選択になれますが、お借入金利は年0.2％高くなります |
| 地銀協一般団信 / addon_pct | 0 | raw/yokohama/danshin.txt | 地銀協一般団信 金利の上乗せ / なし / |
| ガン保障特約付き団体信用生命保険 / addon_pct | 0.2 | raw/yokohama/danshin.txt | ガン保障特約付き団体信用生命保険 ガンと診断されたら住宅ローンが0円にダブル入院保障付き 金利の上乗せ / 0.20% / |
| 3大疾病保障特約付き団体信用生命保険 / addon_pct | 0.25 | raw/yokohama/danshin.txt | 3大疾病保障特約付き団体信用生命保険 悪性新生物・脳卒中・急性心筋こうそくに備える 金利の上乗せ / 0.25% / |
| 8大疾病保障特約付き団体信用生命保険 / addon_pct | 0.3 | raw/yokohama/danshin.txt | 8大疾病保障特約付き団体信用生命保険 8つの疾病保障でリスクを幅広くカバー ダブル入院保障＆奥さまガン保障付き 金利の上乗せ / 0.30% / |
| 全傷病保障特約付き団体信用生命保険 / addon_pct | 0.35 | raw/yokohama/danshin.txt | 全傷病保障特約付き団体信用生命保険（ダブルサポート団体信用生命保険） 幅広いケガ・病気のリスクをカバー 金利の上乗せ / 0.35% / |
| ワイド団信 / addon_pct | 0.3 | raw/yokohama/danshin.txt | ワイド団信 既往症があっても加入できる場合があります 金利の上乗せ / 0.30% / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 標準型（保証料一括前払い）にも給与振込等を要件とする「さらにおトクな金利プラン」年0.03%追加差引が適用されるが、追加差引後の適用金利（変動年1.405%・固定10年年3.58%への換算値）の直接記載が取得資料になく、標準型のrate_pctは基本の最大差引金利を収録した`
- `-- TODO: 要一次資料確認: 固定金利指定型3年・5年および固定金利型15年・20年も提供されるが、本タスク指定の変動・当初10年固定・全期間固定35年以外の金利タイプは未収録`
- `-- TODO: 要一次資料確認: 商品概要説明書は公式サイトでHTML版（gaiyo_hendo / gaiyo_kotei30）として提供されておりPDF版のリンクは確認できなかったため、HTML版概要説明書を取得して保証料・手数料の根拠とした`
- `-- TODO: 要一次資料確認: 保証料なし方式は「一部、お使いみちにより」選択できる場合のみと記載されており、すべての借入で選択可能かは不明`

### 千葉銀行 (`chiba`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:05:47+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/housing_kinri_plan/kinri_housing> | raw/chiba/kinri.txt (+ raw/chiba/kinri.html) |
| 2026-12-10T00:05:55+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/housing_new> | raw/chiba/top.txt (+ raw/chiba/top.html) |
| 2026-12-10T00:06:02+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/group_insurance> | raw/chiba/danshinlist.txt (+ raw/chiba/danshinlist.html) |
| 2026-12-10T00:06:07+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/housing_details/new_outline> | raw/chiba/gaiyo.txt (+ raw/chiba/gaiyo.html) |
| 2026-12-10T00:06:35+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/group_insurance/gi_general> | raw/chiba/danshin_general.txt (+ raw/chiba/danshin_general.html) |
| 2026-12-10T00:06:35+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/group_insurance/gi_cancer> | raw/chiba/danshin_cancer.txt (+ raw/chiba/danshin_cancer.html) |
| 2026-12-10T00:06:55+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/group_insurance/gi_11shippei> | raw/chiba/danshin_11.txt (+ raw/chiba/danshin_11.html) |
| 2026-12-10T00:06:55+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/group_insurance/gi_injuries> | raw/chiba/danshin_injuries.txt (+ raw/chiba/danshin_injuries.html) |
| 2026-12-10T00:07:08+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/group_insurance/gi_wide> | raw/chiba/danshin_wide.txt (+ raw/chiba/danshin_wide.html) |
| 2026-12-10T00:07:08+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/group_insurance/gi_3shippei> | raw/chiba/danshin_3dai.txt (+ raw/chiba/danshin_3dai.html) |
| 2026-12-10T00:10:13+09:00 | 200 | html | <https://www.chibabank.co.jp/kojin/services/loan/housing/group_insurance/gi_joint_life_cancer> | raw/chiba/danshin_joint_cancer.txt (+ raw/chiba/danshin_joint_cancer.html) |
| 2026-12-10T00:29:39+09:00 | 200 | pdf | <https://www.chibabank.co.jp/f/loan_housing_documents_000> | pdfs/chiba/pamphlet.pdf (+ raw/chiba/pamphlet.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/chiba/kinri.txt | 2026年12月の割引後金利 |
| full_prepay_fee_yen | 33000 | raw/chiba/gaiyo.txt | 窓口扱い（※2） 一部繰上返済 / 33,000円（税込） / 全額繰上返済 / 33,000円（税込） / |
| 変動金利（保証料一括前払い型） / rate_pct | 1.5 | raw/chiba/kinri.txt | 変動金利 年1.500%（店頭表示金利年3.375％より1.875％割引） |
| 変動金利（保証料一括前払い型） / upfront_fee_yen | 44000 | raw/chiba/gaiyo.txt | 銀行事務取扱手数料 / 44,000円（税込） / 保証会社事務取扱手数料 / 11,000円（税込） / |
| 変動金利（保証料一括前払い型） / guarantee_upfront_yen_per_million_35y | 20688 | raw/chiba/gaiyo.txt | 保証料 ご利用期間 / 保証料金額 / 5年 / 4,580円 / 10年 / 8,544円 / 15年 / 11,982円 / 20年 / 14,834円 / 25年 / 17,254円 / 30年 / 19,137円... |
| 変動金利（保証料金利上乗せ型） / rate_pct | 1.5 | raw/chiba/kinri.txt | 変動金利 年1.500%（店頭表示金利年3.375％より1.875％割引） |
| 変動金利（保証料金利上乗せ型） / upfront_fee_yen | 44000 | raw/chiba/gaiyo.txt | 銀行事務取扱手数料 / 44,000円（税込） / 保証会社事務取扱手数料 / 11,000円（税込） / |
| 変動金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.2 | raw/chiba/gaiyo.txt | ※保証料をお支払いにならない方法もご選択できます。その場合、お借入れにかかる適用利率は店頭表示の利率に対し年0.2％～0.4％上乗せとなります。 |
| 当初10年固定金利（保証料一括前払い型） / rate_pct | 3.41 | raw/chiba/kinri.txt | 10年固定金利 年3.410%（店頭表示金利年5.660％より2.250％割引） |
| 当初10年固定金利（保証料一括前払い型） / upfront_fee_yen | 44000 | raw/chiba/gaiyo.txt | 銀行事務取扱手数料 / 44,000円（税込） / 保証会社事務取扱手数料 / 11,000円（税込） / |
| 当初10年固定金利（保証料一括前払い型） / guarantee_upfront_yen_per_million_35y | 20688 | raw/chiba/gaiyo.txt | 保証料 ご利用期間 / 保証料金額 / 5年 / 4,580円 / 10年 / 8,544円 / 15年 / 11,982円 / 20年 / 14,834円 / 25年 / 17,254円 / 30年 / 19,137円... |
| 当初10年固定金利（保証料金利上乗せ型） / rate_pct | 3.41 | raw/chiba/kinri.txt | 10年固定金利 年3.410%（店頭表示金利年5.660％より2.250％割引） |
| 当初10年固定金利（保証料金利上乗せ型） / upfront_fee_yen | 44000 | raw/chiba/gaiyo.txt | 銀行事務取扱手数料 / 44,000円（税込） / 保証会社事務取扱手数料 / 11,000円（税込） / |
| 当初10年固定金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.2 | raw/chiba/gaiyo.txt | ※保証料をお支払いにならない方法もご選択できます。その場合、お借入れにかかる適用利率は店頭表示の利率に対し年0.2％～0.4％上乗せとなります。 |
| 全期間固定35年（保証料一括前払い型） / rate_pct | 5.17 | raw/chiba/top.txt | 全期間固定金利(35年) 5.170% |
| 全期間固定35年（保証料一括前払い型） / upfront_fee_yen | 44000 | raw/chiba/gaiyo.txt | 銀行事務取扱手数料 / 44,000円（税込） / 保証会社事務取扱手数料 / 11,000円（税込） / |
| 全期間固定35年（保証料一括前払い型） / guarantee_upfront_yen_per_million_35y | 20688 | raw/chiba/gaiyo.txt | 保証料 ご利用期間 / 保証料金額 / 5年 / 4,580円 / 10年 / 8,544円 / 15年 / 11,982円 / 20年 / 14,834円 / 25年 / 17,254円 / 30年 / 19,137円... |
| 全期間固定35年（保証料金利上乗せ型） / rate_pct | 5.17 | raw/chiba/top.txt | 全期間固定金利(35年) 5.170% |
| 全期間固定35年（保証料金利上乗せ型） / upfront_fee_yen | 44000 | raw/chiba/gaiyo.txt | 銀行事務取扱手数料 / 44,000円（税込） / 保証会社事務取扱手数料 / 11,000円（税込） / |
| 全期間固定35年（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.2 | raw/chiba/gaiyo.txt | ※保証料をお支払いにならない方法もご選択できます。その場合、お借入れにかかる適用利率は店頭表示の利率に対し年0.2％～0.4％上乗せとなります。 |
| 一般団信 / addon_pct | 0 | raw/chiba/gaiyo.txt | 保険金によりローンの残額が返済される団体信用生命保険に加入していただきます（保険料は当行負担） |
| がん団信 / addon_pct | 0 | raw/chiba/danshin_cancer.txt | ・がん団信にご加入いただく場合は、ちばぎん保証（株）保証付住宅ローン、無担保住宅ローンは金利上乗せなし、上記以外の商品については通常のお借入れ利率に年0.1％上乗せされます（店頭表示金利＋年0.1％）。 |
| 11疾病団信（生活習慣病団信（がん先進30付）） / addon_pct | 0.1 | raw/chiba/danshin_11.txt | ＜ちばぎん保証（株）保証付 住宅ローン＞ 上乗せ金利：＋0.1％ |
| 全傷病団信（三大疾病重点型全傷病団信（がん先進30付）） / addon_pct | 0.3 | raw/chiba/danshin_injuries.txt | ●全傷病団信（三大疾病重点型全傷病団信（がん先進30付））にご加入いただく場合は、通常のお借入れ利率に年0.3％上乗せされます(店頭表示金利＋年0.3％)。 |
| 3大疾病団信 / addon_pct | 0.3 | raw/chiba/danshin_3dai.txt | ●3大疾病団信にご加入いただく場合は、通常のお借入れ利率に年0.3％上乗せされます（店頭表示金利＋年0.3％）。 |
| ワイド団信 / addon_pct | 0.3 | raw/chiba/danshin_wide.txt | ●ワイド団信にご加入いただく場合は、通常のお借入れ利率に年0.3％上乗せされます（店頭表示金利＋年0.3％）。 |
| 連生がん団信（ペアローン・連帯債務住宅ローン限定） / addon_pct | 0.35 | raw/chiba/danshin_joint_cancer.txt | ●連生がん団信にご加入いただく場合は、通常のお借入れ利率に年0.35％上乗せされます（店頭表示金利＋年0.35％）。 |
| 11疾病団信 / addon_pct | 0.1 | raw/chiba/danshin_11.txt | ＜ちばぎん保証（株）保証付 住宅ローン＞ 上乗せ金利：＋0.1％ |
| 全傷病団信 / addon_pct | 0.3 | raw/chiba/danshin_injuries.txt | 全傷病団信（三大疾病重点型全傷病団信（がん先進30付））にご加入いただく場合は、通常のお借入れ利率に年0.3％上乗せされます |
| 連生がん団信 / addon_pct | 0.35 | raw/chiba/danshin_joint_cancer.txt | 連生がん団信にご加入いただく場合は、通常のお借入れ利率に年0.35％上乗せされます |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 事務手数料は銀行事務取扱手数料44,000円と保証会社事務取扱手数料11,000円が別々に記載されており合計額（55,000円）の記載がないため、upfront_fee_yenには銀行分44,000円のみを収録。保証会社分11,000円を加えた合計額を採用するか要確認`
- `-- TODO: 要一次資料確認: 保証料を支払わない場合の金利上乗せは年0.2％～0.4％と幅があり、期間・条件別の正確な上乗せ幅が取得資料に明示されていないため下限年0.2％を収録`
- `-- TODO: 要一次資料確認: 固定金利2年・3年・5年・7年・15年・20年も提供されるが、本タスク指定の変動・当初10年固定・全期間固定35年以外の金利タイプは未収録`
- `-- TODO: 要一次資料確認: 全額繰上返済は窓口扱い33,000円を収録。インターネットでの一部繰上返済は無料と記載されるが、インターネットでの全額繰上返済手数料の明記なし`
- `-- TODO: 要一次資料確認: がん団信の上乗せなしはちばぎん保証（株）保証付住宅ローン・無担保住宅ローンの場合であり、上記以外の商品では年0.1％上乗せ。本住宅ローン（保証付）として0％を収録`
- `-- TODO: 要一次資料確認: 商品概要説明書PDF（pamphlet）は取得したが抽出テキストが文字化けしており引用根拠に使用できず、手数料・保証料はHTML版商品詳細（gaiyo）から取得`

### 静岡銀行 (`shizuoka`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:06:07+09:00 | 200 | html | <https://www.shizuokabank.co.jp/interest/loan.html> | raw/shizuoka/kinri.txt (+ raw/shizuoka/kinri.html) |
| 2026-12-10T00:06:07+09:00 | 200 | html | <https://www.shizuokabank.co.jp/personal/loan/jyutaku/rates/index.html> | raw/shizuoka/rates.txt (+ raw/shizuoka/rates.html) |
| 2026-12-10T00:06:08+09:00 | 200 | html | <https://www.shizuokabank.co.jp/personal/loan/jyutaku/insurance/compare.html> | raw/shizuoka/danshin.txt (+ raw/shizuoka/danshin.html) |
| 2026-12-10T00:06:09+09:00 | 200 | html | <https://www.shizuokabank.co.jp/personal/loan/jyutaku/insurance/index.html> | raw/shizuoka/insurance.txt (+ raw/shizuoka/insurance.html) |
| 2026-12-10T00:06:10+09:00 | 200 | html | <https://www.shizuokabank.co.jp/fee/loan.html> | raw/shizuoka/tesuryo.txt (+ raw/shizuoka/tesuryo.html) |
| 2026-12-10T00:06:21+09:00 | rendered | html (rendered) | <https://www.shizuokabank.co.jp/interest/loan.html> | raw/shizuoka/kinrir.txt (+ raw/shizuoka/kinrir.html) |
| 2026-12-10T00:06:28+09:00 | rendered | html (rendered) | <https://www.shizuokabank.co.jp/personal/loan/jyutaku/rates/index.html> | raw/shizuoka/ratesr.txt (+ raw/shizuoka/ratesr.html) |
| 2026-12-10T00:06:53+09:00 | 200 | pdf | <https://www.shizuokabank.co.jp/pdf.php?id=5851> | pdfs/shizuoka/gaiyo.pdf (+ raw/shizuoka/gaiyo.txt) |
| 2026-12-10T00:07:18+09:00 | 200 | pdf | <https://www.shizuokabank.co.jp/pdf.php?id=5850> | pdfs/shizuoka/gaiyo2.pdf (+ raw/shizuoka/gaiyo2.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/shizuoka/ratesr.txt | 適用金利 年1.400％～ ※ 2026年12月1日現在 |
| full_prepay_fee_yen | 11000 | raw/shizuoka/gaiyo2.txt | ①全額繰上返済 Ａ.固定金利期間中：33,000 円 Ｂ.変動金利期間中：11,000 円 |
| 変動金利（融資手数料型） / rate_pct | 1.4 | raw/shizuoka/ratesr.txt | 変動金利 （固定・変動ミックス型） まずは金利を抑えて返済を始め、将来の金利上昇に備えて固定金利へ切り替えができる安心の住宅ローンです。 適用金利 年1.400％～ |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/shizuoka/tesuryo.txt | (a)融資金額×2.20％、静銀信用保証(株)：55,000円 |
| 変動金利（融資手数料型） / upfront_fee_yen | 55000 | raw/shizuoka/tesuryo.txt | (a)融資金額×2.20％、静銀信用保証(株)：55,000円 |
| 当初10年固定（融資手数料型） / rate_pct | 3.925 | raw/shizuoka/ratesr.txt | 固定10年 / 年3.925% |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/shizuoka/tesuryo.txt | (a)融資金額×2.20％、静銀信用保証(株)：55,000円 |
| 当初10年固定（融資手数料型） / upfront_fee_yen | 55000 | raw/shizuoka/tesuryo.txt | (a)融資金額×2.20％、静銀信用保証(株)：55,000円 |
| 固定35年（融資手数料型） / rate_pct | 4.5 | raw/shizuoka/ratesr.txt | 固定35年 / 年4.500% |
| 固定35年（融資手数料型） / upfront_fee_pct | 2.2 | raw/shizuoka/tesuryo.txt | (a)融資金額×2.20％、静銀信用保証(株)：55,000円 |
| 固定35年（融資手数料型） / upfront_fee_yen | 55000 | raw/shizuoka/tesuryo.txt | (a)融資金額×2.20％、静銀信用保証(株)：55,000円 |
| 変動金利（定額手数料型） / upfront_fee_yen | 110000 | raw/shizuoka/gaiyo2.txt | 来店契約：110,000 円〔内訳 当行：55,000 円 静銀信用保証㈱：55,000 円〕 |
| 当初10年固定（定額手数料型） / upfront_fee_yen | 110000 | raw/shizuoka/gaiyo2.txt | 来店契約：110,000 円〔内訳 当行：55,000 円 静銀信用保証㈱：55,000 円〕 |
| 固定35年（定額手数料型） / upfront_fee_yen | 110000 | raw/shizuoka/gaiyo2.txt | 来店契約：110,000 円〔内訳 当行：55,000 円 静銀信用保証㈱：55,000 円〕 |
| 一般団信（地銀協住宅ローン団信） / addon_pct | 0 | raw/shizuoka/insurance.txt | 地銀協住宅ローン団信 なし |
| 全疾病保障 / addon_pct | 0.4 | raw/shizuoka/insurance.txt | 全疾病保障 年＋0.4% |
| アドバンスト8疾病保障 / addon_pct | 0.3 | raw/shizuoka/insurance.txt | アドバンスト8疾病保障 年＋0.3% |
| ベーシック8疾病保障 / addon_pct | 0.2 | raw/shizuoka/insurance.txt | ベーシック8疾病保障 年＋0.2% |
| ハーフがん全疾病保障 / addon_pct | 0.1 | raw/shizuoka/insurance.txt | ハーフがん全疾病保障 年＋0.1% |
| 夫婦連生団信「しずぎん愛のカタチ」 / addon_pct | 0.1 | raw/shizuoka/insurance.txt | 夫婦連生団信「しずぎん愛のカタチ」 年＋0.1% |
| ワイド団信 / addon_pct | 0.3 | raw/shizuoka/insurance.txt | ワイド団信 持病や病歴があっても、『ワイド団信』ならご加入いただける可能性があります。 上乗せ金利 年＋0.3〜0.5% |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 保証料一括前払い額は融資額1,000万円あたり15年119,820円／30年191,370円の例のみで、返済期間35年・借入100万円あたりの直接記載がないためguarantee_upfront_yen_per_million_35yはnullとした`
- `-- TODO: 要一次資料確認: 事務手数料(b)定額型の適用金利は(a)定率型より高い旨のみで数値が取得資料にないため、定額手数料型プランのrate_pctはnullとした`
- `-- TODO: 要一次資料確認: 保証料を融資利率に含める方法は店頭表示金利より年0.2％～0.4％高くなる旨のみで、適用金利ベースの確定値がないためguarantee_rate_addonプランとしては未収録`
- `-- TODO: 要一次資料確認: ローン金利ページの住宅新時代には固定10年3.700％の記載があり金利・諸費用一覧の固定10年3.925％より低いが別商品系列のため、本JSONでは金利・諸費用一覧の適用金利を収録した`
- `-- TODO: 要一次資料確認: 3大疾病保障特約付団信は商品概要説明書に名称があるが、団信ラインナップ／比較ページに独立した上乗せ幅の記載がないため未収録`
- `-- TODO: 要一次資料確認: ワイド団信の上乗せ金利は年＋0.3〜0.5％の範囲表示のため下限0.3％を収録した`

### 福岡銀行 (`fukuoka`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:07:33+09:00 | 200 | html | <https://www.fukuokabank.co.jp/personal/service/juutakuloan/shinki> | raw/fukuoka/shinki.txt (+ raw/fukuoka/shinki.html) |
| 2026-12-10T00:07:41+09:00 | 200 | html | <https://www.fukuokabank.co.jp/price/loaninterest> | raw/fukuoka/loaninterest.txt (+ raw/fukuoka/loaninterest.html) |
| 2026-12-10T00:07:46+09:00 | 200 | html | <https://www.fukuokabank.co.jp/personal/service/juutakuloan/shinki/gaiyou> | raw/fukuoka/gaiyou.txt (+ raw/fukuoka/gaiyou.html) |
| 2026-12-10T00:07:50+09:00 | 200 | html | <https://www.fukuokabank.co.jp/personal/service/juutakuloan/hajimete/hensai> | raw/fukuoka/hensai.txt (+ raw/fukuoka/hensai.html) |
| 2026-12-10T00:07:54+09:00 | 200 | pdf | <https://www.fukuokabank.co.jp/pdf/premium_jutaku.pdf> | pdfs/fukuoka/premium_pdf.pdf (+ raw/fukuoka/premium_pdf.txt) |
| 2026-12-10T00:07:59+09:00 | 200 | html | <https://www.fukuokabank.co.jp/personal/service/juutakuloan> | raw/fukuoka/top.txt (+ raw/fukuoka/top.html) |
| 2026-12-10T00:08:15+09:00 | 200 | html | <https://www.fukuokabank.co.jp/personal/service/juutakuloan/premium_kinri/> | raw/fukuoka/premium_kinri.txt (+ raw/fukuoka/premium_kinri.html) |
| 2026-12-10T00:08:41+09:00 | 200 | html | <https://www.fukuokabank.co.jp/personal/service/juutakuloan/shinki/wide/gaiyou/> | raw/fukuoka/wide_gaiyou.txt (+ raw/fukuoka/wide_gaiyou.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/fukuoka/shinki.txt | プレミアム住宅ローン 2026年12月1日（火）～2026年12月30日（水）までのお借り入れ分 |
| full_prepay_fee_yen | 22000 | raw/fukuoka/gaiyou.txt | 固定金利型で固定金利適用期間中 / 左記以外 / 一部繰上げ返済 / 33,000円 / 5,500円 / 全額繰上げ返済 / 44,000円 / 22,000円 / |
| 変動金利（融資手数料型） / rate_pct | 1.525 | raw/fukuoka/shinki.txt | 変動金利型 融資手数料型 / 保証料一括型 / 保証料内包型 / 年1.525% |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/fukuoka/shinki.txt | 融資手数料型 お借入金額×2.20%（消費税込） |
| 変動金利（保証料一括型） / rate_pct | 1.575 | raw/fukuoka/shinki.txt | 変動金利型 融資手数料型 / 保証料一括型 / 保証料内包型 / 年1.525% 金利見直し時点の住宅ローン基準金利から 変動金利選択期間中はずっと年▲2.45% / 年1.575% |
| 変動金利（保証料一括型） / upfront_fee_yen | 55000 | raw/fukuoka/shinki.txt | 保証料一括型・保証料内包型 保証会社手数料としてご融資１件につき55,000円（消費税込） |
| 変動金利（保証料一括型） / guarantee_upfront_yen_per_million_35y | 21033 | raw/fukuoka/gaiyou.txt | 【融資期間：35年】 保証料：21,033円 |
| 変動金利（保証料内包型） / rate_pct | 1.575 | raw/fukuoka/shinki.txt | 変動金利型 融資手数料型 / 保証料一括型 / 保証料内包型 / 年1.525% 金利見直し時点の住宅ローン基準金利から 変動金利選択期間中はずっと年▲2.45% / 年1.575% |
| 変動金利（保証料内包型） / upfront_fee_yen | 55000 | raw/fukuoka/shinki.txt | 保証料一括型・保証料内包型 保証会社手数料としてご融資１件につき55,000円（消費税込） |
| 変動金利（保証料内包型） / guarantee_rate_addon_pct | 0.2 | raw/fukuoka/shinki.txt | ※保証料内包型をご選択の方のご融資金利は、保証料一括型のご融資金利に年0.2%を上乗せした金利を適用させていただきます。 |
| 当初10年固定（融資手数料型） / rate_pct | 3.8 | raw/fukuoka/shinki.txt | 固定金利型10年 （当初10年間） / 年3.800% |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/fukuoka/shinki.txt | 融資手数料型 お借入金額×2.20%（消費税込） |
| 当初10年固定（保証料一括型） / rate_pct | 3.85 | raw/fukuoka/shinki.txt | 固定金利型10年 （当初10年間） / 年3.800% / 年3.850% |
| 当初10年固定（保証料一括型） / upfront_fee_yen | 55000 | raw/fukuoka/shinki.txt | 保証料一括型・保証料内包型 保証会社手数料としてご融資１件につき55,000円（消費税込） |
| 当初10年固定（保証料一括型） / guarantee_upfront_yen_per_million_35y | 21033 | raw/fukuoka/gaiyou.txt | 【融資期間：35年】 保証料：21,033円 |
| 当初10年固定（保証料内包型） / rate_pct | 3.85 | raw/fukuoka/shinki.txt | 固定金利型10年 （当初10年間） / 年3.800% / 年3.850% |
| 当初10年固定（保証料内包型） / upfront_fee_yen | 55000 | raw/fukuoka/shinki.txt | 保証料一括型・保証料内包型 保証会社手数料としてご融資１件につき55,000円（消費税込） |
| 当初10年固定（保証料内包型） / guarantee_rate_addon_pct | 0.2 | raw/fukuoka/shinki.txt | ※保証料内包型をご選択の方のご融資金利は、保証料一括型のご融資金利に年0.2%を上乗せした金利を適用させていただきます。 |
| 全期間固定35年（融資手数料型） / rate_pct | 4.1 | raw/fukuoka/shinki.txt | 全期間固定金利型35年 / 年4.100% |
| 全期間固定35年（融資手数料型） / upfront_fee_pct | 2.2 | raw/fukuoka/shinki.txt | 融資手数料型 お借入金額×2.20%（消費税込） |
| 全期間固定35年（保証料一括型） / rate_pct | 4.15 | raw/fukuoka/shinki.txt | 全期間固定金利型35年 / 年4.100% / 年4.150% |
| 全期間固定35年（保証料一括型） / upfront_fee_yen | 55000 | raw/fukuoka/shinki.txt | 保証料一括型・保証料内包型 保証会社手数料としてご融資１件につき55,000円（消費税込） |
| 全期間固定35年（保証料一括型） / guarantee_upfront_yen_per_million_35y | 21033 | raw/fukuoka/gaiyou.txt | 【融資期間：35年】 保証料：21,033円 |
| 全期間固定35年（保証料内包型） / rate_pct | 4.15 | raw/fukuoka/shinki.txt | 全期間固定金利型35年 / 年4.100% / 年4.150% |
| 全期間固定35年（保証料内包型） / upfront_fee_yen | 55000 | raw/fukuoka/shinki.txt | 保証料一括型・保証料内包型 保証会社手数料としてご融資１件につき55,000円（消費税込） |
| 全期間固定35年（保証料内包型） / guarantee_rate_addon_pct | 0.2 | raw/fukuoka/shinki.txt | ※保証料内包型をご選択の方のご融資金利は、保証料一括型のご融資金利に年0.2%を上乗せした金利を適用させていただきます。 |
| 地銀協団体信用生命保険（一般団信） / addon_pct | 0 | raw/fukuoka/premium_kinri.txt | 地銀協団体信用生命保険 / 金利上乗せなし（保険料は福岡銀行が負担） / |
| がん保障特約付団体信用生命保険 / addon_pct | 0.1 | raw/fukuoka/premium_kinri.txt | がん保障特約付 / 年0.1％金利上乗せ / |
| 八大疾病保障特約付団体信用生命保険 / addon_pct | 0.2 | raw/fukuoka/premium_kinri.txt | 八大疾病保障特約付 / 年0.2％金利上乗せ / |
| 連生がん保障特約付団体信用生命保険 / addon_pct | 0.3 | raw/fukuoka/premium_kinri.txt | 連生がん保障特約付 / 年0.3％金利上乗せ / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: プレミアム住宅ローン特別金利（2026年12月・変動金利型で融資手数料型年1.375%～、税込年収700万円以上等または公務員正規職員が条件）は標準のプレミアム住宅ローン適用金利には含めていない。特別金利ページの金利表は画像表示で、保証料一括型（+年0.05%）・保証料内包型（+年0.25%）の絶対金利の明記はなく注記のみのため要確認`
- `-- TODO: 要一次資料確認: ローン金利ページの「住宅ローン優遇金利（保証料一括型）」（2026年12月分）は変動年1.775%・当初10年固定年4.050%・全期間固定35年年4.350%と記載され、新規借入ページの保証料内包型金利と一致する。保証料一括型については新規借入ページ（変動年1.575%等、保証料内包型は一括型+年0.2%との注記あり）を採用したため、ローン金利ページ側の表記の要確認`
- `-- TODO: 要一次資料確認: ワイドプラン（ワイド団信）の金利上乗せ幅は商品概要に明記がなくaddon_pctはnullとした。ワイドプランの保証料例はご融資期間20年・1,000万円で148,100円～296,200円と幅があり、標準プランとは別扱い`
- `-- TODO: 要一次資料確認: 保証料一括型の35年・100万円あたり21,033円は商品概要ページ（gaiyou）および商品概要説明書PDF（2026年5月1日現在）から取得した。2026年12月適用の新規借入ページには20年・1,000万円で148,100円の例のみで、100万円あたり14,810円として商品概要の20年例と一致するが、35年例の12月時点の明記はなし`

### 京都銀行 (`kyoto`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:08:56+09:00 | 200 | html | <https://www.kyotobank.co.jp/kojin/loan/jyutaku/kinriplan/index.html> | raw/kyoto/kinriplan.txt (+ raw/kyoto/kinriplan.html) |
| 2026-12-10T00:08:58+09:00 | 200 | html | <https://www.kyotobank.co.jp/kojin/loan/jyutaku/> | raw/kyoto/jyutakuTop.txt (+ raw/kyoto/jyutakuTop.html) |
| 2026-12-10T00:08:59+09:00 | 200 | html | <https://www.kyotobank.co.jp/kojin/loan/jyutaku/danshin/index.html> | raw/kyoto/danshin.txt (+ raw/kyoto/danshin.html) |
| 2026-12-10T00:09:00+09:00 | 200 | pdf | <https://www.kyotobank.co.jp/syouhin/pdf/jyutaku.pdf> | pdfs/kyoto/jyutakuPdf.pdf (+ raw/kyoto/jyutakuPdf.txt) |
| 2026-12-10T00:09:04+09:00 | 200 | html | <https://www.kyotobank.co.jp/kinri/loan> | raw/kyoto/kinriLoan.txt (+ raw/kyoto/kinriLoan.html) |
| 2026-12-10T00:09:05+09:00 | 200 | html | <https://www.kyotobank.co.jp/kojin/campaign/kinriplan> | raw/kyoto/campKinri.txt (+ raw/kyoto/campKinri.html) |
| 2026-12-10T00:09:07+09:00 | 200 | html | <https://www.kyotobank.co.jp/kojin/campaign/kinriplan_kotei_all> | raw/kyoto/campKotei.txt (+ raw/kyoto/campKotei.html) |
| 2026-12-10T00:09:45+09:00 | 200 | html | <https://www.kyotobank.co.jp/kojin/loan/jyutaku/shouhin/gan> | raw/kyoto/danshinGan.txt (+ raw/kyoto/danshinGan.html) |
| 2026-12-10T00:09:46+09:00 | 200 | html | <https://www.kyotobank.co.jp/kojin/loan/jyutaku/shouhin/3dai> | raw/kyoto/danshin3dai.txt (+ raw/kyoto/danshin3dai.html) |
| 2026-12-10T00:09:47+09:00 | 200 | html | <https://www.kyotobank.co.jp/kojin/loan/jyutaku/danshin/life/> | raw/kyoto/danshinLife.txt (+ raw/kyoto/danshinLife.html) |
| 2026-12-10T00:10:09+09:00 | 200 | html | <https://www.kyotobank.co.jp/kojin/campaign/kinriplan_sandai> | raw/kyoto/campSandai.txt (+ raw/kyoto/campSandai.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/kyoto/campKinri.txt | 2026年12月にお借り入れいただいた場合の最下限金利 |
| full_prepay_fee_yen | 0 | raw/kyoto/jyutakuPdf.txt | ○「ダイレクトバンキングによる個人ローン繰上返済・固定金利予約サービス」のご利用 インターネットで一部繰上返済、繰上完済、固定金利特約の予約が手数料無料でご利用いただけます。 |
| 変動金利（保証料一括前払い型） / rate_pct | 1.675 | raw/kyoto/campKinri.txt | 変動 金利 / 年3.575% / 年1.675% |
| 変動金利（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/kyoto/jyutakuPdf.txt | お借入時、保証会社に対して手数料・保証料をお支払いいただきます。 手数料：1 件につき 55,000 円（消費税込み） |
| 変動金利（保証料一括前払い型） / guarantee_upfront_yen_per_million_35y | 20620 | raw/kyoto/campKotei.txt | 35年 / 元利均等返済型 / 4,580円 / 8,544円 / 11,982円 / 14,834円 / 17,254円 / 19,137円 / 20,620円 / |
| 変動金利（保証料金利上乗せ型） / rate_pct | 1.675 | raw/kyoto/campKinri.txt | 変動 金利 / 年3.575% / 年1.675% |
| 変動金利（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/kyoto/jyutakuPdf.txt | お借入時、保証会社に対して手数料・保証料をお支払いいただきます。 手数料：1 件につき 55,000 円（消費税込み） |
| 変動金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.2 | raw/kyoto/campKinri.txt | ※「保証料分割後払方式」をご選択の場合は、店頭表示金利から上記金利を差し引いた後、「年0.2％」を加えた金利となります。 |
| 当初10年固定金利（保証料一括前払い型） / rate_pct | 3.8 | raw/kyoto/campKinri.txt | 10年 / 年5.60% / 年3.80% / |
| 当初10年固定金利（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/kyoto/jyutakuPdf.txt | お借入時、保証会社に対して手数料・保証料をお支払いいただきます。 手数料：1 件につき 55,000 円（消費税込み） |
| 当初10年固定金利（保証料一括前払い型） / guarantee_upfront_yen_per_million_35y | 20620 | raw/kyoto/campKotei.txt | 35年 / 元利均等返済型 / 4,580円 / 8,544円 / 11,982円 / 14,834円 / 17,254円 / 19,137円 / 20,620円 / |
| 当初10年固定金利（保証料金利上乗せ型） / rate_pct | 3.8 | raw/kyoto/campKinri.txt | 10年 / 年5.60% / 年3.80% / |
| 当初10年固定金利（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/kyoto/jyutakuPdf.txt | お借入時、保証会社に対して手数料・保証料をお支払いいただきます。 手数料：1 件につき 55,000 円（消費税込み） |
| 当初10年固定金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.2 | raw/kyoto/campKinri.txt | ※「保証料分割後払方式」をご選択の場合は、店頭表示金利から上記金利を差し引いた後、「年0.2％」を加えた金利となります。 |
| 全期間固定35年（保証料一括前払い型） / rate_pct | 3.95 | raw/kyoto/campKotei.txt | 最下限 金利 年3.95% |
| 全期間固定35年（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/kyoto/campKotei.txt | 《手数料》1件につき55,000円（消費税込み） |
| 全期間固定35年（保証料一括前払い型） / guarantee_upfront_yen_per_million_35y | 20620 | raw/kyoto/campKotei.txt | 35年 / 元利均等返済型 / 4,580円 / 8,544円 / 11,982円 / 14,834円 / 17,254円 / 19,137円 / 20,620円 / |
| 全期間固定35年（保証料金利上乗せ型） / rate_pct | 3.95 | raw/kyoto/campKotei.txt | 最下限 金利 年3.95% |
| 全期間固定35年（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/kyoto/campKotei.txt | 《手数料》1件につき55,000円（消費税込み） |
| 全期間固定35年（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.2 | raw/kyoto/campKotei.txt | ※「保証料分割後払方式」をご選択の場合は､適用金利に「年0.2％」を加えた金利となります。 |
| 一般団信（地銀協団体信用生命保険） / addon_pct | 0 | raw/kyoto/danshin.txt | なお、京都銀行が保険料を負担しますので、お客さまのご負担はありません。 |
| がん保障特約付団体信用生命保険 / addon_pct | 0 | raw/kyoto/danshinGan.txt | お借入時の年齢 / 上乗せ金利 / 満20歳以上満45歳以下 / なし / |
| 3大疾病保障特約付団体信用生命保険 / addon_pct | 0.15 | raw/kyoto/danshin3dai.txt | お借入時の年齢 / 上乗せ金利 / 満20歳以上満40歳未満 / 年0.15% / |
| ライフサポート団体信用生命保険 / addon_pct | 0.25 | raw/kyoto/danshinLife.txt | お借入時の年齢 / 上乗せ金利 / 満20歳以上満40歳未満 / 年0.25% / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 3大疾病金利プラン（2026年12月の変動最下限年1.475%・保証料込み・Web申込サービス等と3大疾病保障特約付団信加入が条件）は保証料上乗せを含むため、通常プランの上乗せを除いたrate_pctへの換算根拠が公式資料で明示されず未採用。通常プラン変動1.675%・10年固定3.80%を採用`
- `-- TODO: 要一次資料確認: 保証料一括前払額は元利均等返済型35年の20,620円を採用。元金均等返済型35年は16,373円と返済方式で異なるが、ランクの違いではないため未採用`

### 広島銀行 (`hiroshima`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:08:51+09:00 | 200 | html | <https://www.hirogin.co.jp/service/loan/housing-loan/otoku> | raw/hiroshima/otoku.txt (+ raw/hiroshima/otoku.html) |
| 2026-12-10T00:08:57+09:00 | 200 | html | <https://www.hirogin.co.jp/service/loan/housing-loan/super> | raw/hiroshima/super.txt (+ raw/hiroshima/super.html) |
| 2026-12-10T00:08:58+09:00 | 200 | html | <https://www.hirogin.co.jp/rates-loan> | raw/hiroshima/rates.txt (+ raw/hiroshima/rates.html) |
| 2026-12-10T00:09:10+09:00 | rendered | html (rendered) | <https://www.hirogin.co.jp/service/loan/housing-loan/otoku> | raw/hiroshima/otoku.txt (+ raw/hiroshima/otoku.html) |
| 2026-12-10T00:09:56+09:00 | 200 | pdf | <https://www.hirogin.co.jp/service/loan/housing-loan/otoku/super_kinri.pdf> | pdfs/hiroshima/superkinri.pdf (+ raw/hiroshima/superkinri.txt) |
| 2026-12-10T00:10:11+09:00 | 200 | pdf | <https://www.hirogin.co.jp/service/manual/pdf/loan_047.pdf> | pdfs/hiroshima/gaiyo.pdf (+ raw/hiroshima/gaiyo.txt) |
| 2026-12-10T00:10:25+09:00 | 200 | js | <https://www.hirogin.co.jp/inc/js/rates/interest_rates.js> | raw/hiroshima/kinrijs.txt (+ raw/hiroshima/kinrijs.js) |
| 2026-12-10T00:10:33+09:00 | 200 | json | <https://www.hirogin.co.jp/kinri/rates.php> | raw/hiroshima/kinri.txt (+ raw/hiroshima/kinri.json) |
| 2026-12-10T00:11:03+09:00 | 200 | html | <https://www.hirogin.co.jp/service/loan/housing-loan/cancer-security> | raw/hiroshima/danshin.txt (+ raw/hiroshima/danshin.html) |
| 2026-12-10T00:11:06+09:00 | 200 | html | <https://www.hirogin.co.jp/fees/> | raw/hiroshima/fees.txt (+ raw/hiroshima/fees.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/hiroshima/otoku.txt | 2026年12月31日までにお借入れの場合の適用金利です。 |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/hiroshima/super.txt | ※別途借入金額の2.20％(税込)の事務手数料が発生します。 |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/hiroshima/super.txt | ※別途借入金額の2.20％(税込)の事務手数料が発生します。 |
| 変動金利（手数料定額型） / upfront_fee_yen | 55000 | raw/hiroshima/gaiyo.txt | 手数料定額方式：55,000円（消費税込） |
| 変動金利（手数料定額型） / guarantee_upfront_yen_per_million_35y | 9240 | raw/hiroshima/gaiyo.txt | 借入期間 5年 10年 15年 20年 25年 30年 35年 40年 45年 50年 保証料年0.08% 1,932 3,627 5,119 6,413 7,521 8,458 9,240 9,884 10,410 1... |
| 当初3年固定（手数料定額型） / rate_pct | 3.2 | raw/hiroshima/otoku.txt | 適用 金利 / 3年 / 年4.70% / 年▲ （マイナス） 1.50％ / 年3.20％ |
| 当初3年固定（手数料定額型） / upfront_fee_yen | 55000 | raw/hiroshima/gaiyo.txt | 手数料定額方式：55,000円（消費税込） |
| 当初3年固定（手数料定額型） / guarantee_upfront_yen_per_million_35y | 9240 | raw/hiroshima/gaiyo.txt | 借入期間 5年 10年 15年 20年 25年 30年 35年 40年 45年 50年 保証料年0.08% 1,932 3,627 5,119 6,413 7,521 8,458 9,240 9,884 10,410 1... |
| 当初5年固定（手数料定額型） / rate_pct | 3.45 | raw/hiroshima/otoku.txt | 5年 / 年5.00% / 年▲ （マイナス） 1.55％ / 年3.45％ |
| 当初5年固定（手数料定額型） / upfront_fee_yen | 55000 | raw/hiroshima/gaiyo.txt | 手数料定額方式：55,000円（消費税込） |
| 当初5年固定（手数料定額型） / guarantee_upfront_yen_per_million_35y | 9240 | raw/hiroshima/gaiyo.txt | 借入期間 5年 10年 15年 20年 25年 30年 35年 40年 45年 50年 保証料年0.08% 1,932 3,627 5,119 6,413 7,521 8,458 9,240 9,884 10,410 1... |
| 当初10年固定（手数料定額型） / rate_pct | 4.05 | raw/hiroshima/otoku.txt | 10年 / 年5.60% / 年▲ （マイナス） 1.55％ / 年4.05％ |
| 当初10年固定（手数料定額型） / upfront_fee_yen | 55000 | raw/hiroshima/gaiyo.txt | 手数料定額方式：55,000円（消費税込） |
| 当初10年固定（手数料定額型） / guarantee_upfront_yen_per_million_35y | 9240 | raw/hiroshima/gaiyo.txt | 借入期間 5年 10年 15年 20年 25年 30年 35年 40年 45年 50年 保証料年0.08% 1,932 3,627 5,119 6,413 7,521 8,458 9,240 9,884 10,410 1... |
| 一般団信（死亡・高度障害保障） / addon_pct | 0 | raw/hiroshima/gaiyo.txt | 当行指定の団体信用生命保険にご加入いただきます ※保険料は当行が負担します |
| がん保障特約100% / addon_pct | 0 | raw/hiroshima/danshin.html | 上乗せ金利”0％”がん保障、入院保障、女性配偶者のがん保障の保険料は、ひろぎんが負担します！ |
| 入院保障 / addon_pct | 0 | raw/hiroshima/danshin.html | 上乗せ金利”0％”がん保障、入院保障、女性配偶者のがん保障の保険料は、ひろぎんが負担します！ |
| 配偶者女性特約保障（奥さまの保障） / addon_pct | 0 | raw/hiroshima/danshin.html | 上乗せ金利”0％”がん保障、入院保障、女性配偶者のがん保障の保険料は、ひろぎんが負担します！ |
| 三大疾病保障（満44歳以下） / addon_pct | 0.2 | raw/hiroshima/danshin.txt | ●お借入時の年齢が満18歳以上満44歳以下の方は、住宅ローン金利に＋年0.2％、 お借入時の年齢が満45歳以上満50歳以下の方は、住宅ローン金利に＋年0.3％ 上乗せさせていただきます。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 変動金利の最も優遇された適用金利は取得資料に数値テキストがなく、基準金利年3.625%（2026年12月1日現在）のみ確認できたため、変動金利プランのrate_pctはnullとした（お得な金利プランには固定期間終了後の変動金利への基準金利から年▲1.0%の記載のみ）`
- `-- TODO: 要一次資料確認: 手数料定率プランの当初固定金利（3年・5年・10年）の適用金利は、お得な金利プランで2026年12月時点の表示が「--」であり数値がないため、当初10年固定（融資手数料型）のrate_pctはnullとした`
- `-- TODO: 要一次資料確認: 保証料分割払い方式は手数料定額方式で保証料率年0.08%～を融資利率に上乗せする旨があるが申込後に確定するため、guarantee_rate_addonプランとしては未収録し一括払いの9,240円/100万円（35年・年0.08%）を収録した`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は現在のスーパー住宅ローン頁に一部繰上返済手数料無料（インターネットバンキング利用時）の記載があるのみで全額繰上の現行額がなく、各種手数料頁にも住宅ローンの繰上返済手数料の記載がないためnullとした（2024年3月1日現在の金利のご案内PDFには変動金利期間中11,000円の記載があるが現行か不明）`
- `-- TODO: 要一次資料確認: 三大疾病保障の金利上乗せは満18歳以上満44歳以下で年+0.2%、満45歳以上満50歳以下で年+0.3%のため、下限の年+0.2%を収録した`
- `-- TODO: 要一次資料確認: 〈ひろぎん〉住宅ローン「フラット35」はローン金利一覧で基準金利（融資率9割以内・借入期間21年以上で手数料定率タイプ年3.85%／手数料定額タイプ年4.10%等）が確認できるが、本JSONではスーパー住宅ローンを対象としフラット35の全期間固定プランは未収録`

### 常陽銀行 (`joyo`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:08:46+09:00 | 200 | html | <https://www.joyobank.co.jp/personal/loan/jutaku/kinri/> | raw/joyo/kinri.txt (+ raw/joyo/kinri.html) |
| 2026-12-10T00:08:52+09:00 | 200 | html | <https://www.joyobank.co.jp/personal/loan/jutaku/merit/merit4.html> | raw/joyo/danshin.txt (+ raw/joyo/danshin.html) |
| 2026-12-10T00:08:53+09:00 | 200 | html | <https://www.joyobank.co.jp/personal/loan/jutaku/qa/kuriagehensai.html> | raw/joyo/kuriage.txt (+ raw/joyo/kuriage.html) |
| 2026-12-10T00:08:54+09:00 | 200 | html | <https://www.joyobank.co.jp/personal/loan/jutaku/shohiyou.html> | raw/joyo/shohiyou.txt (+ raw/joyo/shohiyou.html) |
| 2026-12-10T00:08:55+09:00 | 200 | html | <https://www.joyobank.co.jp/personal/loan/jutaku/shohin.html> | raw/joyo/shohin.txt (+ raw/joyo/shohin.html) |
| 2026-12-10T00:31:30+09:00 | 200 | html | <https://www.joyobank.co.jp/personal/loan/jutaku/kinri/> | raw/joyo/kinri.txt (+ raw/joyo/kinri.html) |
| 2026-12-10T00:31:30+09:00 | 200 | html | <https://www.joyobank.co.jp/personal/loan/jutaku/merit/merit4.html> | raw/joyo/danshin.txt (+ raw/joyo/danshin.html) |
| 2026-12-10T00:31:31+09:00 | 200 | html | <https://www.joyobank.co.jp/personal/loan/jutaku/qa/kuriagehensai.html> | raw/joyo/kuriage.txt (+ raw/joyo/kuriage.html) |
| 2026-12-10T00:31:32+09:00 | 200 | html | <https://www.joyobank.co.jp/personal/loan/jutaku/shohiyou.html> | raw/joyo/shohiyou.txt (+ raw/joyo/shohiyou.html) |
| 2026-12-10T00:31:33+09:00 | 200 | html | <https://www.joyobank.co.jp/personal/loan/jutaku/shohin.html> | raw/joyo/shohin.txt (+ raw/joyo/shohin.html) |
| 2026-12-10T00:31:35+09:00 | 200 | pdf | <https://www.joyobank.co.jp/personal/loan/jutaku/pdf/jutakuloan_zenkokuhosho_gaiyo.pdf> | pdfs/joyo/gaiyo.pdf (+ raw/joyo/gaiyo.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/joyo/kinri.txt | 2026年12月にお借り入れいただく場合の金利です。金利は原則として毎月見直しを行います。 |
| full_prepay_fee_yen | 22000 | raw/joyo/kuriage.txt | 変動金利 一部繰上返済 ※金額によらず / 5,500円 / 無料 / / 全部繰上返済 / 22,000円 / 取扱いなし |
| 変動金利（融資手数料型） / rate_pct | 1.575 | raw/joyo/kinri.txt | 変動金利型 最大割引後適用金利 1.575%～ |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/joyo/kinri.txt | 住宅ローン取扱手数料として融資金額の2.2％（消費税込）がかかります。 |
| 変動金利（定額手数料型） / rate_pct | 1.575 | raw/joyo/kinri.txt | 変動金利型 最大割引後適用金利 1.575%～ |
| 変動金利（定額手数料型） / upfront_fee_yen | 55000 | raw/joyo/kinri.txt | 銀行事務取扱手数料として55,000円（消費税込）、または住宅ローン取扱手数料として融資金額の2.2％（消費税込）がかかります。 |
| 当初10年固定（融資手数料型） / rate_pct | 3.4 | raw/joyo/kinri.txt | 固定10年 / 年5.200％ / 年3.400％～3.600％ |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/joyo/kinri.txt | 住宅ローン取扱手数料として融資金額の2.2％（消費税込）がかかります。 |
| 当初10年固定（定額手数料型） / rate_pct | 3.4 | raw/joyo/kinri.txt | 固定10年 / 年5.200％ / 年3.400％～3.600％ |
| 当初10年固定（定額手数料型） / upfront_fee_yen | 55000 | raw/joyo/kinri.txt | 銀行事務取扱手数料として55,000円（消費税込）、または住宅ローン取扱手数料として融資金額の2.2％（消費税込）がかかります。 |
| 全期間固定（融資手数料型） / rate_pct | 4.2 | raw/joyo/kinri.txt | 全期間完全固定 / 年6.000％ / 年4.200％～4.400％ |
| 全期間固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/joyo/kinri.txt | 住宅ローン取扱手数料として融資金額の2.2％（消費税込）がかかります。 |
| 全期間固定（定額手数料型） / rate_pct | 4.2 | raw/joyo/kinri.txt | 全期間完全固定 / 年6.000％ / 年4.200％～4.400％ |
| 全期間固定（定額手数料型） / upfront_fee_yen | 55000 | raw/joyo/kinri.txt | 銀行事務取扱手数料として55,000円（消費税込）、または住宅ローン取扱手数料として融資金額の2.2％（消費税込）がかかります。 |
| 一般団信 / addon_pct | 0 | raw/joyo/shohiyou.txt | 団体信用生命保険料 / 死亡・高度障害時に住宅ローンが全額返済となります。 常陽銀行の住宅ローンなら、保険料は常陽銀行が負担します。 |
| がん団信（がん保障特約） / addon_pct | 0.1 | raw/joyo/danshin.txt | がんと診断確定されたら、ローン残高が0円になります！死亡・高度障害に加え、がんと診断確定された場合にも、住宅ローン残高全額が保険金として支払われる特約をご用意！お借入れ金利に年0.1％上乗せすることでご加入いただけます。 |
| ライフサポート団信 / addon_pct | 0.2 | raw/joyo/danshin.txt | ライフサポート団信なら、3大疾病（がん・脳卒中・急性心筋こうそく）保障に加え、全傷病（精神障害を除く）により所定の就業不能状態が12ヶ月を越えて継続した場合にも、住宅ローン残高全額を保険金としてお支払いします！さらに、全... |
| ワイド団信 / addon_pct | 0.3 | raw/joyo/danshin.txt | 通常団信よりも加入しやすくなったワイド団信をご用意！これまで健康上の理由により通常団信に加入できなかった方でもご加入いただける場合があります。（すべての方が加入できるわけではありません）お借入れ金利に年0.3％上乗せする... |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 全国保証付住宅ローン商品概要PDF（jutakuloan_zenkokuhosho_gaiyo.pdf）はヘルパーで取得したがテキスト抽出が空（raw/joyo/gaiyo.txt は1文字）で内容を確認できなかった。めぶき信用保証付の手数料・保証料はHTML資料で確認済み。`
- `-- TODO: 要一次資料確認: 採用した適用金利は全期間重視プランの最大割引時（給与振込等複数条件）の下限であり、割引幅は審査結果や借入内容で決定される。条件を満たさない場合の金利は未収録`
- `-- TODO: 要一次資料確認: 金利一覧の3年固定特別金利キャンペーン・当初3年／5年／15年固定、常陽銀行フラット35およびエコ住宅ローン等の別プランは本タスク対象タイプ（変動・当初10年・全期間固定）のため未収録`

### 足利銀行 (`ashikaga`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:09:45+09:00 | 200 | html | <https://www.ashikagabank.co.jp/loan/rate.html> | raw/ashikaga/kinri.txt (+ raw/ashikaga/kinri.html) |
| 2026-12-10T00:09:46+09:00 | 200 | html | <https://www.ashikagabank.co.jp/loan/rate_next.html> | raw/ashikaga/kinrinext.txt (+ raw/ashikaga/kinrinext.html) |
| 2026-12-10T00:09:47+09:00 | 200 | html | <https://www.ashikagabank.co.jp/tesuryo/loan_tesuryo.html> | raw/ashikaga/tesuryo.txt (+ raw/ashikaga/tesuryo.html) |
| 2026-12-10T00:10:07+09:00 | 200 | html | <https://www.ashikagabank.co.jp/loan/house/kurashijyozu> | raw/ashikaga/nextland.txt (+ raw/ashikaga/nextland.html) |
| 2026-12-10T00:10:08+09:00 | 200 | html | <https://www.ashikagabank.co.jp/loan/house/kurashijyozu_premium.html> | raw/ashikaga/premium.txt (+ raw/ashikaga/premium.html) |
| 2026-12-10T00:10:09+09:00 | 200 | html | <https://www.ashikagabank.co.jp/loan/house/kurashijyozu/detail.html> | raw/ashikaga/nextdetail.txt (+ raw/ashikaga/nextdetail.html) |
| 2026-12-10T00:11:26+09:00 | 200 | html | <https://www.ashikagabank.co.jp/loan/house/kurashijyozu/detail2.html> | raw/ashikaga/nextdetail2.txt (+ raw/ashikaga/nextdetail2.html) |
| 2026-12-10T00:11:53+09:00 | 200 | html | <https://www.ashikagabank.co.jp/loan/house/kurashijyozu/qa.html> | raw/ashikaga/qa.txt (+ raw/ashikaga/qa.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/ashikaga/kinri.txt | ローン金利一覧〈店頭表示金利〉 2026年12月1日現在 |
| full_prepay_fee_yen | 22000 | raw/ashikaga/tesuryo.txt | 全額繰上返済 住宅ローン（保留地やセカンドハウスも含む）・リフォームローン 要件 / 手数料 / 手数料支払時期 / 金利選択型ローンの 固定金利適用期間中の場合 / 44,000円 / 繰上返済時 / 変動金利など上記... |
| 変動金利（暮らし上手NEXT・定額手数料型） / rate_pct | 1.525 | raw/ashikaga/nextland.txt | 変動金利 詳細を見る詳細を閉じる WEB受付金利 年 1.525 ％ |
| 変動金利（暮らし上手NEXT・定額手数料型） / upfront_fee_yen | 55000 | raw/ashikaga/nextdetail.txt | 事務取扱手数料 ： 55,000円（消費税込）をお支払いいただきます。 |
| 当初10年固定（暮らし上手NEXT・定額手数料型） / rate_pct | 3.75 | raw/ashikaga/nextland.txt | この他にも当初5年、10年、20年が選べます。 当初5年：年3.050％ 当初10年：年3.750％ 当初20年：年4.950％ |
| 当初10年固定（暮らし上手NEXT・定額手数料型） / upfront_fee_yen | 55000 | raw/ashikaga/nextdetail.txt | 事務取扱手数料 ： 55,000円（消費税込）をお支払いいただきます。 |
| 全期間固定35年（暮らし上手NEXT全期間固定・定額手数料型） / rate_pct | 4.95 | raw/ashikaga/nextland.txt | 適用金利 お借入期間1年以上10年以内 年3.750% お借入期間11年以上15年以内 年4.200% お借入期間16年以上20年以内 年4.750% お借入期間21年以上35年以内 年4.950% |
| 全期間固定35年（暮らし上手NEXT全期間固定・定額手数料型） / upfront_fee_yen | 55000 | raw/ashikaga/nextdetail2.txt | 事務取扱手数料 ： 55,000円（消費税込）をお支払いいただきます。 |
| 変動金利（暮らし上手プレミアムNEXT・融資手数料型） / upfront_fee_pct | 2.2 | raw/ashikaga/premium.txt | 融資手数料 ： ご融資金額×2.2％（消費税込）をお支払いいただきます。 |
| 当初10年固定（暮らし上手プレミアムNEXT・融資手数料型） / upfront_fee_pct | 2.2 | raw/ashikaga/premium.txt | 融資手数料 ： ご融資金額×2.2％（消費税込）をお支払いいただきます。 |
| 変動金利（暮らし上手・保証料一括前払方式） / upfront_fee_yen | 55000 | raw/ashikaga/tesuryo.txt | 1.住宅ローン 保留地やセカンドハウスも含みます。 / 55,000円 全国保証（株）またはSBI信用保証（株）利用時は、別途保証会社あて手数料がかかります。 |
| 当初10年固定（暮らし上手・保証料一括前払方式） / upfront_fee_yen | 55000 | raw/ashikaga/tesuryo.txt | 1.住宅ローン 保留地やセカンドハウスも含みます。 / 55,000円 全国保証（株）またはSBI信用保証（株）利用時は、別途保証会社あて手数料がかかります。 |
| 全期間固定35年（暮らし上手全期間固定・保証料一括前払方式） / upfront_fee_yen | 55000 | raw/ashikaga/tesuryo.txt | 1.住宅ローン 保留地やセカンドハウスも含みます。 / 55,000円 全国保証（株）またはSBI信用保証（株）利用時は、別途保証会社あて手数料がかかります。 |
| 変動金利（暮らし上手Ⅱ・保証料金利内包方式） / upfront_fee_yen | 55000 | raw/ashikaga/tesuryo.txt | 1.住宅ローン 保留地やセカンドハウスも含みます。 / 55,000円 全国保証（株）またはSBI信用保証（株）利用時は、別途保証会社あて手数料がかかります。 |
| 当初10年固定（暮らし上手Ⅱ・保証料金利内包方式） / upfront_fee_yen | 55000 | raw/ashikaga/tesuryo.txt | 1.住宅ローン 保留地やセカンドハウスも含みます。 / 55,000円 全国保証（株）またはSBI信用保証（株）利用時は、別途保証会社あて手数料がかかります。 |
| カーディフ一般団信 / addon_pct | 0 | raw/ashikaga/nextdetail.txt | 団体信用生命保険 / 当行が指定する団体信用生命保険にご加入いただきます。保険料は当行が負担いたします。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 暮らし上手プレミアムNEXTの変動金利・当初10年固定の2026年12月適用金利は商品ページに明記がなく、金利一覧の店頭表示金利（範囲）のみのためrate_pctはnullとした。なお当初3年固定は2026年12月30日までに新たにお借入れいただく場合の適用金利としてカーディフ一般団信1.050%・8つの疾病保障ベーシック1.100%と明記されているが、本タスク指定の金利タイプ外のため未収録`
- `-- TODO: 要一次資料確認: 住宅ローン「暮らし上手」（保証料一括前払方式）および「暮らし上手Ⅱ」（保証料金利内包方式）の2026年12月適用金利はローン金利一覧〈店頭表示金利〉の範囲のみで、WEB受付金利等の明記が取得資料になかったためrate_pctはnullとした。店頭表示金利の下限を適用金利としては採用していない`
- `-- TODO: 要一次資料確認: 保証料一括前払方式の保証料額（返済期間35年・借入100万円あたり）の料金表ページは取得時点で404となり取得できなかったためguarantee_upfront_yen_per_million_35yはnullとした`
- `-- TODO: 要一次資料確認: 保証料金利内包方式（暮らし上手Ⅱ）の金利上乗せ幅（年%）の明記が取得資料になかったためguarantee_rate_addon_pctはnullとした。金利一覧の店頭表示金利の範囲差からの換算は推測のため採用していない`
- `-- TODO: 要一次資料確認: 住宅ローン「暮らし上手」（全期間固定金利型）はローン金利一覧で保証料方式のsuffixがなく、保証料一括前払方式への分類と適用金利は商品概要説明書等で未確認のためrate_pctと保証料額はnullとした`
- `-- TODO: 要一次資料確認: 団信特約（8つの疾病保障ベーシック・保障プラス50・保障プラス100・連生がん保障付団信）の金利上乗せ幅は取得資料に明記がなかったためaddon_pctはnullとした。プレミアムNEXT当初3年固定では一般団信1.050%とベーシック1.100%で差0.05%相当だが、上乗せ幅としての明記がないため採用していない`
- `-- TODO: 要一次資料確認: 暮らし上手・暮らし上手Ⅱに別途の保証会社手数料（商品により1件55,000円の一般説明あり）が必要かは商品概要で確認できず、upfront_fee_yenはローン関係手数料一覧の住宅ローン事務手数料55,000円のみとした`
- `-- TODO: 要一次資料確認: 当初3年・5年・20年固定、フラット35およびすまい・るパッケージ等は本タスク指定の金利タイプ外のため未収録。暮らし上手プレミアムNEXTに全期間固定金利型の掲載はローン金利一覧になかった`

### 群馬銀行 (`gunma`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:10:30+09:00 | 200 | html | <https://www.gunmabank.co.jp/kinri/jutaku3.html> | raw/gunma/kinri.txt (+ raw/gunma/kinri.html) |
| 2026-12-10T00:10:34+09:00 | 200 | html | <https://www.gunmabank.co.jp/kojin/kariru/jutaku/course-shinki.html> | raw/gunma/course.txt (+ raw/gunma/course.html) |
| 2026-12-10T00:10:35+09:00 | 200 | html | <https://www.gunmabank.co.jp/kojin/kariru/jutaku/lineup/plan> | raw/gunma/plan.txt (+ raw/gunma/plan.html) |
| 2026-12-10T00:10:36+09:00 | 200 | html | <https://www.gunmabank.co.jp/tesuryo/> | raw/gunma/tesuryo.txt (+ raw/gunma/tesuryo.html) |
| 2026-12-10T00:11:32+09:00 | 200 | html | <https://www.gunmabank.co.jp/kojin/kariru/jutaku/lineup/koteikinri> | raw/gunma/kotei.txt (+ raw/gunma/kotei.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/gunma/kinri.txt | 新規お借入利率（2026年12月にお借入れの場合） |
| full_prepay_fee_yen | 5500 | raw/gunma/plan.txt | / 一部繰上返済手数料 / 全額繰上返済手数料 / 変動金利期間中 / 5,500円 （消費税含む） / 5,500円 （消費税含む） / |
| 変動金利（全期間重視コース・保証料一括前払方式） / rate_pct | 1.645 | raw/gunma/course.txt | 全期間重視コース お借入時からご完済までの全期間の金利を重視するコース。 期間中、ずーっと店頭金利から 年2.230％差引いた金利が適用されます。 2026年12月にお借入れした場合の当初適用金利 変動金利 / 年1.6... |
| 変動金利（全期間重視コース・保証料一括前払方式） / upfront_fee_yen | 55000 | raw/gunma/plan.txt | 保証取扱手数料として、55,000円（消費税含む）をお支払いいただきます。 |
| 変動金利（全期間重視コース・保証料一括前払方式） / guarantee_upfront_yen_per_million_35y | 5154 | raw/gunma/plan.txt | （例）ご融資金額100万円あたりの保証料金額 ご融資期間 / 保証料 / 10年 / 2,136円～14,952円 / 20年 / 3,710円～25,964円 / 25年 / 4,315円～30,204円 / 30年 ... |
| 変動金利（全期間重視コース・保証料銀行払方式） / rate_pct | 1.645 | raw/gunma/course.txt | 全期間重視コース お借入時からご完済までの全期間の金利を重視するコース。 期間中、ずーっと店頭金利から 年2.230％差引いた金利が適用されます。 2026年12月にお借入れした場合の当初適用金利 変動金利 / 年1.6... |
| 変動金利（全期間重視コース・保証料銀行払方式） / upfront_fee_yen | 55000 | raw/gunma/plan.txt | 保証取扱手数料として、55,000円（消費税含む）をお支払いいただきます。 |
| 変動金利（全期間重視コース・保証料銀行払方式） / guarantee_rate_addon_pct | 0.05 | raw/gunma/plan.txt | 別途、保証料はいただきません。ただし、適用するご融資利率は保証料一括前払方式の金利に年0.05％～年0.35％上乗せした利率となります。 |
| 固定金利10年（当初期間重視コース・保証料一括前払方式） / rate_pct | 3 | raw/gunma/course.txt | 当初期間重視コース お借入時から固定金利期間終了時までの当初金利を重視するコース。 期間別に下記の金利を適用いたします。 当初適用金利 固定金利3年 / 年2.150% / 固定金利5年 / 年2.425% / 固定金利... |
| 固定金利10年（当初期間重視コース・保証料一括前払方式） / upfront_fee_yen | 55000 | raw/gunma/plan.txt | 保証取扱手数料として、55,000円（消費税含む）をお支払いいただきます。 |
| 固定金利10年（当初期間重視コース・保証料一括前払方式） / guarantee_upfront_yen_per_million_35y | 5154 | raw/gunma/plan.txt | （例）ご融資金額100万円あたりの保証料金額 ご融資期間 / 保証料 / 10年 / 2,136円～14,952円 / 20年 / 3,710円～25,964円 / 25年 / 4,315円～30,204円 / 30年 ... |
| 固定金利10年（当初期間重視コース・保証料銀行払方式） / rate_pct | 3 | raw/gunma/course.txt | 当初期間重視コース お借入時から固定金利期間終了時までの当初金利を重視するコース。 期間別に下記の金利を適用いたします。 当初適用金利 固定金利3年 / 年2.150% / 固定金利5年 / 年2.425% / 固定金利... |
| 固定金利10年（当初期間重視コース・保証料銀行払方式） / upfront_fee_yen | 55000 | raw/gunma/plan.txt | 保証取扱手数料として、55,000円（消費税含む）をお支払いいただきます。 |
| 固定金利10年（当初期間重視コース・保証料銀行払方式） / guarantee_rate_addon_pct | 0.05 | raw/gunma/plan.txt | 別途、保証料はいただきません。ただし、適用するご融資利率は保証料一括前払方式の金利に年0.05％～年0.35％上乗せした利率となります。 |
| 全期間固定金利型・通常（保証料一括前払方式） / rate_pct | 6.15 | raw/gunma/course.txt | 全期間固定金利型 通常 / 年6.150% / ZEH住宅 ・ZEH-M LCCM住宅 / 年6.050% / お借入れ期間中に変動金利、一定期間固定金利への変更はできません。 ※全期間固定金利型住宅ローンの詳しい商品概... |
| 全期間固定金利型・通常（保証料一括前払方式） / upfront_fee_yen | 55000 | raw/gunma/kotei.txt | 保証取扱手数料として、55,000円（消費税含む）をお支払いいただきます。 |
| 全期間固定金利型・通常（保証料一括前払方式） / guarantee_upfront_yen_per_million_35y | 5154 | raw/gunma/kotei.txt | （例）ご融資金額100万円あたりの保証料金額 ご融資期間 / 保証料 / 10年 / 2,136円～14,952円 / 20年 / 3,710円～25,964円 / 25年 / 4,315円～30,204円 / 30年 ... |
| 全期間固定金利型・通常（保証料銀行払方式） / rate_pct | 6.15 | raw/gunma/course.txt | 全期間固定金利型 通常 / 年6.150% / ZEH住宅 ・ZEH-M LCCM住宅 / 年6.050% / お借入れ期間中に変動金利、一定期間固定金利への変更はできません。 ※全期間固定金利型住宅ローンの詳しい商品概... |
| 全期間固定金利型・通常（保証料銀行払方式） / upfront_fee_yen | 55000 | raw/gunma/kotei.txt | 保証取扱手数料として、55,000円（消費税含む）をお支払いいただきます。 |
| 全期間固定金利型・通常（保証料銀行払方式） / guarantee_rate_addon_pct | 0.05 | raw/gunma/kotei.txt | 別途、保証料はいただきません。ただし、適用するご融資利率は保証料一括前払方式の金利に年0.05％～年0.35％上乗せした利率となります。 |
| 一般団信 / addon_pct | 0 | raw/gunma/plan.txt | 当行指定の団体信用生命保険にご加入いただきます。団体信用生命保険にご加入いただけない場合は、本ローンは利用できません(保険料は不要です)。 |
| ガン保障特約付住宅ローン / addon_pct | 0.05 | raw/gunma/kinri.txt | ※ガン保障恃約付住宅ローンは、上記金利に年0.05%上乗せさせていただきます。 |
| 夫婦連生団信付住宅ローン / addon_pct | 0.2 | raw/gunma/kinri.txt | ※夫婦連生団信付住宅ローンは、上記金利に年0.20%上乗せさせていただきます。 |
| 夫婦連生ガン団信付住宅ローン / addon_pct | 0.25 | raw/gunma/kinri.txt | ※夫婦連生ガン団信付住宅ローンは、上記金利に年0.25%上乗せさせていただきます。 |
| 3大疾病プラス5ワイド保障付住宅ローン / addon_pct | 0.3 | raw/gunma/kinri.txt | ※「3大疾病プラス5」ワイド保障付住宅ローン・ライフサポート団信付住宅ローン・ワイド団信付住宅ローンは、上記金利に年0.30％上乗せさせていただきます。 |
| ライフサポート団信付住宅ローン / addon_pct | 0.3 | raw/gunma/kinri.txt | ※「3大疾病プラス5」ワイド保障付住宅ローン・ライフサポート団信付住宅ローン・ワイド団信付住宅ローンは、上記金利に年0.30％上乗せさせていただきます。 |
| ワイド団信付住宅ローン / addon_pct | 0.3 | raw/gunma/kinri.txt | ※「3大疾病プラス5」ワイド保障付住宅ローン・ライフサポート団信付住宅ローン・ワイド団信付住宅ローンは、上記金利に年0.30％上乗せさせていただきます。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 保証料銀行払方式（保証料金利上乗せ型）の上乗せ幅は年0.05％～年0.35％の幅があり審査結果により異なるため下限0.05％を収録。2026年12月金利一覧の銀行払方式表示金利は一括前払方式比+0.20％（変動1.845％・固定10年3.200％・全期間固定6.350％）であり実際の上乗せ幅は要確認`
- `-- TODO: 要一次資料確認: 全期間固定金利型のZEH住宅・ZEH-M・LCCM住宅向け金利 年6.050％（保証料一括前払方式）は住宅の性能条件付き優遇のため通常 年6.150％を収録`
- `-- TODO: 要一次資料確認: 商品概要説明書PDFは公式商品ページ（金利選択プラン・全期間固定金利型）および金利一覧ページにPDFリンクがなく店頭説明書とされているため取得できず。保証料・手数料・繰上返済手数料の根拠は公式商品詳細HTMLページおよび手数料一覧ページで代替`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は変動金利期間中の窓口 5,500円（消費税含む）を収録。手数料一覧ページにインターネットバンキングによる住宅ローン全額繰上返済はできませんと明記がありネット料金はない`

### 八十二長野銀行（旧 八十二銀行） (`hachijuni`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:10:35+09:00 | 200 | html | <https://bank.82group.jp/other/kinri/interest_rate_on_loan.html> | raw/hachijuni/kinri.txt (+ raw/hachijuni/kinri.html) |
| 2026-12-10T00:10:36+09:00 | 200 | html | <https://bank.82group.jp/kojin/kariru/jutaku> | raw/hachijuni/jutaku.txt (+ raw/hachijuni/jutaku.html) |
| 2026-12-10T00:10:37+09:00 | 200 | html | <https://bank.82group.jp/kojin/kariru/jutaku/lineup/shippei.html> | raw/hachijuni/shippei.txt (+ raw/hachijuni/shippei.html) |
| 2026-12-10T00:10:38+09:00 | 200 | pdf | <https://bank.82group.jp/instructions/0143/pdf/explain_loan_07_202601.pdf> | pdfs/hachijuni/gaiyou.pdf (+ raw/hachijuni/gaiyou.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/hachijuni/kinri.txt | 表示されている金利は、【2026年12月9日】にお借入れいただいた場合です。 |
| full_prepay_fee_yen | 33000 | raw/hachijuni/gaiyou.txt | ○全額繰上返済を行う際は３３，０００円（消費税等込）の手数料をいただきます。 |
| 変動金利型（保証料外枠方式） / rate_pct | 1.5 | raw/hachijuni/jutaku.txt | 変動金利型 年 1.50 %〜 |
| 変動金利型（保証料外枠方式） / upfront_fee_yen | 22000 | raw/hachijuni/gaiyou.txt | ○銀行事務取扱手数料 ：２２，０００円（消費税等込） |
| 変動金利型（保証料外枠方式） / guarantee_upfront_yen_per_million_35y | 10293 | raw/hachijuni/gaiyou.txt | ３５年 10,293 円 ～ 41,216 円 8,171 円 ～ 32,730 円 |
| 変動金利型（保証料内枠方式） / rate_pct | 1.5 | raw/hachijuni/jutaku.txt | 変動金利型 年 1.50 %〜 |
| 変動金利型（保証料内枠方式） / upfront_fee_yen | 22000 | raw/hachijuni/gaiyou.txt | ○銀行事務取扱手数料 ：２２，０００円（消費税等込） |
| 変動金利型（保証料内枠方式） / guarantee_rate_addon_pct | 0.1 | raw/hachijuni/gaiyou.txt | 保証料はお借入利率に年０．１～０．４％上乗せさせていただきます。 |
| 固定金利選択型10年（保証料外枠方式） / rate_pct | 3.5 | raw/hachijuni/jutaku.txt | 固定金利選択型 固定10年 年 3.50 %〜 |
| 固定金利選択型10年（保証料外枠方式） / upfront_fee_yen | 22000 | raw/hachijuni/gaiyou.txt | ○銀行事務取扱手数料 ：２２，０００円（消費税等込） |
| 固定金利選択型10年（保証料外枠方式） / guarantee_upfront_yen_per_million_35y | 10293 | raw/hachijuni/gaiyou.txt | ３５年 10,293 円 ～ 41,216 円 8,171 円 ～ 32,730 円 |
| 固定金利選択型10年（保証料内枠方式） / rate_pct | 3.5 | raw/hachijuni/jutaku.txt | 固定金利選択型 固定10年 年 3.50 %〜 |
| 固定金利選択型10年（保証料内枠方式） / upfront_fee_yen | 22000 | raw/hachijuni/gaiyou.txt | ○銀行事務取扱手数料 ：２２，０００円（消費税等込） |
| 固定金利選択型10年（保証料内枠方式） / guarantee_rate_addon_pct | 0.1 | raw/hachijuni/gaiyou.txt | 保証料はお借入利率に年０．１～０．４％上乗せさせていただきます。 |
| 全期間固定金利型20年超～40年以内（保証料外枠方式） / rate_pct | 4.05 | raw/hachijuni/jutaku.txt | 全期間固定金利型 20年超～40年以内 年 4.05 %〜 |
| 全期間固定金利型20年超～40年以内（保証料外枠方式） / upfront_fee_yen | 22000 | raw/hachijuni/gaiyou.txt | ○銀行事務取扱手数料 ：２２，０００円（消費税等込） |
| 全期間固定金利型20年超～40年以内（保証料外枠方式） / guarantee_upfront_yen_per_million_35y | 10293 | raw/hachijuni/gaiyou.txt | ３５年 10,293 円 ～ 41,216 円 8,171 円 ～ 32,730 円 |
| 全期間固定金利型20年超～40年以内（保証料内枠方式） / rate_pct | 4.05 | raw/hachijuni/jutaku.txt | 全期間固定金利型 20年超～40年以内 年 4.05 %〜 |
| 全期間固定金利型20年超～40年以内（保証料内枠方式） / upfront_fee_yen | 22000 | raw/hachijuni/gaiyou.txt | ○銀行事務取扱手数料 ：２２，０００円（消費税等込） |
| 全期間固定金利型20年超～40年以内（保証料内枠方式） / guarantee_rate_addon_pct | 0.1 | raw/hachijuni/gaiyou.txt | 保証料はお借入利率に年０．１～０．４％上乗せさせていただきます。 |
| 一般団信 / addon_pct | 0 | raw/hachijuni/gaiyou.txt | ○ご加入いただきます（保険料当行負担）。 |
| ガン保障プラン / addon_pct | 0.1 | raw/hachijuni/shippei.txt | ガン保障プラン 上乗せ金利：+0.1% |
| 3大疾病＋5つの重度慢性疾患保障プラン / addon_pct | 0.2 | raw/hachijuni/shippei.txt | 3大疾病＋5つの重度慢性疾患保障プラン 上乗せ金利：+0.2% |
| 全疾病保障プラン / addon_pct | 0.3 | raw/hachijuni/shippei.txt | 全疾病保障プラン 上乗せ金利：+0.3% |
| 全疾病保障ベーシックプラン / addon_pct | 0 | raw/hachijuni/shippei.txt | 全疾病保障ベーシックプラン 上乗せ金利：なし |
| 夫婦連生ガン保障プラン / addon_pct | 0.4 | raw/hachijuni/shippei.txt | 夫婦連生ガン保障プラン 上乗せ金利：+0.4% |
| ワイド団信（引受条件緩和型プラン） / addon_pct | 0.3 | raw/hachijuni/shippei.txt | 引受条件緩和型プラン （ワイド団信） 上乗せ金利：+0.3% |

**未取得・要確認**

- `-- TODO: 要一次資料確認: upfront_fee_yenは銀行事務取扱手数料22,000円のみ（保証会社事務取扱手数料33,000円は別途。合計55,000円を単一数値として引用できる資料は取得できなかった）`
- `-- TODO: 要一次資料確認: 保証料外枠の35年・100万円あたりは元利均等最低10,293円を採用（元金均等最低は8,171円）`

### 北洋銀行 (`hokuyo`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:11:10+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/> | raw/hokuyo/house.txt (+ raw/hokuyo/house.html) |
| 2026-12-10T00:11:31+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/j_jloan.html> | raw/hokuyo/jjloan.txt (+ raw/hokuyo/jjloan.html) |
| 2026-12-10T00:11:31+09:00 | 200 | html | <https://www.hokuyobank.co.jp/rates/> | raw/hokuyo/rates.txt (+ raw/hokuyo/rates.html) |
| 2026-12-10T00:11:32+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/h_guide/cost.html> | raw/hokuyo/cost.txt (+ raw/hokuyo/cost.html) |
| 2026-12-10T00:11:33+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/benri/tesuryo/yushi.html> | raw/hokuyo/tesuryo.txt (+ raw/hokuyo/tesuryo.html) |
| 2026-12-10T00:11:49+09:00 | 200 | pdf | <https://www.hokuyobank.co.jp/pdf/person_loan__h__l_ho_jyuutaku.pdf> | pdfs/hokuyo/gaiyo.pdf (+ raw/hokuyo/gaiyo.txt) |
| 2026-12-10T00:11:51+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/dantai/> | raw/hokuyo/dantai.txt (+ raw/hokuyo/dantai.html) |
| 2026-12-10T00:12:06+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/j_koteispecial_jloan.html> | raw/hokuyo/koteispecial.txt (+ raw/hokuyo/koteispecial.html) |
| 2026-12-10T00:30:38+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/> | raw/hokuyo/house_top.txt (+ raw/hokuyo/house_top.html) |
| 2026-12-10T00:30:52+09:00 | 200 | html | <https://www.hokuyobank.co.jp/rates/> | raw/hokuyo/rates_top.txt (+ raw/hokuyo/rates_top.html) |
| 2026-12-10T00:30:57+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/j_jloan.html> | raw/hokuyo/jloan.txt (+ raw/hokuyo/jloan.html) |
| 2026-12-10T00:31:02+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/h_guide/cost.html> | raw/hokuyo/cost.txt (+ raw/hokuyo/cost.html) |
| 2026-12-10T00:31:20+09:00 | 200 | pdf | <https://www.hokuyobank.co.jp/pdf/person_loan__h__l_ho_jyuutaku.pdf> | pdfs/hokuyo/np_product.pdf (+ raw/hokuyo/np_product.txt) |
| 2026-12-10T00:31:27+09:00 | 200 | pdf | <https://www.hokuyobank.co.jp/pdf/person_loan_house__h__house_SP_alpha.pdf> | pdfs/hokuyo/alpha_product.pdf (+ raw/hokuyo/alpha_product.txt) |
| 2026-12-10T00:31:33+09:00 | 200 | pdf | <https://www.hokuyobank.co.jp/pdf/person_loan_house__h__house_fixedrate.pdf> | pdfs/hokuyo/fixed_product.pdf (+ raw/hokuyo/fixed_product.txt) |
| 2026-12-10T00:31:39+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/dantai/> | raw/hokuyo/dantai_top.txt (+ raw/hokuyo/dantai_top.html) |
| 2026-12-10T00:32:21+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/j_koteispecial_jloan.html> | raw/hokuyo/kotei_special.txt (+ raw/hokuyo/kotei_special.html) |
| 2026-12-10T00:32:26+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/benri/tesuryo/yushi.html> | raw/hokuyo/fee_list.txt (+ raw/hokuyo/fee_list.html) |
| 2026-12-10T00:32:54+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/dantai/s_groupcredit.html> | raw/hokuyo/danshin_general.txt (+ raw/hokuyo/danshin_general.html) |
| 2026-12-10T00:33:23+09:00 | 200 | html | <https://www.hokuyobank.co.jp/person/loan/house/flat35.html> | raw/hokuyo/flat35_top.txt (+ raw/hokuyo/flat35_top.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/hokuyo/rates_top.txt | ほくよう長期安心ローン 金利適用基準日 2026年12月1日現在 |
| full_prepay_fee_yen | 16500 | raw/hokuyo/fee_list.txt | 住宅ローン / 全額繰上返済手数料 / 変動金利 / 16,500円 / |
| 変動金利（ほくよう住宅ローンＮＰ保証口・手数料定額型） / upfront_fee_yen | 27500 | raw/hokuyo/jloan.txt | ①新築・リフォーム / 27,500円 / |
| 固定金利特約3年（ほくようスペシャル住宅ローンα・手数料定額型） / rate_pct | 1.35 | raw/hokuyo/house_top.txt | ほくようスペシャル住宅ローンα 固定金利特約3年 年1.35% |
| 固定金利特約3年（ほくようスペシャル住宅ローンα・手数料定額型） / upfront_fee_yen | 27500 | raw/hokuyo/jloan.txt | ①新築・リフォーム / 27,500円 / |
| 固定金利特約5年（ほくようスペシャル住宅ローンα・手数料定額型） / rate_pct | 2.35 | raw/hokuyo/house_top.txt | ほくようスペシャル住宅ローンα 固定金利特約3年 年1.35% 固定金利特約期間終了後も完済まで 店頭基準金利から 年▲1.50% 固定金利特約5年 年2.35% |
| 固定金利特約5年（ほくようスペシャル住宅ローンα・手数料定額型） / upfront_fee_yen | 27500 | raw/hokuyo/jloan.txt | ①新築・リフォーム / 27,500円 / |
| 固定金利特約10年（ほくようスペシャル住宅ローンα・手数料定額型） / rate_pct | 2.75 | raw/hokuyo/house_top.txt | ほくようスペシャル住宅ローンα 固定金利特約3年 年1.35% 固定金利特約期間終了後も完済まで 店頭基準金利から 年▲1.50% 固定金利特約5年 年2.35% 固定金利特約期間終了後も完済まで 店頭基準金利から 年▲... |
| 固定金利特約10年（ほくようスペシャル住宅ローンα・手数料定額型） / upfront_fee_yen | 27500 | raw/hokuyo/jloan.txt | ①新築・リフォーム / 27,500円 / |
| 固定金利特約3年（ほくようスペシャル住宅ローンα定率型・手数料定率型） / rate_pct | 1 | raw/hokuyo/house_top.txt | ほくようスペシャル住宅ローンα定率型 固定金利特約3年※1 年1.00% |
| 固定金利特約3年（ほくようスペシャル住宅ローンα定率型・手数料定率型） / upfront_fee_pct | 1.1 | raw/hokuyo/jloan.txt | 融資金額×1.10％または2.20％（消費税込） |
| 固定金利特約5年（ほくようスペシャル住宅ローンα定率型・手数料定率型） / rate_pct | 1.91 | raw/hokuyo/house_top.txt | ほくようスペシャル住宅ローンα定率型 固定金利特約3年※1 年1.00% 固定金利特約期間終了後も完済まで 店頭基準金利から 年▲1.50% 固定金利特約5年※1 年1.91% |
| 固定金利特約5年（ほくようスペシャル住宅ローンα定率型・手数料定率型） / upfront_fee_pct | 2.2 | raw/hokuyo/jloan.txt | 融資金額×1.10％または2.20％（消費税込） |
| 固定金利特約10年（ほくようスペシャル住宅ローンα定率型・手数料定率型） / rate_pct | 2.32 | raw/hokuyo/house_top.txt | ほくようスペシャル住宅ローンα定率型 固定金利特約3年※1 年1.00% 固定金利特約期間終了後も完済まで 店頭基準金利から 年▲1.50% 固定金利特約5年※1 年1.91% 固定金利特約期間終了後も完済まで 店頭基準... |
| 固定金利特約10年（ほくようスペシャル住宅ローンα定率型・手数料定率型） / upfront_fee_pct | 2.2 | raw/hokuyo/jloan.txt | 融資金額×1.10％または2.20％（消費税込） |
| 全期間固定金利（ほくよう固定スペシャル住宅ローン・手数料定額型） / rate_pct | 3.9 | raw/hokuyo/house_top.txt | ほくよう固定スペシャル住宅ローン 全期間固定金利 年3.90% |
| 全期間固定金利（ほくよう固定スペシャル住宅ローン・手数料定額型） / upfront_fee_yen | 27500 | raw/hokuyo/kotei_special.txt | ①新築・リフォーム / 27,500円 / |
| 一般団信（第二地銀協統一団信・死亡・高度障害保障） / addon_pct | 0 | raw/hokuyo/jloan.txt | 当行の指定する団体信用生命保険のいずれかに加入できること。（団体信用生命保険料は当行が負担します）。 |
| 八大疾病保障付団信 / addon_pct | 0 | raw/hokuyo/dantai_top.txt | 八大疾病保障付団信 死亡・高度障害に三大疾病特約（がん・急性心筋梗塞・脳卒中）、さらに五つの重度疾病特約 （糖尿病・高血圧性疾患・慢性腎不全・肝疾患・慢性膵炎）がセットになった団信です。 金利上乗せなし！ |
| 11疾病団信 / addon_pct | 0 | raw/hokuyo/house_top.txt | ※1α定率型の固定金利特約3年・5年は第二地銀協統一団信（死亡・高度障がい保障）、八大疾病団信、11疾病団信の金利です。ほくよう住実団信および全傷病団信は年0.10%、お借入時年齢が満51歳以上満61歳未満の場合で11疾... |
| 11疾病団信（お借入時年齢が満51歳以上満61歳未満） / addon_pct | 0.15 | raw/hokuyo/house_top.txt | お借入時年齢が満51歳以上満61歳未満の場合で11疾病団信の場合は年0.15%（全傷病団信の場合は年0.40%） |
| がん保障付団信（住宅ローン店頭基準金利適用時） / addon_pct | 0.2 | raw/hokuyo/np_product.txt | 「がん保障付団信」加入の場 ８．固定金利特約 合のお借入利率は「住宅ローン店頭基準金利＋年０．２％」 |
| ほくよう住実団信（傷病補償付）（満30歳超） / addon_pct | 0.1 | raw/hokuyo/house_top.txt | ほくよう住実団信および全傷病団信は年0.10% |
| 全傷病団信α（がん先進付）（満30歳超） / addon_pct | 0.1 | raw/hokuyo/house_top.txt | ほくよう住実団信および全傷病団信は年0.10% |
| ハートフル団信（ワイド団信相当） / addon_pct | 0.3 | raw/hokuyo/house_top.txt | ハートフル団信は年0.30%、連生団信は年0.10%、連生がん団信は年0.25%の金利上乗せがございます |
| 連生団信（満30歳超） / addon_pct | 0.1 | raw/hokuyo/house_top.txt | ハートフル団信は年0.30%、連生団信は年0.10%、連生がん団信は年0.25%の金利上乗せがございます |
| 連生がん団信 / addon_pct | 0.25 | raw/hokuyo/house_top.txt | ハートフル団信は年0.30%、連生団信は年0.10%、連生がん団信は年0.25%の金利上乗せがございます |
| 一般団信（死亡・高度障がい保障付団信） / addon_pct | 0 | raw/hokuyo/gaiyo.txt | 次のいずれかの団体信用生命保険にご加入いただきます （保険料は契約者である 当行が負担いたします）。 |
| がん保障特約100%（八大疾病団信標準付帯） / addon_pct | 0 | raw/hokuyo/dantai.txt | 八大疾病保障付団信 死亡・高度障害に三大疾病特約（がん・急性心筋梗塞・脳卒中）、さらに五つの重度疾病特約 （糖尿病・高血圧性疾患・慢性腎不全・肝疾患・慢性膵炎）がセットになった団信です。 金利上乗せなし！ |
| ほくよう住実団信（傷病補償付） / addon_pct | 0.1 | raw/hokuyo/house.txt | 11疾病団信の金利です。ほくよう住実団信および全傷病団信は年0.10%、お借入時年齢が満51歳以上満61歳未満の場合で11疾病団信の場合は年0.15%（全傷病団信の場合は年0.40%）、 |
| 全傷病団信 / addon_pct | 0.1 | raw/hokuyo/house.txt | ほくよう住実団信および全傷病団信は年0.10%、 |
| ハートフル団信 / addon_pct | 0.3 | raw/hokuyo/house.txt | ハートフル団信は年0.30%、連生団信は年0.10%、連生がん団信は年0.25%の金利上乗せがございます。 |
| 連生団信 / addon_pct | 0.1 | raw/hokuyo/house.txt | ハートフル団信は年0.30%、連生団信は年0.10%、連生がん団信は年0.25%の金利上乗せがございます。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 変動金利の新規適用利率。ローン金利一覧では店頭基準金利（変動3.825%・2026年11月10日現在）のみが数値で示され、スペシャル住宅ローンα系については固定特約期間終了後の「店頭基準金利から年▲1.50%」しか確認できなかった。初回に変動金利を選択した場合の最も優遇された適用金利（店頭基準金利からの割引幅）は一次資料で特定できなかったためrate_pctをnullとした。`
- `-- TODO: 要一次資料確認: 保証料の方式。NP保証口商品説明書（2026年11月13日現在）および固定スペシャル住宅ローンの商品内容とも「保証料はお借入金利に含まれ、この中から銀行を通じて保証会社にお支払いいただきます」とあり、保証料の一括前払額（35年・100万円あたり）および金利上乗せ率の商品別表示がないためguarantee_upfront_yen_per_million_35yとguarantee_rate_addon_pctはnullとした。なお商品説明書には「審査によっては、別途前払い保証料を一括でお支払いいただく場合がございます」とあるが金額表はない。`
- `-- TODO: 要一次資料確認: 事務取扱手数料定額型は使途により異なり、新築・リフォーム27,500円、中古は無料、借り換えは49,500円。本JSONでは新規借入（借り換えではない）の代表値として新築・リフォームの27,500円を採用した。`
- `-- TODO: 要一次資料確認: 手数料定率型の1.10%と2.20%の割当て。NP保証口の商品内容には「融資金額×1.10％または2.20％（消費税込）」としかなく、α定率型のパンフレット（PDFテキスト抽出が文字化けしているが判読可能）では新築・中古・リフォームの固定特約3年は1.10%、特約5年・10年は2.20%、借り換えは2.20%と読めた。本JSONではこの割当てを採用したが、クリーンな一次資料での再確認が望ましい。`
- `-- TODO: 要一次資料確認: 金利の基準時点。スペシャル住宅ローンαおよびα定率型の金利は住宅ローントップページ掲載金利（2026年12月10日取得）および受付期間2026年10月1日～2026年12月30日のパンフレットによる。ローン金利一覧の店頭基準金利は「金利適用基準日：2026年11月10日現在」と表示されており、店頭基準金利は毎月見直される旨の記載がある。`
- `-- TODO: 要一次資料確認: 団信の金利上乗せは主にスペシャル住宅ローンα定率型の※1注記（スペシャル金利適用時）による。お借入時年齢が満30歳以下の場合、ほくよう住実団信・全傷病団信・連生団信は金利上乗せがなく、連生がん団信は年0.20%。がん保障付団信の年0.20%はNP保証口商品説明書の注4（住宅ローン店頭基準金利が適用される場合）によるもので、スペシャル金利適用時の上乗せとは異なる可能性がある。ワイド団信に相当するものとしてハートフル団信（健康上の理由で通常の団信に加入できない方を対象）を記載した。`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は変動金利期間中16,500円（融資関係手数料一覧・2026年11月13日現在）を採用した。商品説明書には保証会社に対する手数料（全額繰上最大11,000円を返戻保証料から控除）も別途記載されているが、保証料後払方式では返戻保証料はないため、本JSONでは銀行手数料16,500円のみを記載した。一部繰上返済手数料は0円とホームページに記載がある。`
- `-- TODO: 要一次資料確認: フラット35（ほくよう長期安心ローン）は2026年12月1日現在の金利（融資率9割以下・21年以上35年以下で年3.85%など、新機構団信付）をローン金利一覧で確認した。取扱手数料はWeb申込で融資額×0.33%～0.88%（最低66,000円）、書面申込で×0.66%～1.21%（最低121,000円）と取引条件（ZEH・所定のお取引の有無等）により異なり、金利引下げ条件との対応を一つの資料で特定できなかったため、本JSONのプランには含めていない。全期間固定はほくよう固定スペシャル住宅ローン（年3.90%）を採用した。`

### 七十七銀行 (`shichijushichi`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:12:02+09:00 | 200 | html | <https://www.77bank.co.jp/LP/jutaku_loan> | raw/shichijushichi/lp.txt (+ raw/shichijushichi/lp.html) |
| 2026-12-10T00:12:07+09:00 | 200 | html | <https://www.77bank.co.jp/personal/loan/housing/myhome> | raw/shichijushichi/myhome.txt (+ raw/shichijushichi/myhome.html) |
| 2026-12-10T00:12:08+09:00 | 200 | html | <https://www.77bank.co.jp/personal/loan/housing/insurance/saimuhensai> | raw/shichijushichi/insurance.txt (+ raw/shichijushichi/insurance.html) |
| 2026-12-10T00:12:42+09:00 | 200 | pdf | <https://www.77bank.co.jp/pdf/shouhingaiyou/3-1jyutaku.pdf> | pdfs/shichijushichi/gaiyo.pdf (+ raw/shichijushichi/gaiyo.txt) |
| 2026-12-10T00:12:47+09:00 | 200 | html | <https://www.77bank.co.jp/personal/loan/rate> | raw/shichijushichi/kinri.txt (+ raw/shichijushichi/kinri.html) |
| 2026-12-10T00:13:58+09:00 | 200 | html | <https://www.77bank.co.jp/tesuryo/> | raw/shichijushichi/tesuryo.txt (+ raw/shichijushichi/tesuryo.html) |
| 2026-12-10T00:31:33+09:00 | 200 | html | <https://www.77bank.co.jp/personal/loan/rate/shinkiriyousha.html> | raw/shichijushichi/shinki.txt (+ raw/shichijushichi/shinki.html) |
| 2026-12-10T00:31:39+09:00 | 200 | pdf | <https://www.77bank.co.jp/pdf/kinri/loan/77jutakuloan.pdf> | pdfs/shichijushichi/kinripdf.pdf (+ raw/shichijushichi/kinripdf.txt) |
| 2026-12-10T00:31:50+09:00 | 200 | html | <https://www.77bank.co.jp/personal/loan/housing/pikapika/> | raw/shichijushichi/pika.txt (+ raw/shichijushichi/pika.html) |
| 2026-12-10T00:33:14+09:00 | 200 | html | <https://www.77bank.co.jp/personal/loan/rate/about.html> | raw/shichijushichi/otoku.txt (+ raw/shichijushichi/otoku.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/shichijushichi/kinri.txt | ローン金利一覧（2026年12月3日現在） |
| full_prepay_fee_yen | 0 | raw/shichijushichi/tesuryo.txt | 繰上完済手数料 / / / 融資経過期間 / 5年以内 / 無料 / 5,500円 |
| 変動金利（融資手数料型） / rate_pct | 1.15 | raw/shichijushichi/lp.txt | ＜店頭申込＞年1.200％～（店頭表示金利最大▲2.175％）＜WEB申込＞年1.150％（店頭表示金利最大▲2.225％） |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/shichijushichi/lp.txt | 住宅ローンの案件組成費用として、ご融資金額の2.2%（消費税込）をお支払いいただきます。繰上返済時の返戻はございません |
| 当初10年固定（融資手数料型） / rate_pct | 3.1 | raw/shichijushichi/lp.txt | ＜WEB申込＞◯当初2年間：年2.20％ ◯当初3年間：年2.25％ ◯当初5年間：年2.55％ ◯当初10年間：年3.10％ |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/shichijushichi/lp.txt | 住宅ローンの案件組成費用として、ご融資金額の2.2%（消費税込）をお支払いいただきます。繰上返済時の返戻はございません |
| 変動金利（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/shichijushichi/gaiyo.txt | 通常型：申込１件につき ５５，０００円（消費税込） |
| 変動金利（保証料一括前払い型） / guarantee_upfront_yen_per_million_35y | 15457 | raw/shichijushichi/gaiyo.txt | 保証期間 5年 10年 15年 20年 25年 30年 35年 40年 保証料率 3,457 6,455 9,025 11,178 12,941 14,354 15,457 16,313 |
| 当初10年固定（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/shichijushichi/gaiyo.txt | 通常型：申込１件につき ５５，０００円（消費税込） |
| 当初10年固定（保証料一括前払い型） / guarantee_upfront_yen_per_million_35y | 15457 | raw/shichijushichi/gaiyo.txt | 保証期間 5年 10年 15年 20年 25年 30年 35年 40年 保証料率 3,457 6,455 9,025 11,178 12,941 14,354 15,457 16,313 |
| 変動金利（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/shichijushichi/gaiyo.txt | 通常型：申込１件につき ５５，０００円（消費税込） |
| 変動金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.1 | raw/shichijushichi/gaiyo.txt | 所要資金に対する借入割合等により、０．１０％から０．５０％の保証料率が適用されます |
| 当初10年固定（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/shichijushichi/gaiyo.txt | 通常型：申込１件につき ５５，０００円（消費税込） |
| 当初10年固定（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.1 | raw/shichijushichi/gaiyo.txt | 所要資金に対する借入割合等により、０．１０％から０．５０％の保証料率が適用されます |
| 一般団信 / addon_pct | 0 | raw/shichijushichi/insurance.txt | 一般団信付 住宅ローン 金利上乗せなし |
| ワイド団信 / addon_pct | 0.3 | raw/shichijushichi/insurance.txt | 引受条件緩和型団信 （ワイド団信）付 住宅ローン 金利 +年0.30% |
| 連生団信 / addon_pct | 0.2 | raw/shichijushichi/insurance.txt | 連生団信付 住宅ローン 金利 +年0.20% |
| がん保障特約付 / addon_pct | 0.2 | raw/shichijushichi/insurance.txt | がん保険特約付 住宅ローン 金利 +年0.20% |
| 連生がん団信 / addon_pct | 0.4 | raw/shichijushichi/insurance.txt | 連生がん団信付 住宅ローン 金利 +年0.40% |
| 3大疾病団信 / addon_pct | 0.3 | raw/shichijushichi/insurance.txt | 3大疾病団信付 住宅ローン 金利 +年0.30% |
| ライフサポート団信（全傷病保障） / addon_pct | 0.35 | raw/shichijushichi/insurance.txt | ライフサポート団信 （全傷病保障）付 住宅ローン 金利 +年0.35% |
| ダブルサポート団信 / addon_pct | 0.35 | raw/shichijushichi/insurance.txt | ダブルサポート団信付 住宅ローン 金利 +年0.35% |

**未取得・要確認**

- `-- TODO: 要一次資料確認: セレクトプラン（通常型）の適用金利（変動金利・当初固定金利）は公式サイトの画像PDF（77jutakuloan.pdf）のみに掲載され、ヘルパーのテキスト抽出では引用可能なテキストが得られなかったため rate_pct は未収録。店頭表示金利（2026年12月3日現在、kinri）は変動金利3.375％・固定10年4.750％`
- `-- TODO: 要一次資料確認: 金利重視プラン（融資手数料型）の適用金利はLPページの「2026年11月2日現在適用中」表示に基づく。2026年12月3日現在kinriの店頭表示金利は変動3.375％・固定2年3.550％・3年3.600％・5年4.150％・10年4.750％とLP記載の基準と同水準であるが、割引適用金利自体の2026年12月付表示は未確認`
- `-- TODO: 要一次資料確認: 全期間固定35年の自社商品は未確認（固定金利型の借入期間は上限25年）。〈七十七〉フラット35の店頭金利はkinriで確認（期間20年超・融資率9割以下3.850％ほか）したが諸費用未取得のためプラン未収録`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料（変動金利期間中、上記以外でのご返済の繰上完済）はインターネットバンキングで融資経過5年以内無料・5年超10年以内3,300円・10年超無料、窓口で5年以内5,500円と手数料一覧にあり、最安の無料（0円）を収録。5年超10年以内・10年超の窓口金額はテキスト抽出では列が判読できなかった`
- `-- TODO: 要一次資料確認: 保証料一括支払方式の保証料表（gaiyo）は保証料率0.15％行が最低ランク（100万円あたり・35年15,457円）として収録。PDFレイアウト抽出で行ラベルがずれていたため、金額が保証料率に比例する関係と「一括支払方式の場合、保証料は0.15％からとなります」の注記で照合した`
- `-- TODO: 要一次資料確認: がん保障特約の区分（がん50％/100％）は保険一覧ページに明記がなく「がん保険特約付住宅ローン 金利+年0.20％」を収録。債務返済支援保険付（金利+年0.20％）・失業信用費用保険付（金利+年0.20％）は団信ではないためdanshin未収録`

### 西日本シティ銀行 (`ncb`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:12:09+09:00 | 200 | html | <https://www.ncbank.co.jp/loan/housing/kenchiku-meijin> | raw/ncb/kenchiku.txt (+ raw/ncb/kenchiku.html) |
| 2026-12-10T00:12:10+09:00 | 200 | html | <https://www.ncbank.co.jp/loan/housing/advance> | raw/ncb/advance.txt (+ raw/ncb/advance.html) |
| 2026-12-10T00:12:11+09:00 | 200 | html | <https://www.ncbank.co.jp/loan/housing/> | raw/ncb/housing.txt (+ raw/ncb/housing.html) |
| 2026-12-10T00:12:12+09:00 | 200 | html | <https://www.ncbank.co.jp/loan/housing/danshin> | raw/ncb/danshin.txt (+ raw/ncb/danshin.html) |
| 2026-12-10T00:12:50+09:00 | 200 | pdf | <https://www.ncbank.co.jp/shohin_setsumei_sho/loan_shohin_pdf/kenchiku_meijin.pdf> | pdfs/ncb/kenchiku_gaiyou.pdf (+ raw/ncb/kenchiku_gaiyou.txt) |
| 2026-12-10T00:20:54+09:00 | 200 | html | <https://www2.ncbank.co.jp/714919.jp/kinri/> | raw/ncb/kinri714.txt (+ raw/ncb/kinri714.html) |
| 2026-12-10T00:21:04+09:00 | rendered | html (rendered) | <https://www2.ncbank.co.jp/714919.jp/kinri/> | raw/ncb/kinri714r.txt (+ raw/ncb/kinri714r.html) |
| 2026-12-10T00:31:41+09:00 | 200 | html | <https://www.ncbank.co.jp/loan/housing/advance-premier/> | raw/ncb/premium.txt (+ raw/ncb/premium.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/ncb/kenchiku.txt | 2026年12月7日～2027年1月8日お借り入れ分の割引金利（年率） |
| full_prepay_fee_yen | 0 | raw/ncb/housing.txt | インターネットバンキングでの繰上返済なら、手数料無料！ |
| 変動金利（保証料一括型） / rate_pct | 1.675 | raw/ncb/kenchiku.txt | 変動金利型 / 保証料一括型 / 1.675％ |
| 変動金利（保証料一括型） / upfront_fee_yen | 55000 | raw/ncb/kenchiku.txt | 事務取扱手数料…55,000円（消費税込） |
| 変動金利（保証料分割型） / rate_pct | 1.675 | raw/ncb/kenchiku.txt | 変動金利型 / 保証料一括型 / 1.675％ |
| 変動金利（保証料分割型） / upfront_fee_yen | 55000 | raw/ncb/kenchiku.txt | 事務取扱手数料…55,000円（消費税込） |
| 変動金利（保証料分割型） / guarantee_rate_addon_pct | 0.2 | raw/ncb/kenchiku.txt | 保証料分割型の場合は保証料一括型のご融資金利に0.2%～0.5%上乗せした金利を適用させていただきます。 |
| 当初10年固定（保証料一括型） / rate_pct | 3.85 | raw/ncb/kenchiku.txt | 10年固定 / 15年固定 / 20年固定 / 保証料 一括型 / 2.95％ / 3.10％ / 3.30％ / 3.85％ |
| 当初10年固定（保証料一括型） / upfront_fee_yen | 55000 | raw/ncb/kenchiku.txt | 事務取扱手数料…55,000円（消費税込） |
| 当初10年固定（保証料分割型） / rate_pct | 3.85 | raw/ncb/kenchiku.txt | 10年固定 / 15年固定 / 20年固定 / 保証料 一括型 / 2.95％ / 3.10％ / 3.30％ / 3.85％ |
| 当初10年固定（保証料分割型） / upfront_fee_yen | 55000 | raw/ncb/kenchiku.txt | 事務取扱手数料…55,000円（消費税込） |
| 当初10年固定（保証料分割型） / guarantee_rate_addon_pct | 0.2 | raw/ncb/kenchiku.txt | 保証料分割型の場合は保証料一括型のご融資金利に0.2%～0.5%上乗せした金利を適用させていただきます。 |
| 全期間固定35年（保証料一括型） / rate_pct | 4.15 | raw/ncb/kenchiku.txt | 30年固定 / 35年固定 / 保証料 一括型 / 3.90％ / 3.90％ / 4.00％ / 4.10％ / 4.15％ |
| 全期間固定35年（保証料一括型） / upfront_fee_yen | 55000 | raw/ncb/kenchiku.txt | 事務取扱手数料…55,000円（消費税込） |
| 全期間固定35年（保証料分割型） / rate_pct | 4.15 | raw/ncb/kenchiku.txt | 30年固定 / 35年固定 / 保証料 一括型 / 3.90％ / 3.90％ / 4.00％ / 4.10％ / 4.15％ |
| 全期間固定35年（保証料分割型） / upfront_fee_yen | 55000 | raw/ncb/kenchiku.txt | 事務取扱手数料…55,000円（消費税込） |
| 全期間固定35年（保証料分割型） / guarantee_rate_addon_pct | 0.2 | raw/ncb/kenchiku.txt | 保証料分割型の場合は保証料一括型のご融資金利に0.2%～0.5%上乗せした金利を適用させていただきます。 |
| 一般団信（地銀協一般団信） / addon_pct | 0 | raw/ncb/kenchiku.txt | 当行の指定する保険会社の団体信用生命保険にご加入いただきます。保険料は西日本シティ銀行が負担します。 |
| 11疾病団信（生活習慣病団信α〈がん先進30付〉） / addon_pct | 0.1 | raw/ncb/kenchiku.txt | 「11疾病団信」（生活習慣病団信α〈がん先進30付〉）または「三大疾病団信プラス」、「がん保障特約付リビング・ニーズ特約付団体信用生命保険」を選択される場合は0.1％上乗せされた金利が適用されます。 |
| 三大疾病団信プラス / addon_pct | 0.1 | raw/ncb/kenchiku.txt | 「11疾病団信」（生活習慣病団信α〈がん先進30付〉）または「三大疾病団信プラス」、「がん保障特約付リビング・ニーズ特約付団体信用生命保険」を選択される場合は0.1％上乗せされた金利が適用されます。 |
| がん保障特約付リビング・ニーズ特約付団体信用生命保険 / addon_pct | 0.1 | raw/ncb/kenchiku.txt | 「11疾病団信」（生活習慣病団信α〈がん先進30付〉）または「三大疾病団信プラス」、「がん保障特約付リビング・ニーズ特約付団体信用生命保険」を選択される場合は0.1％上乗せされた金利が適用されます。 |
| 3大疾病保障特約付リビング・ニーズ特約付団体信用生命保険 / addon_pct | 0.2 | raw/ncb/kenchiku.txt | 「3大疾病保障特約付リビング・ニーズ特約付団体信用生命保険」を選択される場合は0.2％ |
| 団体信用就業不能保障保険および3大疾病保障特約付リビング・ニーズ特約付団体信用生... / addon_pct | 0.3 | raw/ncb/kenchiku.txt | 「団体信用就業不能保障保険および3大疾病保障特約付リビング・ニーズ特約付団体信用生命保険」を選択される場合は0.3％ |
| 連生団信 / addon_pct | 0.15 | raw/ncb/danshin.txt | 連生団信の場合、通常のローン適用金利に年0.15%上乗せいたします。 |
| 連生がん団信 / addon_pct | 0.3 | raw/ncb/danshin.txt | 連生がん団信の場合、通常のローン適用金利に年0.30%上乗せいたします。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: NCB住宅ローン アドバンス（融資手数料型・変動金利、実行金額×2.200%）は表示日が2026年10月1日現在で2026年12月適用の金利表を確認できず未収録。ページ見出しの変動金利年1.440%～とアドバンス～プレミアページ中の適用金利年1.525%で数値が異なり、2026年12月時点の適用金利は要確認。アドバンス～プレミア（年収700万円以上・公務員限定、融資手数料型）は変動金利が2026年11月30日までのお借入分との注記があり2026年12月適用の変動金利を確認できないため未収録`
- `-- TODO: 要一次資料確認: 保証料一括型の保証料（返済期間35年・借入100万円あたり）は公式ページに例示がなく（1,000万円・20年で148,100円～592,400円の例のみ）、guarantee_upfront_yen_per_million_35yはnullとした`
- `-- TODO: 要一次資料確認: 建築名人のエコ優遇（全期間0.10％金利割引）およびミックス型金利の割引（変動50％以上で固定金利部分年0.1％割引）は条件付きの追加割引のため標準の割引金利表には含めていない`
- `-- TODO: 要一次資料確認: ワイド団信の金利上乗せ幅は団信ページに明記がなく（その他団信は店舗へ問い合わせとの注記のみ）、addon_pctはnullとした`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料（変動金利期間中）は住宅ローントップの「インターネットバンキングでの繰上返済なら、手数料無料！」を採用し0円とした。窓口手数料は商品概要説明書PDF（2019年10月1日現在）で11,000円と記載され、建築名人ページ自体には繰上返済手数料の明記がないため要確認`

### 伊予銀行 (`iyo`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:12:52+09:00 | 200 | html | <https://www.iyobank.co.jp/kinri-gaikokukawasesoba-market/monthly/kojinloankinri.html> | raw/iyo/kinri.txt (+ raw/iyo/kinri.html) |
| 2026-12-10T00:12:56+09:00 | 200 | html | <https://www.iyobank.co.jp/kariru/marugoto/marugoto-danshin/> | raw/iyo/danshin.txt (+ raw/iyo/danshin.html) |
| 2026-12-10T00:12:57+09:00 | 200 | html | <https://www.iyobank.co.jp/tesuryo/kojinloan.html> | raw/iyo/tesuryo.txt (+ raw/iyo/tesuryo.html) |
| 2026-12-10T00:12:58+09:00 | 200 | html | <https://www.iyobank.co.jp/kariru/marugoto/marugoto-gaiyou.html> | raw/iyo/gaiyo.txt (+ raw/iyo/gaiyo.html) |
| 2026-12-10T00:13:29+09:00 | 200 | html | <https://www.iyobank.co.jp/kariru/marugoto/> | raw/iyo/marugoto.txt (+ raw/iyo/marugoto.html) |
| 2026-12-10T00:13:56+09:00 | 200 | html | <https://www.iyobank.co.jp/kariru/marugoto/dankaikinri.html> | raw/iyo/dankai.txt (+ raw/iyo/dankai.html) |
| 2026-12-10T00:14:17+09:00 | 200 | html | <https://www.iyobank.co.jp/sp/jyutaku_lp/cp/> | raw/iyo/hendoulp.txt (+ raw/iyo/hendoulp.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/iyo/kinri.txt | 個人ローン金利一覧 2026年12月1日現在 住宅ローン（新規ご融資利率） |
| full_prepay_fee_yen | 5500 | raw/iyo/tesuryo.txt | 全額繰上返済 / 変動金利期間中 / - / 5,500円 / |
| 変動金利（新変動金利型・融資手数料型） / rate_pct | 1.25 | raw/iyo/kinri.txt | 1.新変動金利型 / 2026.11.1～2026.11.30 / 2026.12.1～2026.12.31 / 新変動金利型 / 1.25%～ / 1.25%～ / |
| 変動金利（新変動金利型・融資手数料型） / upfront_fee_pct | 1.1 | raw/iyo/kinri.txt | 新変動金利利用料（税込） / お借り入れ額×1.1％ / |
| 変動金利（新変動金利型・融資手数料型） / upfront_fee_yen | 55000 | raw/iyo/gaiyo.txt | 手数料 / 55,000円（税込）およびその他の諸費用等が必要になります。 ※「HOME」アプリを事前審査からご利用の場合は33,000円（税込）となります。 ※「新変動金利型」「段階金利型」をご利用の場合、別途利用料が... |
| 変動金利（新変動金利型・融資手数料型） / guarantee_rate_addon_pct | 0.1 | raw/iyo/gaiyo.txt | 保証料 / 「保証料分割払い方式」 ※ご融資利率に保証料率年0.1%を上乗せいたします。 |
| 当初10年固定（段階金利型Bプラン・融資手数料型） / rate_pct | 3.34 | raw/iyo/kinri.txt | 2.段階金利型 金利プラン / 2026.10.15～2026.11.14 / 2026.11.15～2026.12.14 / Aプラン / Bプラン / 特別プラン / Aプラン / Bプラン / 特別プラン / 当初... |
| 当初10年固定（段階金利型Bプラン・融資手数料型） / upfront_fee_pct | 2.2 | raw/iyo/kinri.txt | 段階金利利用料（税込） / お借り入れ額×1.1％ / お借り入れ額×2.2％ / 無料 / お借り入れ額×1.1％ / お借り入れ額×2.2％ / 無料 / |
| 当初10年固定（段階金利型Bプラン・融資手数料型） / upfront_fee_yen | 55000 | raw/iyo/gaiyo.txt | 手数料 / 55,000円（税込）およびその他の諸費用等が必要になります。 ※「HOME」アプリを事前審査からご利用の場合は33,000円（税込）となります。 ※「新変動金利型」「段階金利型」をご利用の場合、別途利用料が... |
| 当初10年固定（段階金利型Bプラン・融資手数料型） / guarantee_rate_addon_pct | 0.1 | raw/iyo/gaiyo.txt | 保証料 / 「保証料分割払い方式」 ※ご融資利率に保証料率年0.1%を上乗せいたします。 |
| 当初10年固定（変動固定選択型10年固定・特別金利） / rate_pct | 2.9 | raw/iyo/kinri.txt | 3.変動固定選択型（2026.12.31まで特別金利キャンペーン実施中） 金利プラン / 2026.11.1～2026.11.30 / 2026.12.1～2026.12.31 / 3年固定 / 5年固定 / 10年固定... |
| 当初10年固定（変動固定選択型10年固定・特別金利） / upfront_fee_yen | 55000 | raw/iyo/gaiyo.txt | 手数料 / 55,000円（税込）およびその他の諸費用等が必要になります。 ※「HOME」アプリを事前審査からご利用の場合は33,000円（税込）となります。 ※「新変動金利型」「段階金利型」をご利用の場合、別途利用料が... |
| 当初10年固定（変動固定選択型10年固定・特別金利） / guarantee_rate_addon_pct | 0.1 | raw/iyo/gaiyo.txt | 保証料 / 「保証料分割払い方式」 ※ご融資利率に保証料率年0.1%を上乗せいたします。 |
| 全期間固定35年（全期間固定金利型） / rate_pct | 4.7 | raw/iyo/kinri.txt | 5.全期間固定金利型 まるごと住宅ローンワイド / 金利プラン / 2026.11.1～2026.11.30 / 2026.12.1～2026.12.31 / 全期間固定金利型 / 新規お借り入れ / 15年固定 / 4... |
| 全期間固定35年（全期間固定金利型） / upfront_fee_yen | 55000 | raw/iyo/gaiyo.txt | 手数料 / 55,000円（税込）およびその他の諸費用等が必要になります。 ※「HOME」アプリを事前審査からご利用の場合は33,000円（税込）となります。 ※「新変動金利型」「段階金利型」をご利用の場合、別途利用料が... |
| 全期間固定35年（全期間固定金利型） / guarantee_rate_addon_pct | 0.1 | raw/iyo/gaiyo.txt | 保証料 / 「保証料分割払い方式」 ※ご融資利率に保証料率年0.1%を上乗せいたします。 |
| 一般団信 / addon_pct | 0 | raw/iyo/danshin.txt | 一般団信 70歳まで加入できる！上乗せ金利なしで基本の保障 死亡・所定の高度障害状態、医師の診断書等で保険会社に余命6ヶ月以内と判断された場合に、住宅ローンの残額を保障します。 加入可能年齢：満70歳以下 上乗せ金利：な... |
| がん団信プラス（がん保障100%） / addon_pct | 0 | raw/iyo/danshin.txt | がん団信プラス がんのリスクに備えたい方に 死亡・所定の高度障害状態、医師の診断書等で保険会社に余命6ヶ月以内と判断された時の保障に加えて、がん（所定の悪性新生物）と診断確定されたら、住宅ローンの残額を保障、100万円の... |
| 生活習慣病団信α / addon_pct | 0.1 | raw/iyo/danshin.txt | 生活習慣病団信α 生活習慣病のリスクに備えたい方に 死亡・所定の高度障害状態、医師の診断書等で保険会社に余命6ヶ月以内と判断された時の保障に加えて、充実したがん保障と入院保障が受けられます。 加入可能年齢：満50歳以下 ... |
| 全傷病団信α / addon_pct | 0.2 | raw/iyo/danshin.txt | 全傷病団信α すべての病気※やけがに備えたい方に 死亡・所定の高度障害状態、医師の診断書等で保険会社に余命6ヶ月以内と判断された時の保障に加えて、すべての病気※やけがの保障が受けられます。 ※精神障がいを除きます。 加入... |
| 連生がん団信 / addon_pct | 0.25 | raw/iyo/danshin.txt | 連生がん団信 連帯債務で、ご夫婦どちらも保障を厚くしたいとお考えの方に ご夫婦で住宅ローンを借りる場合（連帯債務）で、ご夫婦のどちらかが死亡・所定の高度障害状態、医師の診断書等で保険会社に余命6ヶ月以内と判断された場合、... |
| ワイド団信 / addon_pct | 0.3 | raw/iyo/danshin.txt | ワイド団信 健康に不安のある方・持病をお持ちの方に 従来の団信よりも、引受条件が緩和された団信のことです。 健康上の理由でこれまで団信のご加入できなかった方でも、ご加入いただける可能性があります。 加入可能年齢：満69歳... |
| 連生団信 / addon_pct | 0.2 | raw/iyo/danshin.txt | 連生団信 70歳まで加入できる！ご夫婦等どちらにも基本の保障を ご夫婦等で住宅ローンを借りる場合（連帯債務）で、ご夫婦等のどちらかが死亡・所定の高度障害状態、医師の診断書等で保険会社に余命6ケ月以内と判断された場合に、住... |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 段階金利型にはAプラン（当初10年3.42%～・利用料1.1%）と特別プラン（3.50%～・利用料無料）もあり、今回は最も低いBプランを収録したが、各プランの適用条件の詳細は取得資料に明記されていない`
- `-- TODO: 要一次資料確認: 変動固定選択型で変動金利を選択した場合の2026年12月適用金利は金利一覧に数値がなく基準金利3.50%のみ確認できたため、変動金利は新変動金利型1.25%を収録した`
- `-- TODO: 要一次資料確認: 手数料はHOMEアプリを事前審査から利用する場合33,000円（税込）となる条件付き割引があるが、標準額55,000円を収録した`
- `-- TODO: 要一次資料確認: 商品パンフレットPDF（hendoukotei/shinhendou）は抽出テキストが文字化けしmanifest未登録のため引用根拠に使用できず、HTMLの商品概要で代替した`

### 中国銀行 (`chugoku`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:13:27+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/rate> | raw/chugoku/kinri.txt (+ raw/chugoku/kinri.html) |
| 2026-12-10T00:13:45+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/lineup/hendo/use/> | raw/chugoku/use.txt (+ raw/chugoku/use.html) |
| 2026-12-10T00:13:49+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/lineup/danshin/> | raw/chugoku/danshin.txt (+ raw/chugoku/danshin.html) |
| 2026-12-10T00:13:53+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/hensai/fee/> | raw/chugoku/hensai_fee.txt (+ raw/chugoku/hensai_fee.html) |
| 2026-12-10T00:13:56+09:00 | 200 | html | <https://www.chugin.co.jp/personal/product-overview/> | raw/chugoku/gaiyo_list.txt (+ raw/chugoku/gaiyo_list.html) |
| 2026-12-10T00:14:37+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/> | raw/chugoku/top.txt (+ raw/chugoku/top.html) |
| 2026-12-10T00:29:37+09:00 | 200 | pdf | <https://www.chugin.co.jp/up_load_files/personal/product-overview/quick_jutaku.pdf> | pdfs/chugoku/gaiyo_teigaku.pdf (+ raw/chugoku/gaiyo_teigaku.txt) |
| 2026-12-10T00:30:00+09:00 | 200 | pdf | <https://www.chugin.co.jp/up_load_files/personal/product-overview/quick_jutaku.pdf> | pdfs/chugoku/gaiyo_teigaku.pdf (+ raw/chugoku/gaiyo_teigaku.txt) |
| 2026-12-10T00:30:56+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/> | raw/chugoku/housing.txt (+ raw/chugoku/housing.html) |
| 2026-12-10T00:31:04+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/hensai/fee/> | raw/chugoku/hensai_fee.txt (+ raw/chugoku/hensai_fee.html) |
| 2026-12-10T00:31:04+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/lineup/danshin/> | raw/chugoku/danshin.txt (+ raw/chugoku/danshin.html) |
| 2026-12-10T00:31:05+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/lineup/> | raw/chugoku/lineup.txt (+ raw/chugoku/lineup.html) |
| 2026-12-10T00:31:05+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/fee/> | raw/chugoku/fee.txt (+ raw/chugoku/fee.html) |
| 2026-12-10T00:31:05+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/rate/> | raw/chugoku/kinri.txt (+ raw/chugoku/kinri.html) |
| 2026-12-10T00:31:23+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/rate/tsuki/> | raw/chugoku/tsuki.txt (+ raw/chugoku/tsuki.html) |
| 2026-12-10T00:31:23+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/lineup/kotei/> | raw/chugoku/kotei.txt (+ raw/chugoku/kotei.html) |
| 2026-12-10T00:31:23+09:00 | 200 | html | <https://www.chugin.co.jp/personal/service/housingloan/lineup/hendo/> | raw/chugoku/hendo.txt (+ raw/chugoku/hendo.html) |
| 2026-12-10T00:32:16+09:00 | 200 | html | <https://www.chugin.co.jp/rate_fee/rate/loan/> | raw/chugoku/loanrate.txt (+ raw/chugoku/loanrate.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/chugoku/kinri.txt | 下記の金利は、2026年12月にお借入れいただく場合の金利です。（金利は毎月見直します。） |
| full_prepay_fee_yen | 55000 | raw/chugoku/hensai_fee.txt | 繰上返済金額 300万円以上 / 55,000円(※1) / |
| 変動金利（6か月固定・融資手数料型） / rate_pct | 1.35 | raw/chugoku/housing.txt | 期間金利変動（6か月固定） / 手数料定率タイプ年1.35%～ |
| 変動金利（6か月固定・融資手数料型） / upfront_fee_pct | 2.2 | raw/chugoku/kinri.txt | 取扱手数料：ご融資額×2.20%+33,000円(最低143,000円) |
| 当初3年固定（融資手数料型） / rate_pct | 2.25 | raw/chugoku/kinri.txt | 期間金利3年固定 / 年3.90% / 年2.25% / 年1.65% / |
| 当初3年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/chugoku/kinri.txt | 取扱手数料：ご融資額×2.20%+33,000円(最低143,000円) |
| 当初5年固定（融資手数料型） / rate_pct | 2.4 | raw/chugoku/kinri.txt | 期間金利5年固定 / 年4.05% / 年2.40% / |
| 当初5年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/chugoku/kinri.txt | 取扱手数料：ご融資額×2.20%+33,000円(最低143,000円) |
| 当初10年固定（融資手数料型） / rate_pct | 2.7 | raw/chugoku/kinri.txt | 期間金利10年固定 / 年4.35% / 年2.70% / |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/chugoku/kinri.txt | 取扱手数料：ご融資額×2.20%+33,000円(最低143,000円) |
| 全期間固定（融資手数料型） / rate_pct | 3.2 | raw/chugoku/housing.txt | 全期間固定金利 / 手数料定率タイプ年3.20%～ |
| 全期間固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/chugoku/kinri.txt | 取扱手数料：ご融資額×2.20%+33,000円(最低143,000円) |
| 変動金利（6か月固定・手数料定額型） / rate_pct | 1.85 | raw/chugoku/kinri.txt | 期間金利変動（6か月固定） / 年1.85% / 年1.775% / |
| 変動金利（6か月固定・手数料定額型） / upfront_fee_yen | 55000 | raw/chugoku/gaiyo_teigaku.txt | 取扱手数料 1件 55,000円。（消費税等を含みます。） |
| 全期間固定（手数料定額型） / rate_pct | 3.7 | raw/chugoku/kotei.txt | 年3.45% / 年3.70% / |
| 全期間固定（手数料定額型） / upfront_fee_yen | 55000 | raw/chugoku/gaiyo_teigaku.txt | 取扱手数料 1件 55,000円。（消費税等を含みます。） |
| 変動金利（手数料定率タイプ） / rate_pct | 1.6 | raw/chugoku/kinri.txt | 期間金利変動（6か月固定） 手数料定率タイプ / 年3.625% / 年1.60% / 年2.025% / |
| 変動金利（手数料定率タイプ） / upfront_fee_pct | 2.2 | raw/chugoku/kinri.txt | 手数料定率タイプを選択いただくと 取扱手数料：ご融資額×2.20%+33,000円(最低143,000円) |
| 全期間固定（手数料定率タイプ） / rate_pct | 3.45 | raw/chugoku/kinri.txt | 全期間固定金利 / 手数料定率タイプ 年3.45% / 年3.70% / |
| 全期間固定（手数料定率タイプ） / upfront_fee_pct | 2.2 | raw/chugoku/kinri.txt | 手数料定率タイプを選択いただくと 取扱手数料：ご融資額×2.20%+33,000円(最低143,000円) |
| 一般団信（リビング・ニーズ特約付） / addon_pct | 0 | raw/chugoku/danshin.txt | 団体信用生命保険の保険料 保険料は、当行が負担します。 |
| がん保障特約付リビング・ニーズ特約付団信 / addon_pct | 0.1 | raw/chugoku/danshin.txt | ※ ただし、ご融資利率については、「通常の住宅ローン金利+年0.1％」となります。 |
| 3大疾病保障特約付リビング・ニーズ特約付団信 / addon_pct | 0.3 | raw/chugoku/danshin.txt | ※ ただし、ご融資利率については、「通常の住宅ローン金利+年0.3%」となります。 |
| 11疾病団信（生活習慣病団信） / addon_pct | 0.2 | raw/chugoku/danshin.txt | ※ ただし、ご融資利率については、「通常の住宅ローン金利+年0.2%」となります。 |
| 就業不能保障特約付団信 / addon_pct | 0.05 | raw/chugoku/danshin.txt | ※ ただし、ご融資利率については、「通常の住宅ローン金利＋年0.05％」となります。 |
| ワイド団信（引受条件緩和型） / addon_pct | 0.3 | raw/chugoku/danshin.txt | ※ ただし、ご融資利率については、「通常の住宅ローン金利+年0.3%」となります。 |
| 夫婦連生団信（一般） / addon_pct | 0.2 | raw/chugoku/danshin.txt | ※ ただし、ご融資利率については、「一般：通常の住宅ローン金利＋年0.2％」、「がん保証付：通常の住宅ローン金利＋年0.35％」となります。 |
| 夫婦連生団信（がん保証付） / addon_pct | 0.35 | raw/chugoku/danshin.txt | ※ ただし、ご融資利率については、「一般：通常の住宅ローン金利＋年0.2％」、「がん保証付：通常の住宅ローン金利＋年0.35％」となります。 |
| 一般団信（リビング・ニーズ特約付団信） / addon_pct | 0 | raw/chugoku/danshin.txt | 団体信用生命保険の保険料 保険料は、当行が負担します。 ※ 団体信用生命保険の種類によっては、ご融資利率に金利の上乗せがあります。 |
| 11疾病団体信用生命保険 / addon_pct | 0.2 | raw/chugoku/danshin.txt | 11疾病団体信用生命保険（リビング・ニーズ特約付・生活習慣病団信） 一般の団体信用生命保険（死亡・高度障害の保障）に加え、「がん」と診断確定された場合、10種類の生活習慣病で入院が継続して180日以上となった場合、住宅ロ... |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 当初3年・5年・10年固定（手数料定率タイプ）の金利引下げ項目（最大年0.25％適用時）の下限2.00％・2.15％・2.45％は資料に直接記載がなく算定値のため、rate_pctには金利表の当初期間適用金利（通常金利）2.25％・2.40％・2.70％を収録した`
- `-- TODO: 要一次資料確認: 手数料定額タイプの適用金利は変動（6か月固定）年1.85％・全期間固定年3.70％の数値が確認できるが、金利表テキスト上でタイプ名ラベルが確認できないため、その対応の確実性は要確認。当初3年・5年・10年固定の手数料定額タイプの金利は金利表に記載がない`
- `-- TODO: 要一次資料確認: 手数料定率タイプの取扱手数料は融資額×2.20%+33,000円（最低143,000円）であり、+33,000円の固定額はupfront_fee_pctに含めていない`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は繰上返済金額300万円以上で55,000円（消費税等を含みます）を収録したが、300万円未満の階層は11,000円で、別途中銀保証（株）分の事務手数料3,300円（300万円未満）があり返戻保証料より控除される旨がある。全額繰上時の金額階層は残高により変わる`
- `-- TODO: 要一次資料確認: 機構買取型住宅ローン（フラット35）は金利ページで手数料定率タイプ21年以上35年以内・融資割合9割以内年3.85％、手数料定額タイプ年4.07％等が確認できるが、本JSONではクイック住宅ローンを対象としフラット35のプランは未収録`

### 北陸銀行 (`hokuriku`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:13:18+09:00 | 200 | html | <https://www.hokugin.co.jp/loan/jyutaku/> | raw/hokuriku/jyutaku.txt (+ raw/hokuriku/jyutaku.html) |
| 2026-12-10T00:13:21+09:00 | 200 | html | <https://www.hokugin.co.jp/kinri/> | raw/hokuriku/kinri.txt (+ raw/hokuriku/kinri.html) |
| 2026-12-10T00:13:33+09:00 | 200 | html | <https://www.hokugin.co.jp/kinri/jyutaku_loan.html> | raw/hokuriku/kinri_jyutaku.txt (+ raw/hokuriku/kinri_jyutaku.html) |
| 2026-12-10T00:13:34+09:00 | 200 | html | <https://www.hokugin.co.jp/loan/jyutaku/jyutaku_hokuriku.html> | raw/hokuriku/jyutaku_hokuriku.txt (+ raw/hokuriku/jyutaku_hokuriku.html) |
| 2026-12-10T00:13:35+09:00 | 200 | html | <https://www.hokugin.co.jp/loan/jyutaku/jyutaku_teiritu_hokuriku.html> | raw/hokuriku/teiritu_hokuriku.txt (+ raw/hokuriku/teiritu_hokuriku.html) |
| 2026-12-10T00:13:48+09:00 | 200 | html | <https://www.hokugin.co.jp/loan/jyutaku/danshin/> | raw/hokuriku/danshin.txt (+ raw/hokuriku/danshin.html) |
| 2026-12-10T00:13:49+09:00 | 200 | html | <https://www.hokugin.co.jp/loan/jyutaku/cost.html> | raw/hokuriku/cost.txt (+ raw/hokuriku/cost.html) |
| 2026-12-10T00:13:50+09:00 | 200 | html | <https://www.hokugin.co.jp/loan/jyutaku/download.html> | raw/hokuriku/download.txt (+ raw/hokuriku/download.html) |
| 2026-12-10T00:14:03+09:00 | 200 | pdf | <https://www.hokugin.co.jp/data/product_gaiyo/index_loan_jloan.pdf> | pdfs/hokuriku/gaiyou.pdf (+ raw/hokuriku/gaiyou.txt) |
| 2026-12-10T00:14:38+09:00 | 200 | pdf | <https://www.hokugin.co.jp/data/product_gaiyo/index_loan_jloan_teiritu.pdf> | pdfs/hokuriku/gaiyou_teiritu.pdf (+ raw/hokuriku/gaiyou_teiritu.txt) |
| 2026-12-10T00:32:21+09:00 | 200 | html | <https://www.hokugin.co.jp/loan/jyutaku/jyutaku_hokuriku.html> | raw/hokuriku/jyutaku_hokuriku.txt (+ raw/hokuriku/jyutaku_hokuriku.html) |
| 2026-12-10T00:32:26+09:00 | 200 | html | <https://www.hokugin.co.jp/loan/jyutaku/jyutaku_teiritu_hokuriku.html> | raw/hokuriku/teiritu_hokuriku.txt (+ raw/hokuriku/teiritu_hokuriku.html) |
| 2026-12-10T00:32:34+09:00 | 200 | html | <https://www.hokugin.co.jp/loan/jyutaku/danshin/> | raw/hokuriku/danshin_top.txt (+ raw/hokuriku/danshin_top.html) |
| 2026-12-10T00:32:37+09:00 | 200 | html | <https://www.hokugin.co.jp/kinri/> | raw/hokuriku/kinri_top.txt (+ raw/hokuriku/kinri_top.html) |
| 2026-12-10T00:33:38+09:00 | 200 | html | <https://www.hokugin.co.jp/loan/jyutaku/jyuko/> | raw/hokuriku/flat35.txt (+ raw/hokuriku/flat35.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/hokuriku/kinri_jyutaku.txt | 2026年12月7日現在 住宅ローン |
| full_prepay_fee_yen | 5500 | raw/hokuriku/gaiyou.txt | 全額繰上返済 5,500 円 取り扱いなし |
| 変動金利型（ほくぎん住宅ローン・北陸三県・長野・高山・保証料一括前払い型） / rate_pct | 1.875 | raw/hokuriku/jyutaku_hokuriku.txt | 変動金利型 変動 年1.875％ |
| 変動金利型（ほくぎん住宅ローン・北陸三県・長野・高山・保証料一括前払い型） / upfront_fee_yen | 33000 | raw/hokuriku/jyutaku_hokuriku.txt | 取扱手数料 33,000円（消費税込） |
| 固定金利特約型2年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料一括前払い型... / rate_pct | 1.2 | raw/hokuriku/jyutaku_hokuriku.txt | 固定金利特約型 2年 年1.20％ |
| 固定金利特約型2年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料一括前払い型... / upfront_fee_yen | 33000 | raw/hokuriku/jyutaku_hokuriku.txt | 取扱手数料 33,000円（消費税込） |
| 固定金利特約型3年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料一括前払い型... / rate_pct | 1.3 | raw/hokuriku/jyutaku_hokuriku.txt | 2年 年1.20％ 3年 年1.30％ |
| 固定金利特約型3年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料一括前払い型... / upfront_fee_yen | 33000 | raw/hokuriku/jyutaku_hokuriku.txt | 取扱手数料 33,000円（消費税込） |
| 固定金利特約型5年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料一括前払い型... / rate_pct | 1.85 | raw/hokuriku/jyutaku_hokuriku.txt | 3年 年1.30％ 5年 年1.85％ |
| 固定金利特約型5年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料一括前払い型... / upfront_fee_yen | 33000 | raw/hokuriku/jyutaku_hokuriku.txt | 取扱手数料 33,000円（消費税込） |
| 固定金利特約型10年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料一括前払い... / rate_pct | 2.35 | raw/hokuriku/jyutaku_hokuriku.txt | 5年 年1.85％ 10年 年2.35％ |
| 固定金利特約型10年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料一括前払い... / upfront_fee_yen | 33000 | raw/hokuriku/jyutaku_hokuriku.txt | 取扱手数料 33,000円（消費税込） |
| 変動金利型（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / rate_pct | 1.875 | raw/hokuriku/jyutaku_hokuriku.txt | 変動金利型 変動 年1.875％ |
| 変動金利型（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / upfront_fee_yen | 33000 | raw/hokuriku/jyutaku_hokuriku.txt | 取扱手数料 33,000円（消費税込） |
| 変動金利型（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / guarantee_rate_addon_pct | 0.2 | raw/hokuriku/gaiyou.txt | 【金利内包方式】 • 保証料はお借入金利に含まれます。この場合、お借入金利に年 0.2％上乗せ（※）となりま |
| 固定金利特約型2年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / rate_pct | 1.2 | raw/hokuriku/jyutaku_hokuriku.txt | 固定金利特約型 2年 年1.20％ |
| 固定金利特約型2年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / upfront_fee_yen | 33000 | raw/hokuriku/jyutaku_hokuriku.txt | 取扱手数料 33,000円（消費税込） |
| 固定金利特約型2年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / guarantee_rate_addon_pct | 0.2 | raw/hokuriku/gaiyou.txt | 【金利内包方式】 • 保証料はお借入金利に含まれます。この場合、お借入金利に年 0.2％上乗せ（※）となりま |
| 固定金利特約型3年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / rate_pct | 1.3 | raw/hokuriku/jyutaku_hokuriku.txt | 2年 年1.20％ 3年 年1.30％ |
| 固定金利特約型3年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / upfront_fee_yen | 33000 | raw/hokuriku/jyutaku_hokuriku.txt | 取扱手数料 33,000円（消費税込） |
| 固定金利特約型3年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / guarantee_rate_addon_pct | 0.2 | raw/hokuriku/gaiyou.txt | 【金利内包方式】 • 保証料はお借入金利に含まれます。この場合、お借入金利に年 0.2％上乗せ（※）となりま |
| 固定金利特約型5年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / rate_pct | 1.85 | raw/hokuriku/jyutaku_hokuriku.txt | 3年 年1.30％ 5年 年1.85％ |
| 固定金利特約型5年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / upfront_fee_yen | 33000 | raw/hokuriku/jyutaku_hokuriku.txt | 取扱手数料 33,000円（消費税込） |
| 固定金利特約型5年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型） / guarantee_rate_addon_pct | 0.2 | raw/hokuriku/gaiyou.txt | 【金利内包方式】 • 保証料はお借入金利に含まれます。この場合、お借入金利に年 0.2％上乗せ（※）となりま |
| 固定金利特約型10年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型... / rate_pct | 2.35 | raw/hokuriku/jyutaku_hokuriku.txt | 5年 年1.85％ 10年 年2.35％ |
| 固定金利特約型10年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型... / upfront_fee_yen | 33000 | raw/hokuriku/jyutaku_hokuriku.txt | 取扱手数料 33,000円（消費税込） |
| 固定金利特約型10年（ほくぎん住宅ローン・北陸三県・長野・高山・保証料金利内包型... / guarantee_rate_addon_pct | 0.2 | raw/hokuriku/gaiyou.txt | 【金利内包方式】 • 保証料はお借入金利に含まれます。この場合、お借入金利に年 0.2％上乗せ（※）となりま |
| 固定金利特約型2年（ほくぎん手数料定率型住宅ローン・北陸三県・長野・高山・融資手... / rate_pct | 0.85 | raw/hokuriku/teiritu_hokuriku.txt | 固定金利特約型 2年 年0.85％ |
| 固定金利特約型2年（ほくぎん手数料定率型住宅ローン・北陸三県・長野・高山・融資手... / upfront_fee_pct | 1.1 | raw/hokuriku/teiritu_hokuriku.txt | 取扱手数料 / 2年、 3年固定金利特約型 ご融資金額×1.10％（消費税込） 5年固定金利特約型 ご融資金額×2.20％（消費税込） |
| 固定金利特約型3年（ほくぎん手数料定率型住宅ローン・北陸三県・長野・高山・融資手... / rate_pct | 0.9 | raw/hokuriku/teiritu_hokuriku.txt | 2年 年0.85％ 3年 年0.90％ |
| 固定金利特約型3年（ほくぎん手数料定率型住宅ローン・北陸三県・長野・高山・融資手... / upfront_fee_pct | 1.1 | raw/hokuriku/teiritu_hokuriku.txt | 取扱手数料 / 2年、 3年固定金利特約型 ご融資金額×1.10％（消費税込） 5年固定金利特約型 ご融資金額×2.20％（消費税込） |
| 固定金利特約型5年（ほくぎん手数料定率型住宅ローン・北陸三県・長野・高山・融資手... / rate_pct | 1.41 | raw/hokuriku/teiritu_hokuriku.txt | 3年 年0.90％ 5年 年1.41％ |
| 固定金利特約型5年（ほくぎん手数料定率型住宅ローン・北陸三県・長野・高山・融資手... / upfront_fee_pct | 2.2 | raw/hokuriku/teiritu_hokuriku.txt | 取扱手数料 / 2年、 3年固定金利特約型 ご融資金額×1.10％（消費税込） 5年固定金利特約型 ご融資金額×2.20％（消費税込） |
| 全期間固定35年（フラット35・機構買取型・定額手数料型） / rate_pct | 3.9 | raw/hokuriku/kinri_jyutaku.txt | 返済期間（21年以上） / 3.900% / |
| 全期間固定35年（フラット35・機構買取型・定額手数料型） / upfront_fee_yen | 55000 | raw/hokuriku/flat35.txt | 返済用口座と給与のお受取口座が同一の場合：55,000円（消費税込） |
| 一般団信（カーディフ一般団信、満18歳以上満50歳以下） / addon_pct | 0 | raw/hokuriku/danshin_top.txt | お借入金利に上乗せ / 満18歳以上 満50歳以下 / 金利の上乗せはありません / |
| 8大疾病保障団信（満18歳以上満50歳以下） / addon_pct | 0.2 | raw/hokuriku/cost.txt | 8大疾病保障 / 満18歳以上満50歳以下 / お借入金利に年0.2％加算 / |
| 8大疾病保障団信（満51歳以上満71歳未満） / addon_pct | 0.3 | raw/hokuriku/cost.txt | 満51歳以上満71歳未満 / お借入金利に年0.3％加算 / |
| 全疾病保障団信（満18歳以上満50歳以下） / addon_pct | 0.3 | raw/hokuriku/cost.txt | 全疾病団信保障 / 満18歳以上満50歳以下 / お借入金利に年0.3％加算 / |
| 全疾病保障団信（満51歳以上満71歳未満） / addon_pct | 0.4 | raw/hokuriku/cost.txt | 満51歳以上満71歳未満 / お借入金利に年0.4％加算 / |
| ライフサポート団信制度（地銀協ライフサポート団信） / addon_pct | 0.25 | raw/hokuriku/cost.txt | ライフサポート団信制度 / お借入金利に年0.25％加算 / |
| 一般団信 / addon_pct | 0 | raw/hokuriku/teiritu_hokuriku.txt | カーディフ一般団信 / なし |
| 8大疾病保障団信（満18歳以上50歳以下） / addon_pct | 0.2 | raw/hokuriku/cost.txt | 8大疾病保障 / 満18歳以上満50歳以下 / お借入金利に年0.2％加算 |
| 全疾病保障団信（満18歳以上50歳以下） / addon_pct | 0.3 | raw/hokuriku/cost.txt | 全疾病団信保障 / 満18歳以上満50歳以下 / お借入金利に年0.3％加算 |
| ライフサポート団信制度 / addon_pct | 0.25 | raw/hokuriku/cost.txt | ライフサポート団信制度 / お借入金利に年0.25％加算 |
| 夫婦連生保障（8大疾病保障付に加算・下限） / addon_pct | 0.3 | raw/hokuriku/cost.txt | 夫婦連生保障 / 8大疾病保障付のお借入金利に 年0.3％～0.35％加算 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 保証料一括前払い方式の保証料額（返済期間35年・借入100万円あたり）。商品概要説明書は「保証料額は保証料率表をご参照ください」とあるのみで、かかる諸費用ページの例示は返済期間20年・1,000万円で167,730円（100万円あたり16,773円）の表示にとどまる。保証料一覧PDF（index_loan_hosyo.pdf）の抽出テキストは文字化けしており35年の数値を確実に引用できないため、guarantee_upfront_yen_per_million_35yはnullとした。`
- `-- TODO: 要一次資料確認: 団信の上乗せ金利は商品によって異なる。かかる諸費用ページでは8大疾病保障が満50歳以下年0.2%・満51歳以上年0.3%、全疾病保障が年0.3%・年0.4%、ライフサポート団信制度が年0.25%とあるが、ほくぎん手数料定率型住宅ローンのページでは8大疾病保障団信が満50歳以下上乗せなし・満51歳以上年0.3%、全疾病保障団信が年0.1%・年0.4%、地銀協ライフサポート団信が年0.05%と異なる。本JSONのdanshinはかかる諸費用ページ（一般的なほくぎん住宅ローン向け）の値で年齢帯ごとに記載した。がん保障は8大疾病保障団信に含まれ単独の上乗せ幅の表示はない。`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は変動金利期間中・特約期間以外では窓口5,500円。インターネットバンキングでは一部繰上返済のみ取り扱い、全額繰上返済は取り扱いなしのため、窓口5,500円を採用した。固定金利特約期間中の繰上返済手数料は繰上返済額に応じて22,000円〜44,000円。`
- `-- TODO: 要一次資料確認: 本JSONの金利は北陸三県・長野・高山で新規にご検討のお客さま向けページの金利（給与振込指定者向け）。北海道地区向け・その他地域向けのほくぎん住宅ローンおよび手数料定率型住宅ローンは別ページがあり、金利が異なる可能性がある。`
- `-- TODO: 要一次資料確認: フラット35のその他手数料は返済用口座と給与のお受取口座が同一の場合55,000円、異なる場合110,000円。本JSONでは安い方の55,000円を採用した。フラット35の適用金利は融資率9割以下・返済期間21年以上の年3.900%（融資率9割超は年4.410%）。`

### 十六銀行 (`juroku`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:13:32+09:00 | 200 | html | <https://www.juroku.co.jp/loan/myhome> | raw/juroku/myhome.txt (+ raw/juroku/myhome.html) |
| 2026-12-10T00:13:33+09:00 | 200 | html | <https://www.juroku.co.jp/kinri/loan> | raw/juroku/kinri.txt (+ raw/juroku/kinri.html) |
| 2026-12-10T00:13:34+09:00 | 200 | html | <https://www.juroku.co.jp/personal/loan/myhome/hoken.html> | raw/juroku/danshin.txt (+ raw/juroku/danshin.html) |
| 2026-12-10T00:13:35+09:00 | 200 | html | <https://www.juroku.co.jp/personal/loan/myhome/lineup> | raw/juroku/lineup.txt (+ raw/juroku/lineup.html) |
| 2026-12-10T00:13:46+09:00 | 200 | pdf | <https://www.juroku.co.jp/files/01_003_002.pdf> | pdfs/juroku/gaiyo_std.pdf (+ raw/juroku/gaiyo_std.txt) |
| 2026-12-10T00:13:47+09:00 | 200 | pdf | <https://www.juroku.co.jp/files/01_003_004.pdf> | pdfs/juroku/gaiyo_long.pdf (+ raw/juroku/gaiyo_long.txt) |
| 2026-12-10T00:14:45+09:00 | 200 | html | <https://www.juroku.co.jp/personal/loan/myhome/simulation.html> | raw/juroku/simu.txt (+ raw/juroku/simu.html) |
| 2026-12-10T00:33:12+09:00 | 200 | pdf | <https://www.juroku.co.jp/personal/loan/myhome/get_myhome_kinri_pdf.php> | pdfs/juroku/gaiyo2.pdf (+ raw/juroku/gaiyo2.txt) |
| 2026-12-10T00:33:21+09:00 | 200 | js | <https://www.juroku.co.jp/assets/js/unique/personal_loan_myhome_simulation.js?20250808> | raw/juroku/simjs.txt (+ raw/juroku/simjs.js) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/juroku/myhome.txt | 2026年12月の金利 ※店頭表示金利は毎月見直します WEB契約金利の適用には、事前審査とローン契約をWEB経由で行う必要があります。 |
| full_prepay_fee_yen | 6600 | raw/juroku/lineup.txt | 期前完済手数料 ＜店頭窓口での申込み＞ （税込） 繰上返済元金 / 手数料 / 100万円未満 / 6,600円 / |
| 変動金利（金利引下げプラン・WEB契約金利・保証料一括前払方式） / rate_pct | 1.725 | raw/juroku/myhome.txt | WEB契約金利の適用には、事前審査とローン契約をWEB経由で行う必要があります。 変動金利（全期間優遇型） 店頭表示金利 年3.625%より 最大年▲1.900% 年1.725% |
| 変動金利（金利引下げプラン・WEB契約金利・保証料一括前払方式） / upfront_fee_yen | 33000 | raw/juroku/lineup.txt | 事務取扱手数料33,000円（税込）が必要です。 |
| 変動金利（金利引下げプラン・WEB契約金利・保証料一括前払方式） / guarantee_upfront_yen_per_million_35y | 20660 | raw/juroku/simjs.txt | "30" : 19137, "31" : 19509, "32" : 19816, "33" : 20121, "34" : 20397, "35" : 20660, |
| 当初10年固定（金利引下げプラン・WEB契約金利・Bコース・保証料一括前払方式） / rate_pct | 3.4 | raw/juroku/myhome.txt | 固定金利（10年）（二段階優遇型） 店頭表示金利 年5.75%より 最大年▲2.25%（Aコース） 年3.50% 店頭表示金利 年5.75%より 最大年▲2.35%（Bコース） 年3.40% |
| 当初10年固定（金利引下げプラン・WEB契約金利・Bコース・保証料一括前払方式） / upfront_fee_yen | 33000 | raw/juroku/lineup.txt | 事務取扱手数料33,000円（税込）が必要です。 |
| 当初10年固定（金利引下げプラン・WEB契約金利・Bコース・保証料一括前払方式） / guarantee_upfront_yen_per_million_35y | 20660 | raw/juroku/simjs.txt | "30" : 19137, "31" : 19509, "32" : 19816, "33" : 20121, "34" : 20397, "35" : 20660, |
| 変動金利（金利引下げプラン・店頭契約金利・保証料一括前払方式） / rate_pct | 1.775 | raw/juroku/myhome.txt | 2026年12月の金利 ※店頭表示金利は毎月見直します 変動金利（全期間優遇型） 店頭表示金利 年3.625%より 最大年▲1.850% 年1.775% |
| 変動金利（金利引下げプラン・店頭契約金利・保証料一括前払方式） / upfront_fee_yen | 33000 | raw/juroku/lineup.txt | 事務取扱手数料33,000円（税込）が必要です。 |
| 変動金利（金利引下げプラン・店頭契約金利・保証料一括前払方式） / guarantee_upfront_yen_per_million_35y | 20660 | raw/juroku/simjs.txt | "30" : 19137, "31" : 19509, "32" : 19816, "33" : 20121, "34" : 20397, "35" : 20660, |
| 当初10年固定（金利引下げプラン・店頭契約金利・Bコース・保証料一括前払方式） / rate_pct | 3.45 | raw/juroku/myhome.txt | 固定金利（10年）（二段階優遇型） 店頭表示金利 年5.75%より 最大年▲2.20%（Aコース） 年3.55% 店頭表示金利 年5.75%より 最大年▲2.30%（Bコース） 年3.45% |
| 当初10年固定（金利引下げプラン・店頭契約金利・Bコース・保証料一括前払方式） / upfront_fee_yen | 33000 | raw/juroku/lineup.txt | 事務取扱手数料33,000円（税込）が必要です。 |
| 当初10年固定（金利引下げプラン・店頭契約金利・Bコース・保証料一括前払方式） / guarantee_upfront_yen_per_million_35y | 20660 | raw/juroku/simjs.txt | "30" : 19137, "31" : 19509, "32" : 19816, "33" : 20121, "34" : 20397, "35" : 20660, |
| 全期間固定35年（超長期固定金利住宅ローン・保証料一括前払方式） / rate_pct | 4.115 | raw/juroku/myhome.txt | 全期間固定金利 借入期間11年～35年 年4.115% |
| 全期間固定35年（超長期固定金利住宅ローン・保証料一括前払方式） / upfront_fee_yen | 55000 | raw/juroku/gaiyo_long.txt | 12．事務取扱手数料 事務取扱手数料５５，０００円（税込）が必要です。 |
| 全期間固定35年（超長期固定金利住宅ローン・保証料一括前払方式） / guarantee_upfront_yen_per_million_35y | 20660 | raw/juroku/simjs.txt | "30" : 19137, "31" : 19509, "32" : 19816, "33" : 20121, "34" : 20397, "35" : 20660, |
| 変動金利（金利引下げプラン・WEB契約金利・保証料金利上乗せ方式） / rate_pct | 1.725 | raw/juroku/myhome.txt | WEB契約金利の適用には、事前審査とローン契約をWEB経由で行う必要があります。 変動金利（全期間優遇型） 店頭表示金利 年3.625%より 最大年▲1.900% 年1.725% |
| 変動金利（金利引下げプラン・WEB契約金利・保証料金利上乗せ方式） / upfront_fee_yen | 33000 | raw/juroku/lineup.txt | 事務取扱手数料33,000円（税込）が必要です。 |
| 当初10年固定（金利引下げプラン・WEB契約金利・Bコース・保証料金利上乗せ方式... / rate_pct | 3.4 | raw/juroku/myhome.txt | 固定金利（10年）（二段階優遇型） 店頭表示金利 年5.75%より 最大年▲2.25%（Aコース） 年3.50% 店頭表示金利 年5.75%より 最大年▲2.35%（Bコース） 年3.40% |
| 当初10年固定（金利引下げプラン・WEB契約金利・Bコース・保証料金利上乗せ方式... / upfront_fee_yen | 33000 | raw/juroku/lineup.txt | 事務取扱手数料33,000円（税込）が必要です。 |
| 全期間固定35年（超長期固定金利住宅ローン・保証料金利上乗せ方式） / rate_pct | 4.115 | raw/juroku/myhome.txt | 全期間固定金利 借入期間11年～35年 年4.115% |
| 全期間固定35年（超長期固定金利住宅ローン・保証料金利上乗せ方式） / upfront_fee_yen | 55000 | raw/juroku/gaiyo_long.txt | 12．事務取扱手数料 事務取扱手数料５５，０００円（税込）が必要です。 |
| 変動金利（金利引下げプラン・WEB契約金利・保証料一括前払方式） / rate_pct | 1.725 | raw/juroku/myhome.txt | WEB契約金利の適用には、事前審査とローン契約をWEB経由で行う必要があります。 変動金利（全期間優遇型） 店頭表示金利 年3.625%より 最大年▲1.900% 年1.725% |
| 変動金利（金利引下げプラン・WEB契約金利・保証料一括前払方式） / upfront_fee_yen | 33000 | raw/juroku/lineup.txt | 事務取扱手数料33,000円（税込）が必要です。 |
| 当初10年固定（金利引下げプラン・WEB契約金利・Bコース・保証料一括前払方式） / rate_pct | 3.4 | raw/juroku/myhome.txt | 固定金利（10年）（二段階優遇型） 店頭表示金利 年5.75%より 最大年▲2.25%（Aコース） 年3.50% 店頭表示金利 年5.75%より 最大年▲2.35%（Bコース） 年3.40% |
| 当初10年固定（金利引下げプラン・WEB契約金利・Bコース・保証料一括前払方式） / upfront_fee_yen | 33000 | raw/juroku/lineup.txt | 事務取扱手数料33,000円（税込）が必要です。 |
| 変動金利（金利引下げプラン・店頭契約金利・保証料一括前払方式） / rate_pct | 1.775 | raw/juroku/myhome.txt | 変動金利（全期間優遇型） 店頭表示金利 年3.625%より 最大年▲1.850% 年1.775% |
| 変動金利（金利引下げプラン・店頭契約金利・保証料一括前払方式） / upfront_fee_yen | 33000 | raw/juroku/lineup.txt | 事務取扱手数料33,000円（税込）が必要です。 |
| 当初10年固定（金利引下げプラン・店頭契約金利・Bコース・保証料一括前払方式） / rate_pct | 3.45 | raw/juroku/myhome.txt | 固定金利（10年）（二段階優遇型） 店頭表示金利 年5.75%より 最大年▲2.20%（Aコース） 年3.55% 店頭表示金利 年5.75%より 最大年▲2.30%（Bコース） 年3.45% |
| 当初10年固定（金利引下げプラン・店頭契約金利・Bコース・保証料一括前払方式） / upfront_fee_yen | 33000 | raw/juroku/lineup.txt | 事務取扱手数料33,000円（税込）が必要です。 |
| 全期間固定35年（超長期固定金利住宅ローン・保証料一括前払方式） / rate_pct | 4.115 | raw/juroku/myhome.txt | 全期間固定金利 借入期間11年～35年 年4.115% |
| 全期間固定35年（超長期固定金利住宅ローン・保証料一括前払方式） / upfront_fee_yen | 55000 | raw/juroku/gaiyo_long.txt | 12．事務取扱手数料 事務取扱手数料５５，０００円（税込）が必要です。 |
| 一般団信（地銀協住宅ローン団信一般） / addon_pct | 0 | raw/juroku/danshin.txt | 住宅ローン団体信用生命保険（地銀協住宅ローン団信一般)※「借換え住宅ローン（Ｗｅｂ申込専用）」にはご利用できません。 商品特性 / 最低限の保障でオールインコストを低く抑えたローン金利に上乗せのない団信 / 加入年齢 /... |
| クレディ一般団信プラス / addon_pct | 0 | raw/juroku/danshin.txt | 住宅ローン団体信用生命保険（クレディ一般団信プラス） 商品特性 / 死亡、高度障害保障の基本保障に加え、がん罹患時にがん給付金も受け取れる団信 / 加入年齢 / 借入時満18歳以上、満59歳以下最終完済時満80歳以下 /... |
| がん保障特約付団信（50％保障がん団信） / addon_pct | 0.1 | raw/juroku/danshin.txt | がん保障特約付団体信用生命保険（50％保障がん団信） 商品特性 / 死亡・高度障害保障のみならずわずかなコストで「がん」の罹患に備える団信 / 加入年齢 / 借入時満18歳以上、満50歳以下最終完済時満80歳以下 / 融... |
| がん保障特約付団信（がん団信） / addon_pct | 0.1 | raw/juroku/danshin.txt | がん保障特約付団体信用生命保険（がん団信） 商品特性 / 死亡・高度障害保障のみならずわずかなコストで「がん」の罹患に備える団信 / 加入年齢 / 借入時満18歳以上、満45歳以下最終完済時満80歳以下 / 融資期間 /... |
| 全傷病ライト（長期入院時保障特約付団信） / addon_pct | 0.1 | raw/juroku/danshin.txt | 長期入院時保障特約付団体信用生命保険（全傷病ライト） 商品特性 / 死亡、高度障害の基本保障に加え、様々な病気・けがによる入院保障もある団信 / 加入年齢 / 借入時満18歳以上、満50歳以下最終完済時満80歳以下 / ... |
| 全傷病団信（がん保障特約および長期入院時保障特約付） / addon_pct | 0.15 | raw/juroku/danshin.txt | がん保障特約および長期入院時保障特約付団体信用生命保険（全傷病団信） 商品特性 / がん団信の保障に加え、様々な病気・けがによる入院保障もある保障の充実した団信 / 加入年齢 / 借入時満18歳以上、満45歳以下最終完済... |
| ワイド団信（引受条件緩和型団信） / addon_pct | 0.3 | raw/juroku/danshin.txt | 引受条件緩和型団体信用生命保険（ワイド団信） 商品特性 / 持病のある方でも加入できる可能性のある引受け条件の緩和された団信（引受条件緩和型団信） / 加入年齢 / 借入時満18歳以上、満50歳以下最終完済時満80歳以下... |
| トリガーセブン（7大疾病のみ補償特約付ローン返済支援保険） / addon_pct | 0.3 | raw/juroku/danshin.txt | 7大疾病のみ補償特約付ローン返済支援保険～トリガーセブン～※「借換え住宅ローン（Web申込専用）」にはご利用できません。 商品特性 / 住宅ローン団信の保障に加えて3大疾病「がん・脳卒中・急性心筋梗塞」で所定の状態になっ... |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 保証料後払方式（金利上乗せ方式）の上乗せ幅（年%）が公式資料に数値で記載されていない（金利ページは「保証料相当分が上乗せとなります」のみ）ためguarantee_rate_addon_pctはnullとした。全国保証付住宅ローンの諸費用も未収録（シミュレーションページに「全国保証付住宅ローンは諸費用が異なりますので担当者にご確認ください」）`
- `-- TODO: 要一次資料確認: 金利引下げプランの商品概要説明書PDF（get_myhome_kinri_pdf.php）は画像型でテキスト抽出できなかった（gaiyo2.txt TEXT_CHARS=2）ため、事務取扱手数料33,000円は十六信用保証付住宅ローンの商品案内・商品概要説明書（2026年4月1日現在適用中）に基づく。引下げプラン専用の事務手数料が異なる場合は要修正。なおシミュレーションJSの事務手数料は55,000円表記で相違あり`
- `-- TODO: 要一次資料確認: 全額繰上返済（期前完済）手数料は繰上返済元金による階層制（100万円未満6,600円、100万円以上500万円未満33,000円、500万円以上1,000万円未満44,000円、1,000万円以上55,000円、店頭窓口。期前完済はインターネットバンキング不可）のため最低階層6,600円を収録した`
- `-- TODO: 要一次資料確認: 機構提携型住宅ローン フラット35（金利一覧に2026年12月適用の数値あり）は超長期固定金利住宅ローンとは別商品のため本JSONには収録していない`

### 滋賀銀行 (`shiga`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:15:58+09:00 | 200 | html | <https://www.shigagin.com/rate/loan/> | raw/shiga/kinri.txt (+ raw/shiga/kinri.html) |
| 2026-12-10T00:16:21+09:00 | 200 | html | <https://www.shigagin.com/personal/loan/house/plan/super.html> | raw/shiga/super.txt (+ raw/shiga/super.html) |
| 2026-12-10T00:16:22+09:00 | 200 | html | <https://www.shigagin.com/personal/loan/house/expenses.html> | raw/shiga/expenses.txt (+ raw/shiga/expenses.html) |
| 2026-12-10T00:16:23+09:00 | 200 | html | <https://www.shigagin.com/personal/loan/house/insurance1.html> | raw/shiga/danshin.txt (+ raw/shiga/danshin.html) |
| 2026-12-10T00:16:31+09:00 | 200 | pdf | <https://www.shigagin.com/pdf/loan_super_jutaku.pdf> | pdfs/shiga/setsumei.pdf (+ raw/shiga/setsumei.txt) |
| 2026-12-10T00:17:05+09:00 | 200 | html | <https://mcl.sbk.jp/lp/homeloan/> | raw/shiga/web.txt (+ raw/shiga/web.html) |
| 2026-12-10T00:32:50+09:00 | 200 | html | <https://www.shigagin.com/personal/loan/house/> | raw/shiga/houseTop.txt (+ raw/shiga/houseTop.html) |
| 2026-12-10T00:32:54+09:00 | 200 | html | <https://www.shigagin.com/rate/loan/> | raw/shiga/kinriLoan.txt (+ raw/shiga/kinriLoan.html) |
| 2026-12-10T00:33:00+09:00 | 200 | html | <https://www.shigagin.com/personal/online/catalog.html> | raw/shiga/catalog.txt (+ raw/shiga/catalog.html) |
| 2026-12-10T00:33:11+09:00 | 200 | pdf | <https://www.shigagin.com/pdf/loan_super_jutaku.pdf> | pdfs/shiga/gaiyo.pdf (+ raw/shiga/gaiyo.txt) |
| 2026-12-10T00:33:24+09:00 | 200 | html | <https://www.shigagin.com/personal/loan/house/expenses.html> | raw/shiga/expenses.txt (+ raw/shiga/expenses.html) |
| 2026-12-10T00:33:29+09:00 | 200 | html | <https://www.shigagin.com/personal/loan/house/insurance1.html> | raw/shiga/danshinTop.txt (+ raw/shiga/danshinTop.html) |
| 2026-12-10T00:33:33+09:00 | 200 | html | <https://www.shigagin.com/personal/loan/house/plan/super.html> | raw/shiga/superPlan.txt (+ raw/shiga/superPlan.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/shiga/kinriLoan.txt | 2026年12月01日現在新規借入利率(年利率) |
| full_prepay_fee_yen | 11000 | raw/shiga/expenses.txt | 全額繰上返済手数料 窓口 / 変動金利型 / 借 入 利 用 期 間 / ～３年以内 / 11,000円 / |
| 変動金利（事務取扱手数料定額型・保証料一括前払型） / rate_pct | 1.425 | raw/shiga/kinriLoan.txt | スーパー住宅ローン 事務取扱手数料定額タイプ 金利区分 / 店頭金利 （年利） / 最大引下げ幅 / 最大引下げ後（年利） / 条件 等 / 変動型 （有担保） / 3.575% / 2.15% / 1.425% / |
| 変動金利（事務取扱手数料定額型・保証料一括前払型） / upfront_fee_yen | 55000 | raw/shiga/expenses.txt | 手数料定額型 ： 55,000円（消費税込み） |
| 変動金利（事務取扱手数料定額型・保証料一括前払型） / guarantee_upfront_yen_per_million_35y | 10311 | raw/shiga/superPlan.txt | 【一括前払型】 融資金額100万円あたりの保証料を例示しています ローン実行時に一括してお支払いいただきます。 ＜元利均等返済＞ 期間 / 保証料（円） / 5年 / 2,291円～ / 10年 / 4,274円～ / ... |
| 変動金利（事務取扱手数料定額型・保証料金利内包型） / rate_pct | 1.425 | raw/shiga/kinriLoan.txt | スーパー住宅ローン 事務取扱手数料定額タイプ 金利区分 / 店頭金利 （年利） / 最大引下げ幅 / 最大引下げ後（年利） / 条件 等 / 変動型 （有担保） / 3.575% / 2.15% / 1.425% / |
| 変動金利（事務取扱手数料定額型・保証料金利内包型） / upfront_fee_yen | 55000 | raw/shiga/expenses.txt | 手数料定額型 ： 55,000円（消費税込み） |
| 変動金利（事務取扱手数料定額型・保証料金利内包型） / guarantee_rate_addon_pct | 0.1 | raw/shiga/superPlan.txt | 滋賀保証サービス（株）保証料 保証料率 0.1%～0.4% |
| 変動金利（事務取扱手数料定率型・保証料金利内包型） / upfront_fee_pct | 2.2 | raw/shiga/expenses.txt | 手数料定率型 ： お借入額の2.2％（消費税込み） |
| 変動金利（事務取扱手数料定率型・保証料金利内包型） / guarantee_rate_addon_pct | 0.1 | raw/shiga/superPlan.txt | 滋賀保証サービス（株）保証料 保証料率 0.1%～0.4% |
| 当初10年固定金利選択型（事務取扱手数料定額型・保証料一括前払型） / rate_pct | 3.15 | raw/shiga/kinriLoan.txt | 固定金利選択型10年 （有担保） / 5.3% / 2.15% / 3.15% / |
| 当初10年固定金利選択型（事務取扱手数料定額型・保証料一括前払型） / upfront_fee_yen | 55000 | raw/shiga/expenses.txt | 手数料定額型 ： 55,000円（消費税込み） |
| 当初10年固定金利選択型（事務取扱手数料定額型・保証料一括前払型） / guarantee_upfront_yen_per_million_35y | 10311 | raw/shiga/superPlan.txt | 【一括前払型】 融資金額100万円あたりの保証料を例示しています ローン実行時に一括してお支払いいただきます。 ＜元利均等返済＞ 期間 / 保証料（円） / 5年 / 2,291円～ / 10年 / 4,274円～ / ... |
| 当初10年固定金利選択型（事務取扱手数料定額型・保証料金利内包型） / rate_pct | 3.15 | raw/shiga/kinriLoan.txt | 固定金利選択型10年 （有担保） / 5.3% / 2.15% / 3.15% / |
| 当初10年固定金利選択型（事務取扱手数料定額型・保証料金利内包型） / upfront_fee_yen | 55000 | raw/shiga/expenses.txt | 手数料定額型 ： 55,000円（消費税込み） |
| 当初10年固定金利選択型（事務取扱手数料定額型・保証料金利内包型） / guarantee_rate_addon_pct | 0.1 | raw/shiga/superPlan.txt | 滋賀保証サービス（株）保証料 保証料率 0.1%～0.4% |
| 当初10年固定金利選択型（事務取扱手数料定率型・保証料金利内包型） / upfront_fee_pct | 2.2 | raw/shiga/expenses.txt | 手数料定率型 ： お借入額の2.2％（消費税込み） |
| 当初10年固定金利選択型（事務取扱手数料定率型・保証料金利内包型） / guarantee_rate_addon_pct | 0.1 | raw/shiga/superPlan.txt | 滋賀保証サービス（株）保証料 保証料率 0.1%～0.4% |
| 変動金利（事務手数料定率型・保証料金利内包型） / rate_pct | 1.25 | raw/shiga/kinri.txt | スーパー住宅ローン 事務取扱手数料定率タイプ 金利区分 / 店頭金利 （年利） / 最大引下げ幅 / 最大引下げ後（年利） / 条件 等 / 変動型 （有担保） / 3.575% / 2.325% / 1.25% / |
| 変動金利（事務手数料定率型・保証料金利内包型） / upfront_fee_pct | 2.2 | raw/shiga/expenses.txt | 手数料定率型 ： お借入額の2.2％（消費税込み） |
| 変動金利（事務手数料定率型・保証料金利内包型） / guarantee_rate_addon_pct | 0.1 | raw/shiga/super.txt | 滋賀保証サービス（株）保証料 保証料率 0.1%～0.4% |
| 当初10年固定（事務手数料定率型・保証料金利内包型） / rate_pct | 2.975 | raw/shiga/kinri.txt | 固定金利選択型10年 （有担保） / 5.3% / 2.325% / 2.975% / |
| 当初10年固定（事務手数料定率型・保証料金利内包型） / upfront_fee_pct | 2.2 | raw/shiga/expenses.txt | 手数料定率型 ： お借入額の2.2％（消費税込み） |
| 当初10年固定（事務手数料定率型・保証料金利内包型） / guarantee_rate_addon_pct | 0.1 | raw/shiga/super.txt | 滋賀保証サービス（株）保証料 保証料率 0.1%～0.4% |
| 一般団信（地銀協団信） / addon_pct | 0 | raw/shiga/danshinTop.txt | 保険料は、滋賀銀行が負担します。 |
| 地銀協3大疾病保障特約付団信 / addon_pct | 0.2 | raw/shiga/danshinTop.txt | 「地銀協3大疾病保障特約付団信」：お借入金利に年0.2％上乗せした金利となります。 |
| がん団信プラス入院 / addon_pct | 0.1 | raw/shiga/danshinTop.txt | 「がん団信プラス入院」：お借入金利に年0.1％上乗せした金利となります。 |
| 地銀協8大疾病保障プラン（がん診断一時金付） / addon_pct | 0.25 | raw/shiga/danshinTop.txt | 「地銀協8大疾病保障プラン（がん診断一時金付）」：お借入金利に年0.25％上乗せした金利となります。 |
| 地銀協全傷病保障プラン（がん診断一時金付） / addon_pct | 0.3 | raw/shiga/danshinTop.txt | 「地銀協全傷病保障プラン（がん診断一時金付）」：お借入金利に年0.3％上乗せした金利となります。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 事務取扱手数料定率型は金利内包型のみで表示金利（変動年1.25%・固定10年年2.975%）に保証料が含まれるため、保証料上乗せを除いたrate_pctの絶対値は一次資料に明記されていない`
- `-- TODO: 要一次資料確認: がん保障特約付団信および入院保障付団信の金利上乗せ幅（0%かどうか）の明記が一次資料で確認できなかった。団信ページは3大疾病・がん団信プラス入院・8大疾病・全傷病の上乗せのみ明記し、保険料は滋賀銀行が負担するとある`
- `-- TODO: 要一次資料確認: 全傷病保障の上乗せは団信ページでは年0.3%だがスーパー住宅ローンページでは「地銀協全傷病保障プラン」年0.25%・「＜3大疾病+5つの重度慢性疾患＞保障特約付団信」年0.3%と記載され対応が異なるため、団信ページの年0.3%を収録した`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料（変動金利型・窓口）は借入利用期間により段階的（～3年以内11,000円／3年超10年以内5,500円／10年超無料）のため、借入直後の11,000円を収録した。テレホンバンキングでの全額繰上の記載は確認できなかった`
- `-- TODO: 要一次資料確認: 保証料一括前払額は元利均等返済35年の下限10,311円（保証料率0.1%相当とみられる）を収録。諸費用ページの保証料0.2%の場合の35年20,622円とはランクが異なり、元金均等返済額は未収録`
- `-- TODO: 要一次資料確認: スーパー住宅ローンには全期間固定35年プランは確認できなかった（固定金利選択型は3年・5年・7年・10年）。フラット35（証券化住宅ローン・機構買取型）は金利体系の異なる別商品のためfixed_fullとしては未収録`
- `-- TODO: 要一次資料確認: WEB申込プラン・未来よし等の条件付き金利引下げプランは標準プランに含めず、ローン金利ページのスーパー住宅ローン新規借入利率を採用した。WEB専用借換プランは借換え専用のため対象外`

### 南都銀行 (`nanto`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:15:21+09:00 | 200 | html | <https://www.nantobank.co.jp/kojin/kariru/home/> | raw/nanto/home.txt (+ raw/nanto/home.html) |
| 2026-12-10T00:15:21+09:00 | 200 | html | <https://www.nantobank.co.jp/kinri/> | raw/nanto/kinri_index.txt (+ raw/nanto/kinri_index.html) |
| 2026-12-10T00:15:33+09:00 | 200 | html | <https://www.nantobank.co.jp/kojin/kariru/home/kinri_plan.html> | raw/nanto/kinri_plan.txt (+ raw/nanto/kinri_plan.html) |
| 2026-12-10T00:15:34+09:00 | 200 | html | <https://www.nantobank.co.jp/kinri/loan.html> | raw/nanto/loan_kinri.txt (+ raw/nanto/loan_kinri.html) |
| 2026-12-10T00:15:35+09:00 | 200 | html | <https://www.nantobank.co.jp/kinri/tesuryo/other.html> | raw/nanto/tesuryo_other.txt (+ raw/nanto/tesuryo_other.html) |
| 2026-12-10T00:16:20+09:00 | 200 | html | <https://www.nantobank.co.jp/kojin/kariru/home/select.html> | raw/nanto/gaiyo.txt (+ raw/nanto/gaiyo.html) |
| 2026-12-10T00:16:21+09:00 | 200 | html | <https://www.nantobank.co.jp/kojin/kariru/home/gan.html> | raw/nanto/danshin_gan.txt (+ raw/nanto/danshin_gan.html) |
| 2026-12-10T00:16:22+09:00 | 200 | html | <https://www.nantobank.co.jp/kojin/kariru/home/sandai_sippei.html> | raw/nanto/danshin_sandai.txt (+ raw/nanto/danshin_sandai.html) |
| 2026-12-10T00:16:23+09:00 | 200 | html | <https://www.nantobank.co.jp/kojin/kariru/home/life_support.html> | raw/nanto/danshin_life.txt (+ raw/nanto/danshin_life.html) |
| 2026-12-10T00:17:27+09:00 | 200 | html | <https://www.nantobank.co.jp/kojin/kariru/home/zensippei.html> | raw/nanto/danshin_zen.txt (+ raw/nanto/danshin_zen.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/nanto/kinri_plan.txt | 下記は、令和8年12月お借入時の適用金利です（店頭表示金利は毎月見直しを行います）。 |
| full_prepay_fee_yen | 11000 | raw/nanto/gaiyo.txt | 繰上返済手数料 / 窓口ご利用 （一部・全額） / 変動金利期間中 11,000円（税込） |
| 変動金利（手数料型） / upfront_fee_pct | 2.2 | raw/nanto/gaiyo.txt | ＜手数料型＞ お借入金額×2.2％（税込） |
| 当初10年固定（手数料型） / upfront_fee_pct | 2.2 | raw/nanto/gaiyo.txt | ＜手数料型＞ お借入金額×2.2％（税込） |
| 変動金利（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/nanto/gaiyo.txt | ＜保証料型＞ 55,000円（税込） |
| 当初10年固定（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/nanto/gaiyo.txt | ＜保証料型＞ 55,000円（税込） |
| 変動金利（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/nanto/gaiyo.txt | ＜保証料型＞ 55,000円（税込） |
| 変動金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.15 | raw/nanto/gaiyo.txt | 保証料率はお申込内容や条件により０.１５％、０.２％、０.３％、０.４％のいずれかとさせていただきます。 |
| 当初10年固定（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/nanto/gaiyo.txt | ＜保証料型＞ 55,000円（税込） |
| 当初10年固定（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.15 | raw/nanto/gaiyo.txt | 保証料率はお申込内容や条件により０.１５％、０.２％、０.３％、０.４％のいずれかとさせていただきます。 |
| がん保障特約付団信 / addon_pct | 0.1 | raw/nanto/kinri_plan.txt | がん保障特約付団体信用生命保険の上乗せ金利0.1％を加算したものです |
| 3大疾病保障特約付団信 / addon_pct | 0.2 | raw/nanto/danshin_sandai.txt | また、住宅ローン金利は通常より年0.2％高くなります。 |
| ライフサポート団信付 / addon_pct | 0.3 | raw/nanto/danshin_life.txt | 住宅ローン店頭表示金利に年「0.3％」を上乗せした金利となります。 |
| 全疾病保障付団信 / addon_pct | 0.1 | raw/nanto/danshin_zen.txt | お借入時の年齢が満20歳以上45歳以下 店頭基準金利＋0.1% |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 公式サイトから検証可能な金利データを取得できなかった（スキップ）`
- `-- TODO: 要一次資料確認: 変動金利・10年固定の最大引下げ後適用金利はがん団信付保時（上乗せ0.1%含む）のみ表示され、上乗せを含まない絶対値（変動年1.025%・10年固定年3.20%の計算値）の明記が一次資料にない`
- `-- TODO: 要一次資料確認: 保証料型（一括前払い・金利内包）の最大引下げ後適用金利の絶対値が一次資料に明記されていない（金利プランページは手数料型の場合の金利として表示）`
- `-- TODO: 要一次資料確認: 保証料一括前払いの100万円あたり・35年保証料の明記がなく、融資2000万円・35年315,035円～840,342円の表示のみ（換算値15,751.75円の明記なし）`
- `-- TODO: 要一次資料確認: 一般団信の金利上乗せ幅（0%）を明記した一次資料が取得できなかった`
- `-- TODO: 要一次資料確認: がん保障特約付団信は年齢により年0.2%上乗せの場合がある旨が画像alt等にあり、下限0.1%を収録した`
- `-- TODO: 要一次資料確認: 全疾病保障付団信は46歳以上51歳未満・連生の場合+0.2%で、下限の20歳以上45歳以下+0.1%を収録した`
- `-- TODO: 要一次資料確認: インターネットバンキング利用は一部繰上返済のみ可のため全額繰上返済手数料は窓口11,000円を収録した（ネット8,800円は一部のみ）`
- `-- TODO: 要一次資料確認: ホームローン商品概要説明書PDFは公式サイトで確認できず、商品概要HTML（select.html相当ページ）を使用した。全期間固定35年プランはホームローンには確認できなかった（フラット35は別商品）`

### 百五銀行 (`hyakugo`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:16:22+09:00 | 200 | html | <https://www.hyakugo.co.jp/kinri/loan/> | raw/hyakugo/kinri_loan.txt (+ raw/hyakugo/kinri_loan.html) |
| 2026-12-10T00:16:26+09:00 | 200 | html | <https://www.hyakugo.co.jp/kariru/housing/sumainochikara/> | raw/hyakugo/sumai.txt (+ raw/hyakugo/sumai.html) |
| 2026-12-10T00:16:31+09:00 | 200 | html | <https://www.hyakugo.co.jp/kariru/housing/danshin/> | raw/hyakugo/danshin.txt (+ raw/hyakugo/danshin.html) |
| 2026-12-10T00:16:36+09:00 | 200 | html | <https://www.hyakugo.co.jp/tesuuryou/loan/> | raw/hyakugo/tesuryo_loan.txt (+ raw/hyakugo/tesuryo_loan.html) |
| 2026-12-10T00:16:40+09:00 | 200 | html | <https://www.hyakugo.co.jp/kariru/housing/homeloan105plus/> | raw/hyakugo/zenho.txt (+ raw/hyakugo/zenho.html) |
| 2026-12-10T00:16:44+09:00 | 200 | pdf | <https://www.hyakugo.co.jp/service/img/zh_hl_105_plus.pdf> | pdfs/hyakugo/zenho_gaiyo.pdf (+ raw/hyakugo/zenho_gaiyo.txt) |
| 2026-12-10T00:16:49+09:00 | 200 | pdf | <https://www.hyakugo.co.jp/service/img/hl_sumainochikara.pdf> | pdfs/hyakugo/sumai_gaiyo.pdf (+ raw/hyakugo/sumai_gaiyo.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/hyakugo/kinri_loan.txt | 2026年12月1日現在 |
| full_prepay_fee_yen | 11000 | raw/hyakugo/tesuryo_loan.txt | 固定金利特約期間中以外 全額繰上返済 / お借入れから の経過期間 / お借入日 ～3年未満 / 11,000円 / |
| 百五ホームローン住まいのちから 変動金利（手数料定率型） / rate_pct | 1.7 | raw/hyakugo/sumai.txt | 変動金利 / 年1.70％ |
| 百五ホームローン住まいのちから 変動金利（手数料定率型） / upfront_fee_pct | 2.2 | raw/hyakugo/sumai.txt | 手数料 定率型 / ご融資金額 × 2.20％（税込） / |
| 百五ホームローン住まいのちから 当初10年固定（手数料定率型） / rate_pct | 3.59 | raw/hyakugo/sumai.txt | 固定金利10年 / 年3.59％ |
| 百五ホームローン住まいのちから 当初10年固定（手数料定率型） / upfront_fee_pct | 2.2 | raw/hyakugo/sumai.txt | 手数料 定率型 / ご融資金額 × 2.20％（税込） / |
| 百五ホームローン住まいのちから 変動金利（手数料定額型） / upfront_fee_yen | 55000 | raw/hyakugo/sumai.txt | 手数料 定額型 / 55,000円（税込） / |
| 百五ホームローン住まいのちから 当初10年固定（手数料定額型） / upfront_fee_yen | 55000 | raw/hyakugo/sumai.txt | 手数料 定額型 / 55,000円（税込） / |
| 全国保証保証付ホームローン 変動金利（保証料一括前払い型） / rate_pct | 1.7 | raw/hyakugo/zenho.txt | 変動金利 / 年1.70％ |
| 全国保証保証付ホームローン 変動金利（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/hyakugo/zenho_gaiyo.txt | 14.銀行事務手数料 ●55,000 円（税込） |
| 全国保証保証付ホームローン 当初10年固定（保証料一括前払い型） / rate_pct | 3.59 | raw/hyakugo/zenho.txt | 固定金利10年 / 年3.59％ |
| 全国保証保証付ホームローン 当初10年固定（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/hyakugo/zenho_gaiyo.txt | 14.銀行事務手数料 ●55,000 円（税込） |
| 全国保証保証付ホームローン 変動金利（保証料金利上乗せ型） / rate_pct | 1.7 | raw/hyakugo/zenho.txt | 変動金利 / 年1.70％ |
| 全国保証保証付ホームローン 変動金利（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/hyakugo/zenho_gaiyo.txt | 14.銀行事務手数料 ●55,000 円（税込） |
| 全国保証保証付ホームローン 変動金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.08 | raw/hyakugo/zenho_gaiyo.txt | 保証会社の審査結果により、全期間年 0.08％～年 0.40％の保証料が適用金利に上乗せとなります。 |
| 全国保証保証付ホームローン 当初10年固定（保証料金利上乗せ型） / rate_pct | 3.59 | raw/hyakugo/zenho.txt | 固定金利10年 / 年3.59％ |
| 全国保証保証付ホームローン 当初10年固定（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/hyakugo/zenho_gaiyo.txt | 14.銀行事務手数料 ●55,000 円（税込） |
| 全国保証保証付ホームローン 当初10年固定（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.08 | raw/hyakugo/zenho_gaiyo.txt | 保証会社の審査結果により、全期間年 0.08％～年 0.40％の保証料が適用金利に上乗せとなります。 |
| 一般団信 / addon_pct | 0 | raw/hyakugo/sumai.txt | 一般団信 / 65歳以下 / 金利上乗せなし / |
| がん団信 / addon_pct | 0.1 | raw/hyakugo/sumai_gaiyo.txt | クレディ・アグリコル生命保険㈱（がん団信） ＋0.10％ |
| 全傷病団信 / addon_pct | 0.15 | raw/hyakugo/sumai_gaiyo.txt | クレディ・アグリコル生命保険㈱（全傷病団信） ＋0.15％ |
| 三大付全傷病団信 / addon_pct | 0.135 | raw/hyakugo/sumai_gaiyo.txt | クレディ・アグリコル生命保険㈱（三大付全傷病団信） ＋0.135％ |
| 3大疾病団信 / addon_pct | 0.3 | raw/hyakugo/sumai_gaiyo.txt | 全国地方銀行協会（３大疾病団信） ＋0.30％ |
| ライフサポート団信 / addon_pct | 0.35 | raw/hyakugo/sumai_gaiyo.txt | 全国地方銀行協会（ライフサポート団信） ＋0.35％ |
| ワイド団信 / addon_pct | 0.3 | raw/hyakugo/sumai_gaiyo.txt | クレディ・アグリコル生命保険㈱（ワイド団信） ＋0.30％ |
| 夫婦連生団信 / addon_pct | 0.25 | raw/hyakugo/sumai_gaiyo.txt | 全国地方銀行協会（夫婦連生団信） ＋0.25％ |
| 連生がん団信 / addon_pct | 0.35 | raw/hyakugo/sumai_gaiyo.txt | クレディ・アグリコル生命保険㈱（連生がん団信） ＋0.35％ |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 手数料定額型の適用金利は定率型より年0.2％高くなる旨のみで絶対値の記載がないため、手数料定額型プランのrate_pctはnullとした（変動1.70％+0.20％・固定10年3.59％+0.20％相当）`
- `-- TODO: 要一次資料確認: 保証料一括型の保証料は商品概要説明書に借入金額1,000万円あたりの例（35年213,780円）のみで100万円あたり・35年の直接記載がないためguarantee_upfront_yen_per_million_35yはnullとした`
- `-- TODO: 要一次資料確認: 全期間固定35年の自社商品はなく（変動金利・固定金利特約3年・5年・10年のみ）、フラット35（融資率9割以下・借入期間21年以上35年以下3.85％）は金利体系の異なる別商品のためfixed_fullとしては未収録。当初固定3年2.91％・5年3.12％も本タスク対象外のため未収録`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は変動金利期間中でも借入後経過期間により段階的（3年未満11,000円／3年以上5年未満7,700円／5年以上7年未満5,500円／7年以上10年未満3,300円／10年以上無料）のため、借入直後の11,000円を収録。スマホバンキング・インターネットバンキングでは全額繰上返済の申込不可`
- `-- TODO: 要一次資料確認: 全国保証保証付ホームローンの団信は全国保証株式会社取扱（一般団信・がん団信のみ、がん団信は全期間年0.15％上乗せ）で住まいのちから団信と異なるため、danshinには住まいのちから分を収録し全国保証分は未収録`
- `-- TODO: 要一次資料確認: 保証料一括型・内包型ともupfront_fee_yenには銀行事務手数料55,000円（税込）のみ収録。一括型は保証会社事務手数料55,000円（税込）が別途必要で事務手数料総額は110,000円、内包型は保証会社事務手数料無料`
- `-- TODO: 要一次資料確認: 収録金利は百五銀行グループ発行クレジットカード会員（同時加入可）の最優遇適用金利。会員以外の方は変動・各固定期間とも年0.10％上乗せとなる`

### 東京スター銀行 (`tokyostar`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:16:10+09:00 | 200 | html | <https://www.tokyostarbank.co.jp/products/loan/homeloan/> | raw/tokyostar/homeloan.txt (+ raw/tokyostar/homeloan.html) |
| 2026-12-10T00:16:14+09:00 | 200 | html | <https://www.tokyostarbank.co.jp/products/loan/homeloan/homeloan_starone/> | raw/tokyostar/starone.txt (+ raw/tokyostar/starone.html) |
| 2026-12-10T00:16:15+09:00 | 200 | html | <https://www.tokyostarbank.co.jp/products/loan/homeloan/homeloan_select/> | raw/tokyostar/select.txt (+ raw/tokyostar/select.html) |
| 2026-12-10T00:16:17+09:00 | 200 | html | <https://www.tokyostarbank.co.jp/products/loan/homeloan/homeloan_star/> | raw/tokyostar/star.txt (+ raw/tokyostar/star.html) |
| 2026-12-10T00:16:22+09:00 | 200 | html | <https://www.tokyostarbank.co.jp/rate/> | raw/tokyostar/rate.txt (+ raw/tokyostar/rate.html) |
| 2026-12-10T00:16:23+09:00 | 200 | html | <https://www.tokyostarbank.co.jp/fee/> | raw/tokyostar/fee.txt (+ raw/tokyostar/fee.html) |
| 2026-12-10T00:16:50+09:00 | 200 | html | <https://www.tokyostarbank.co.jp/rate/loan_commission/> | raw/tokyostar/kinri.txt (+ raw/tokyostar/kinri.html) |
| 2026-12-10T00:17:01+09:00 | rendered | html (rendered) | <https://www.tokyostarbank.co.jp/rate/loan_commission/> | raw/tokyostar/kinri2.txt (+ raw/tokyostar/kinri2.html) |
| 2026-12-10T00:17:26+09:00 | 200 | pdf | <https://www.tokyostarbank.co.jp/products/loan/homeloan/homeloan_select/pdf/outline.pdf> | pdfs/tokyostar/select_outline.pdf (+ raw/tokyostar/select_outline.txt) |
| 2026-12-10T00:17:27+09:00 | 200 | pdf | <https://www.tokyostarbank.co.jp/products/loan/homeloan/homeloan_starone/pdf/outline.pdf> | pdfs/tokyostar/starone_outline.pdf (+ raw/tokyostar/starone_outline.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/tokyostar/kinri2.txt | 2026年12月1日現在 |
| full_prepay_fee_yen | 0 | raw/tokyostar/starone_outline.txt | ※一部繰上返済、全部繰上返済、固定金利のご選択、返済休暇のご利用に伴う手数料は無料です。 |
| スターワン住宅ローン（預金連動型）変動金利（融資手数料型） / rate_pct | 1.9 | raw/tokyostar/kinri2.txt | お借り入れ基本金利（年率） / 変動金利型 / 6ヵ月 / 3.500% / 1.900% / |
| スターワン住宅ローン（預金連動型）変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/tokyostar/kinri2.txt | 事務手数料：融資実行日に、ご融資金額に対して2.2％（税込）の事務手数料をお支払いいただきます。 |
| スターワン住宅ローン（預金連動型）当初10年固定（融資手数料型） / rate_pct | 3.6 | raw/tokyostar/kinri2.txt | 固定金利型 / 3年 / 4.800% / 2.800% / 5年 / 5.050% / 3.050% / 10年 / 5.600% / 3.600% / |
| スターワン住宅ローン（預金連動型）当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/tokyostar/kinri2.txt | 事務手数料：融資実行日に、ご融資金額に対して2.2％（税込）の事務手数料をお支払いいただきます。 |
| スターセレクト住宅ローン 変動金利（融資手数料型） / rate_pct | 2.05 | raw/tokyostar/kinri2.txt | 変動金利型 / 6ヵ月 / 3.500% / 3.600% ～ 3.900% / 2.050% ～ 2.650% / |
| スターセレクト住宅ローン 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/tokyostar/select.txt | （1件につき）融資実行日に、ご融資金額に対して2.2％の事務手数料をお支払いいただきます。 |
| スターセレクト住宅ローン 当初10年固定（融資手数料型） / rate_pct | 4.15 | raw/tokyostar/kinri2.txt | 10年 / 5.600% / 5.700% ～ 6.000% / 4.150% ～ 4.750% / |
| スターセレクト住宅ローン 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/tokyostar/select.txt | （1件につき）融資実行日に、ご融資金額に対して2.2％の事務手数料をお支払いいただきます。 |
| スター住宅ローン 変動金利（融資手数料型） / rate_pct | 2.4 | raw/tokyostar/kinri2.txt | 変動金利型 / 6ヵ月 / 3.500% / 2.400% ～ 3.500% / |
| スター住宅ローン 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/tokyostar/kinri2.txt | 事務手数料：融資実行日に、ご融資金額に対して2.2％～3.3％（税込）の事務手数料をお支払いいただきます。 |
| スター住宅ローン 当初10年固定（融資手数料型） / rate_pct | 4.5 | raw/tokyostar/kinri2.txt | 10年 / 5.600% / 4.500% ～ 5.600% / |
| スター住宅ローン 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/tokyostar/kinri2.txt | 事務手数料：融資実行日に、ご融資金額に対して2.2％～3.3％（税込）の事務手数料をお支払いいただきます。 |
| 一般団信（スター住宅ローン基本プラン） / addon_pct | 0 | raw/tokyostar/star.txt | 団体信用生命保険（保険料は銀行負担です） |
| 団信なし（スターワン住宅ローン） / addon_pct | 0 | raw/tokyostar/starone.txt | 加入されない場合、特約金利はかかりません。 |
| ワイド団信（スターワン住宅ローン／特約金利5） / addon_pct | 0.204 | raw/tokyostar/starone.txt | ワイド団信（引受条件緩和型団体信用生命保険）* （特約金利５：年率0.204%） |
| がん団信（スターワン住宅ローン／特約金利6） / addon_pct | 0.504 | raw/tokyostar/starone.txt | がん団信 （特約金利６：年率0.504%） |
| 連生団信（スターワン住宅ローン／特約金利7） / addon_pct | 0.408 | raw/tokyostar/starone.txt | 連生団信 （特約金利７：年率0.408%） |
| がん団信（スターセレクト住宅ローン） / addon_pct | 0.3 | raw/tokyostar/kinri2.txt | 2.がん保障特約付リビング・ニーズ特約付団体信用生命保険（がん団信）をご利用の場合は、お借り入れ金利に0.3％上乗せとなります。 |
| がん団信・ワイド団信（スター住宅ローン） / addon_pct | 0.3 | raw/tokyostar/kinri2.txt | 2.ガン保障特約付き団体信用生命保険・就業不能信用費用保険付きプランまたは3.ワイド団信プラン（引受条件緩和型団体信用生命保険）をご利用の場合は、お借り入れ金利に0.3％上乗せとなります。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: スターセレクト住宅ローンの一般団信の上乗せ金利0%の明記は取得資料になく（がん団信の0.3%上乗せのみ明記）、一般団信単独のaddonは未収録とした`
- `-- TODO: 要一次資料確認: 全期間固定35年（fixed_full）の取り扱いはなく、全商品とも変動金利型および固定金利型（3年・5年・10年）のみで当初固定終了後は変動金利型となるためfixed_fullは未収録`
- `-- TODO: 要一次資料確認: スターセレクト住宅ローンのコンパクトマンション・リノベーションマンション向けは融資手数料2.2%に加え保証会社への事務手数料55,000円が別途かかるが、戸建て・マンション向け標準プランとの併記が商品説明書で混在しており、標準プランのupfront_fee_yenはnullとして注記に留めた`
- `-- TODO: 要一次資料確認: スターワン住宅ローンは預金連動型であり、上記基本金利は預金残高で相殺される前の金利で、実際の利息負担は預金連動対象預金残高次第となる`

### きらぼし銀行 (`kiraboshi`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:16:53+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/plan.html> | raw/kiraboshi/kinri.txt (+ raw/kiraboshi/kinri.html) |
| 2026-12-10T00:16:56+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/sentakujouzu/outline.html> | raw/kiraboshi/gaiyo.txt (+ raw/kiraboshi/gaiyo.html) |
| 2026-12-10T00:17:00+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/ganhoshou/hoshou.html> | raw/kiraboshi/danshingan.txt (+ raw/kiraboshi/danshingan.html) |
| 2026-12-10T00:17:01+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/3dai-shippei/hoshou.html> | raw/kiraboshi/danshin3dai.txt (+ raw/kiraboshi/danshin3dai.html) |
| 2026-12-10T00:17:02+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/double-support/hoshou.html> | raw/kiraboshi/danshindouble.txt (+ raw/kiraboshi/danshindouble.html) |
| 2026-12-10T00:17:27+09:00 | 200 | pdf | <https://www.kiraboshibank.co.jp/file.jsp?id=1098> | pdfs/kiraboshi/gaiyopdf.pdf (+ raw/kiraboshi/gaiyopdf.txt) |
| 2026-12-10T00:33:37+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kinri/juutakuloan.html> | raw/kiraboshi/kinri.txt (+ raw/kiraboshi/kinri.html) |
| 2026-12-10T00:33:38+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/shinki/> | raw/kiraboshi/shinki.txt (+ raw/kiraboshi/shinki.html) |
| 2026-12-10T00:33:40+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/sentakujouzu/point.html> | raw/kiraboshi/sentaku.txt (+ raw/kiraboshi/sentaku.html) |
| 2026-12-10T00:33:41+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/sentakujouzu/outline.html> | raw/kiraboshi/outline.txt (+ raw/kiraboshi/outline.html) |
| 2026-12-10T00:33:46+09:00 | 200 | pdf | <https://www.kiraboshibank.co.jp/file.jsp?id=1098> | pdfs/kiraboshi/gaiyo.pdf (+ raw/kiraboshi/gaiyo.txt) |
| 2026-12-10T00:33:47+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/ganhoshou/point.html> | raw/kiraboshi/gan.txt (+ raw/kiraboshi/gan.html) |
| 2026-12-10T00:33:48+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/3dai-shippei/point.html> | raw/kiraboshi/3dai.txt (+ raw/kiraboshi/3dai.html) |
| 2026-12-10T00:33:49+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/double-support/index.html> | raw/kiraboshi/double.txt (+ raw/kiraboshi/double.html) |
| 2026-12-10T00:33:54+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/kariru/juutaku/plan.html> | raw/kiraboshi/plan.txt (+ raw/kiraboshi/plan.html) |
| 2026-12-10T00:34:23+09:00 | 200 | html | <https://www.kiraboshibank.co.jp/fee.html> | raw/kiraboshi/fee.txt (+ raw/kiraboshi/fee.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/kiraboshi/kinri.txt | 基準金利適用期間：2026年12月1日(火)～2026年12月31日(木) |
| full_prepay_fee_yen | 11000 | raw/kiraboshi/outline.txt | 全額繰上返済する場合の手数料 固定金利期間中 / 窓口 / インターネット / 繰上返済額 1,000万円以下 / 33,000円 / - / 繰上返済額 1,000万円超 / 55,000円 / - / 変動金利期間中... |
| 変動金利（保証料一括型） / rate_pct | 1.775 | raw/kiraboshi/sentaku.txt | 保証料一括型金利プラン 変動 店頭表示金利年3.375％から 最大年▲1.600％の場合 年1.775％ |
| 変動金利（保証料一括型） / upfront_fee_yen | 33000 | raw/kiraboshi/outline.txt | 別途、事務取扱手数料33,000円を「保証会社」へお支払いいただきます。 |
| 変動金利（保証料一括型） / guarantee_upfront_yen_per_million_35y | 10296 | raw/kiraboshi/outline.txt | ご契約金額100万円あたりの保証料の例示 期間（年） / 保証料（円） / 5 / 2,288 / 10 / 4,269 / 15 / 5,989 / 20 / 7,412 / 25 / 8,621 / 30 / 9,5... |
| 当初10年固定（保証料一括型） / rate_pct | 3.8 | raw/kiraboshi/sentaku.txt | 固定10年 店頭表示金利年5.400％から 最大年▲1.600％の場合 年3.800％ |
| 当初10年固定（保証料一括型） / upfront_fee_yen | 33000 | raw/kiraboshi/outline.txt | 別途、事務取扱手数料33,000円を「保証会社」へお支払いいただきます。 |
| 当初10年固定（保証料一括型） / guarantee_upfront_yen_per_million_35y | 10296 | raw/kiraboshi/outline.txt | ご契約金額100万円あたりの保証料の例示 期間（年） / 保証料（円） / 5 / 2,288 / 10 / 4,269 / 15 / 5,989 / 20 / 7,412 / 25 / 8,621 / 30 / 9,5... |
| 変動金利（融資手数料型） / rate_pct | 1.62 | raw/kiraboshi/sentaku.txt | 融資手数料型金利プラン 変動 店頭表示金利年3.375％から 最大年▲1.755％の場合 年1.620％ |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/kiraboshi/plan.txt | ※2 ｢融資手数料型｣はお借入時に融資手数料として、お借入金額の2.20％（税込）を「当行」へお支払いいただく方法です。保証料は当行が負担いたします。なお繰上返済時などの返戻はございません。 |
| 変動金利（融資手数料型） / upfront_fee_yen | 33000 | raw/kiraboshi/outline.txt | 別途、事務取扱手数料33,000円を「保証会社」へお支払いいただきます。 |
| 当初10年固定（融資手数料型） / rate_pct | 3.645 | raw/kiraboshi/sentaku.txt | 固定10年 店頭表示金利年5.400％から 最大年▲1.755％の場合 年3.645％ |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/kiraboshi/plan.txt | ※2 ｢融資手数料型｣はお借入時に融資手数料として、お借入金額の2.20％（税込）を「当行」へお支払いいただく方法です。保証料は当行が負担いたします。なお繰上返済時などの返戻はございません。 |
| 当初10年固定（融資手数料型） / upfront_fee_yen | 33000 | raw/kiraboshi/outline.txt | 別途、事務取扱手数料33,000円を「保証会社」へお支払いいただきます。 |
| 変動金利（融資手数料型・ローンプラザWeb申込限定 太陽光パネル設置） / rate_pct | 1.58 | raw/kiraboshi/shinki.txt | 【ローンプラザWeb申込限定】 太陽光パネルを設置するお客さまは、さらにお得な金利でご案内！ 取扱条件等、詳しくはローンプラザWebチーム（03-3219-7150）にお問い合わせください。 変動金利 変動 変動金利 店... |
| 変動金利（融資手数料型・ローンプラザWeb申込限定 太陽光パネル設置） / upfront_fee_pct | 2.2 | raw/kiraboshi/plan.txt | ※2 ｢融資手数料型｣はお借入時に融資手数料として、お借入金額の2.20％（税込）を「当行」へお支払いいただく方法です。保証料は当行が負担いたします。なお繰上返済時などの返戻はございません。 |
| 変動金利（融資手数料型・ローンプラザWeb申込限定 太陽光パネル設置） / upfront_fee_yen | 33000 | raw/kiraboshi/outline.txt | 別途、事務取扱手数料33,000円を「保証会社」へお支払いいただきます。 |
| 当初10年固定（融資手数料型・ローンプラザWeb申込限定 太陽光パネル設置） / rate_pct | 3.605 | raw/kiraboshi/shinki.txt | 固定10年 固定金利（固定10年） 店頭表示金利年5.400％から 最大年▲1.795％の場合 年3.605％ |
| 当初10年固定（融資手数料型・ローンプラザWeb申込限定 太陽光パネル設置） / upfront_fee_pct | 2.2 | raw/kiraboshi/plan.txt | ※2 ｢融資手数料型｣はお借入時に融資手数料として、お借入金額の2.20％（税込）を「当行」へお支払いいただく方法です。保証料は当行が負担いたします。なお繰上返済時などの返戻はございません。 |
| 当初10年固定（融資手数料型・ローンプラザWeb申込限定 太陽光パネル設置） / upfront_fee_yen | 33000 | raw/kiraboshi/outline.txt | 別途、事務取扱手数料33,000円を「保証会社」へお支払いいただきます。 |
| 変動金利（保証料分割型） / rate_pct | 1.775 | raw/kiraboshi/sentaku.txt | 保証料一括型金利プラン 変動 店頭表示金利年3.375％から 最大年▲1.600％の場合 年1.775％ |
| 変動金利（保証料分割型） / upfront_fee_yen | 33000 | raw/kiraboshi/outline.txt | お借入時に事務取扱手数料33,000円を「保証会社」へお支払いいただきます。 |
| 変動金利（保証料分割型） / guarantee_rate_addon_pct | 0.1 | raw/kiraboshi/outline.txt | ご融資利率に年0.1％を上乗せした金利が適用となります。 |
| 当初10年固定（保証料分割型） / rate_pct | 3.8 | raw/kiraboshi/sentaku.txt | 固定10年 店頭表示金利年5.400％から 最大年▲1.600％の場合 年3.800％ |
| 当初10年固定（保証料分割型） / upfront_fee_yen | 33000 | raw/kiraboshi/outline.txt | お借入時に事務取扱手数料33,000円を「保証会社」へお支払いいただきます。 |
| 当初10年固定（保証料分割型） / guarantee_rate_addon_pct | 0.1 | raw/kiraboshi/outline.txt | ご融資利率に年0.1％を上乗せした金利が適用となります。 |
| 一般団信 / addon_pct | 0 | raw/kiraboshi/outline.txt | 団体信用生命保険 / 当行所定の団体信用生命保険にご加入いただきます（保険料は当行が負担いたします）。 |
| ガン保障特約付き団体信用生命保険 / addon_pct | 0.1 | raw/kiraboshi/gan.txt | ※住宅ローン金利は通常のご融資利率（各対象商品の店頭表示金利）より年0.1%高くなります。 |
| 3大疾病&5(アンドファイブ)住宅ローン / addon_pct | 0.3 | raw/kiraboshi/3dai.txt | ※住宅ローン金利は、通常のご融資利率（各対象商品の店頭表示金利）より年0.3%高くなります。 |
| ダブル入院サポート団体信用生命保険 / addon_pct | 0.05 | raw/kiraboshi/double.txt | ※住宅ローン金利は、通常のご融資利率（各対象商品の店頭表示金利）より年0.05%高くなります。 |
| ガン保障特約付き団信 / addon_pct | 0.1 | raw/kiraboshi/danshingan.txt | ご融資利率 / 上記対象商品の店頭表示金利＋年0.1％ ※各種金利プランもあわせてご利用いただけますが、その場合も同金利を上乗せさせていただきます。 |
| 3大疾病&5団信 / addon_pct | 0.3 | raw/kiraboshi/danshin3dai.txt | ご融資利率 / 上記対象商品の店頭表示金利+年0.3％ ※各種金利プランもあわせてご利用いただけますが、その場合も同金利を上乗せさせていただきます。 |
| ダブル入院サポート団信 / addon_pct | 0.05 | raw/kiraboshi/danshindouble.txt | ご融資利率 / 上記対象商品の店頭表示金利+年0.05％ ※各種金利プランもあわせてご利用いただけますが、その場合も同金利を上乗せさせていただきます。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 保証料について公式HTML商品内容（35年・100万円あたり10,296円、保証料分割型は年0.1％上乗せ）と商品概要説明書PDF gaiyo.txt（35年20,614円、年0.2％上乗せ）が食い違う。2026年12月の金利一覧（<3.475％>等は基準金利+0.1％）と最大金利引下げプラン表（保証料分割型 変動1.875％・固定10年3.900％）はHTMLの0.1％と一致するためHTML側を収録したが、保証料一括前払い額10,296円の2026年12月時点での確定値（PDF側20,614円ではないか）は一次資料での再確認が必要`
- `-- TODO: 要一次資料確認: 全期間固定35年プランは確認できなかった（固定金利特約は3年・5年・10年・20年のみで、融資期間35年以内とは別）。固定3年・5年・20年も提供されるが本タスク指定の変動・当初10年固定・全期間固定35年以外の金利タイプは未収録`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は変動金利期間中・融資実行後10年以内11,000円（窓口）を収録。融資実行後10年超は無料、インターネットでは全額繰上返済の取扱いなし（-）と記載あり`
- `-- TODO: 要一次資料確認: ワイド団信およびがん50%保障等の上乗せ幅は、取得した金利一覧・商品内容・団信特約ページの範囲では確認できなかったため未収録`

### 武蔵野銀行 (`musashino`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:18:48+09:00 | 200 | html | <https://www.musashinobank.co.jp/loan/housing/> | raw/musashino/housing.txt (+ raw/musashino/housing.html) |
| 2026-12-10T00:18:54+09:00 | 200 | html | <https://www2.musashinobank.co.jp/rate/loan/index.php> | raw/musashino/kinri.txt (+ raw/musashino/kinri.html) |
| 2026-12-10T00:19:53+09:00 | 200 | pdf | <https://www2.musashinobank.co.jp/housing/form/pdf/document_1.pdf> | pdfs/musashino/document1.pdf (+ raw/musashino/document1.txt) |
| 2026-12-10T00:20:40+09:00 | 200 | html | <https://www.musashinobank.co.jp/loan/housing/flat/> | raw/musashino/flat.txt (+ raw/musashino/flat.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/musashino/housing.txt | ＜2026年12月の金利＞ |
| full_prepay_fee_yen | 0 | raw/musashino/housing.txt | 金利タイプ / 繰上返済額 / 一部繰上返済 / 全額繰上返済 / むさしのダイレクト （ｲﾝﾀｰﾈｯﾄﾊﾞﾝｷﾝｸ） ※所定の手続きが必要となります。 / 変動金利 / / 無料 / / 無料 / |
| 変動金利（融資手数料型） / rate_pct | 1.23 | raw/musashino/housing.txt | ＜2026年12月の金利＞ 変動金利 融資手数料型 保証料型(一括払い方式) 安心の がん団信 金利上乗せなし！ 融資手数料型 年1.230％〜 |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/musashino/housing.txt | 融資手数料型 / お借入金額×2.2％+55,000円 |
| 変動金利（融資手数料型） / upfront_fee_yen | 55000 | raw/musashino/housing.txt | 融資手数料型 / お借入金額×2.2％+55,000円 |
| 変動金利（保証料型・一括払い方式） / rate_pct | 1.32 | raw/musashino/housing.txt | 保証料型(一括払い方式) 年1.320％〜 店頭標準金利より 最大年▲2.305％ |
| 変動金利（保証料型・一括払い方式） / upfront_fee_yen | 55000 | raw/musashino/housing.txt | 保証料型 / 55,000円 |
| 変動金利（保証料型・分割払い方式） / upfront_fee_yen | 55000 | raw/musashino/housing.txt | 保証料型 / 55,000円 |
| 当初10年固定（融資手数料型） / rate_pct | 3.64 | raw/musashino/kinri.txt | スーパー大満足 / 変動金利型 / 手数料型 / 年 1.230 ％ ～ 年 1.330 ％ / 保証料型 / 年 1.320 ％ ～ 年 1.675 ％ / 固定金利型 / 2年 / 年 2.720 ％ / 3年 / ... |
| 当初10年固定（融資手数料型） / upfront_fee_pct | 2.2 | raw/musashino/housing.txt | 融資手数料型 / お借入金額×2.2％+55,000円 |
| 当初10年固定（融資手数料型） / upfront_fee_yen | 55000 | raw/musashino/housing.txt | 融資手数料型 / お借入金額×2.2％+55,000円 |
| 当初10年固定（保証料型・一括払い方式） / rate_pct | 3.64 | raw/musashino/kinri.txt | スーパー大満足 / 変動金利型 / 手数料型 / 年 1.230 ％ ～ 年 1.330 ％ / 保証料型 / 年 1.320 ％ ～ 年 1.675 ％ / 固定金利型 / 2年 / 年 2.720 ％ / 3年 / ... |
| 当初10年固定（保証料型・一括払い方式） / upfront_fee_yen | 55000 | raw/musashino/housing.txt | 保証料型 / 55,000円 |
| 全期間固定35年（フラット35証券化住宅ローン・A方式） / rate_pct | 3.85 | raw/musashino/flat.txt | 融資率 9割以下の場合 / 融資率 9割超の場合 / 20年以下 / A方式（金利差引コース） / 3.530％ / 3.640％ / B方式（標準金利コース） / 3.720％ / 3.830％ / 21年以上 / A... |
| 全期間固定35年（フラット35証券化住宅ローン・A方式） / upfront_fee_pct | 1.9 | raw/musashino/flat.txt | A方式（金利差引タイプ）ご融資額×1.9％（消費税等を含みます）※「ご融資額×1.9％」が、33,000円を下回る場合は、33,000円（消費税等を含みます）となります。 |
| 全期間固定35年（フラット35証券化住宅ローン・B方式） / rate_pct | 4.04 | raw/musashino/flat.txt | 融資率 9割以下の場合 / 融資率 9割超の場合 / 20年以下 / A方式（金利差引コース） / 3.530％ / 3.640％ / B方式（標準金利コース） / 3.720％ / 3.830％ / 21年以上 / A... |
| 全期間固定35年（フラット35証券化住宅ローン・B方式） / upfront_fee_yen | 33000 | raw/musashino/flat.txt | B方式（標準金利タイプ）33,000円（消費税等を含みます） |
| 一般団信 / addon_pct | 0 | raw/musashino/housing.txt | 団体信用生命保険 / 当行指定の団体信用生命保険にご加入いただきます。（保険料は当行が負担いたします。） |
| がん団信 / addon_pct | 0 | raw/musashino/kinri.txt | がん団信付住宅ローン / 上乗せなし / |
| 連生がん団信 / addon_pct | 0.22 | raw/musashino/kinri.txt | 連生がん団信付住宅ローン / ＋0.22% / |
| 全傷病団信（40歳未満） / addon_pct | 0.15 | raw/musashino/kinri.txt | 融資手数料型・保証料型共通 / ＜40歳未満＞ / ＜40歳以上＞ / がん団信付住宅ローン / 上乗せなし / 連生がん団信付住宅ローン / ＋0.22% / 全傷病団信付住宅ローン / ＋0.15% / |
| 全傷病団信（40歳以上） / addon_pct | 0.3 | raw/musashino/kinri.txt | 全傷病団信付住宅ローン / ＋0.15% / ＋0.3% / |
| ワイド団信 / addon_pct | 0.3 | raw/musashino/kinri.txt | ワイド団信付住宅ローン / ＋0.3% / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 保証料一括払い額は住宅ページの商品概要でご融資金額1,000万円につき35年206,140円（保証料率年0.20％）／515,280円（年0.50％）の表のみで、借入100万円あたり35年の直接記載がないためguarantee_upfront_yen_per_million_35yはnullとした`
- `-- TODO: 要一次資料確認: 保証料型の分割払い方式（金利上乗せ方式）はdocument1と住宅ページ注記で存在が確認できるが、分割払い専用の適用金利表示と上乗せ幅（年0.20％／0.50％の保証料率が分割払い上乗せか一括払い算定用ランクか）の明記が取得資料になく、変動プランのrate_pctとguarantee_rate_addon_pctはnullとした。当初10年固定に分割払い方式が適用できるかも未確認`
- `-- TODO: 要一次資料確認: 当初10年固定3.640％は金利一覧スーパー大満足で固定金利型として一括表示され融資手数料型／保証料型別の利率表示がないため同率で両方式に収録したが、方式別の適用可否の明記はない。変動の下限1.230％／1.320％も審査結果で決定される範囲下限であり、最下限適用条件（給与振込・アプリ登録・サステナブル住宅等の各優遇の組合せ）は審査基準依存で未確認`
- `-- TODO: 要一次資料確認: 商品概要説明書の単体PDFは住宅ページにリンクがなく詳細は店頭に説明書を用意する旨のみで取得できなかったため、住宅ページ商品概要表・金利一覧（2026年12月1日現在）・融資手数料型と保証料型の違いPDF・フラット35ページを根拠とした`
- `-- TODO: 要一次資料確認: 借換スペシャル（変動手数料型1.150％〜等）、むさしのフラット35パッケージ、ロング・エスコート、キャッシュバック／金利ミックス等のオプション、8疾病団信（2026年10月1日より新規申込受付停止）は新規借入の本タスク対象外または受付停止のため未収録。店頭標準金利3.625％基準の固定10年5.540％・10年超5.540％も基準金利のため不採用とした`
- `-- TODO: 要一次資料確認: フラット35の新機構団信の上乗せ（夫婦連生+0.18％・3大疾病付+0.24％・不加入▲0.20％）は上記danshin（むさしの住宅ローン向け）とは別制度のため収録外。フラット35は融資率9割超の場合の利率が高く（A方式21年以上3.960％、B方式4.150％）、本JSONは9割以下の最下限を採用した`

### スルガ銀行 (`suruga`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:18:29+09:00 | 200 | html | <https://www.surugabank.co.jp/suruga/pc/Rate?formNo=00204&startUp=suruga_lkinri> | raw/suruga/kinri.txt (+ raw/suruga/kinri.html) |
| 2026-12-10T00:18:32+09:00 | 200 | html | <https://www.surugabank.co.jp/surugabank/kojin/service/homeloan_rate> | raw/suruga/homeloan_rate.txt (+ raw/suruga/homeloan_rate.html) |
| 2026-12-10T00:18:32+09:00 | 200 | html | <https://www.surugabank.co.jp/surugabank/kojin/service/homeloan> | raw/suruga/homeloan.txt (+ raw/suruga/homeloan.html) |
| 2026-12-10T00:18:41+09:00 | 200 | pdf | <https://www.surugabank.co.jp/surugabank/prod/pdf/suruga_homeloan_gaiyou.pdf> | pdfs/suruga/gaiyou.pdf (+ raw/suruga/gaiyou.txt) |
| 2026-12-10T00:18:42+09:00 | 200 | pdf | <https://www.surugabank.co.jp/surugabank/prod/pdf/homeloan_rate.pdf> | pdfs/suruga/gaiyou_rate.pdf (+ raw/suruga/gaiyou_rate.txt) |
| 2026-12-10T00:19:08+09:00 | 200 | html | <https://www.surugabank.co.jp/surugabank/kojin/service/danshin/home> | raw/suruga/danshin.txt (+ raw/suruga/danshin.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/suruga/kinri.txt | ＜2026/12/01 現在＞ |
| full_prepay_fee_yen | 33000 | raw/suruga/gaiyou.txt | 全額繰上返済の場合 ： ３３，０００円（税込） |
| 変動金利（優遇金利型・定額手数料型） / rate_pct | 1.575 | raw/suruga/kinri.txt | スルガ銀行住宅ローン＜優遇金利型＞ 変動金利型 / 1.575 ％ ～ 4.575 ％ / |
| 変動金利（優遇金利型・定額手数料型） / upfront_fee_yen | 55000 | raw/suruga/homeloan_rate.txt | 事務取扱手数料 55,000円（税込） |
| 変動金利（取扱手数料定額型） / rate_pct | 2.375 | raw/suruga/kinri.txt | スルガ銀行住宅ローン 取扱手数料定額型 / 2.375 ％ ～ 5.275 ％ / |
| 変動金利（取扱手数料定額型） / upfront_fee_yen | 110000 | raw/suruga/gaiyou.txt | 手数料定額型ご利用の場合：１１０，０００円 (税込） |
| 変動金利（取扱手数料定率型） / rate_pct | 2.225 | raw/suruga/kinri.txt | 取扱手数料定率型 / 2.225 ％ ～ 5.125 ％ / |
| 変動金利（取扱手数料定率型） / upfront_fee_pct | 2.2 | raw/suruga/gaiyou.txt | 手数料定率型ご利用の場合：融資金額×２．２０％（税込） |
| 一般団信 / addon_pct | 0 | raw/suruga/gaiyou.txt | 当社所定の団体信用生命保険にご加入いただきます。 （保険料は当社が負担します。） |

**未取得・要確認**

- `-- TODO: 要一次資料確認: がん団信・ライフサポート団信・3大疾病保障等の特約付団信の金利上乗せ幅は団信ページに「所定の金利を上乗せいたします」とあるのみで数値の記載がないためaddon_pctはnullとした`
- `-- TODO: 要一次資料確認: 固定金利選択型（3年5.050％・5年5.400％）はローン金利表に掲載があるが、住宅ローン商品ページでは新規受付停止とされているため新規借入プランとして未収録とした`
- `-- TODO: 要一次資料確認: 当初10年固定・全期間固定35年相当の新規商品は2026/12/01現在のローン金利表に掲載がなかったため未収録とした`

### 第四北越銀行 (`daishihokuetsu`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:18:33+09:00 | 200 | html | <https://www.dhbk.co.jp/individual/loan/house/jutaku/kinri.html> | raw/daishihokuetsu/kinri.txt (+ raw/daishihokuetsu/kinri.html) |
| 2026-12-10T00:18:37+09:00 | 200 | html | <https://www.dhbk.co.jp/individual/loan/house/jutaku.html> | raw/daishihokuetsu/jutaku.txt (+ raw/daishihokuetsu/jutaku.html) |
| 2026-12-10T00:18:38+09:00 | 200 | html | <https://www.dhbk.co.jp/individual/loan/house/jutaku_teigaku.html> | raw/daishihokuetsu/teigaku.txt (+ raw/daishihokuetsu/teigaku.html) |
| 2026-12-10T00:34:22+09:00 | 200 | html | <https://www.dhbk.co.jp/individual/loan/house/jutaku/kinri.html> | raw/daishihokuetsu/kinri.txt (+ raw/daishihokuetsu/kinri.html) |
| 2026-12-10T00:34:23+09:00 | 200 | html | <https://www.dhbk.co.jp/individual/loan/house/jutaku.html> | raw/daishihokuetsu/jutaku.txt (+ raw/daishihokuetsu/jutaku.html) |
| 2026-12-10T00:34:24+09:00 | 200 | html | <https://www.dhbk.co.jp/individual/loan/house/jutaku_teigaku.html> | raw/daishihokuetsu/teigaku.txt (+ raw/daishihokuetsu/teigaku.html) |
| 2026-12-10T00:34:30+09:00 | 200 | html | <https://www.dhbk.co.jp/rates/index.html> | raw/daishihokuetsu/rates.txt (+ raw/daishihokuetsu/rates.html) |
| 2026-12-10T00:34:31+09:00 | 200 | html | <https://www.dhbk.co.jp/individual/loan/house/jutaku/dantai_hoken.html> | raw/daishihokuetsu/dantai.txt (+ raw/daishihokuetsu/dantai.html) |
| 2026-12-10T00:34:47+09:00 | 200 | pdf | <https://www.dhbk.co.jp/individual/loan/house/pdf/jutaku_teiritsu.pdf> | pdfs/daishihokuetsu/gaiyou_teiritsu.pdf (+ raw/daishihokuetsu/gaiyou_teiritsu.txt) |
| 2026-12-10T00:34:52+09:00 | 200 | html | <https://www.dhbk.co.jp/rates/fee_tanpo.html> | raw/daishihokuetsu/fee_tanpo.txt (+ raw/daishihokuetsu/fee_tanpo.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/daishihokuetsu/kinri.txt | 2026年12月1日現在 2026年12月金利のご案内 |
| 変動金利（住宅ローン手数料定率タイプ） / rate_pct | 0.95 | raw/daishihokuetsu/kinri.txt | 変動金利 年1.15%～年2.05%（金利引き下げ後 最優遇金利 年0.95%～年1.85%） |
| 変動金利（住宅ローン手数料定率タイプ） / upfront_fee_pct | 2.2 | raw/daishihokuetsu/jutaku.txt | ・住宅ローン契約手数料 お借り入れ金額×2.2％（消費税込み） |
| 固定金利選択型3年（手数料定額タイプ・保証料前払型） / rate_pct | 2.85 | raw/daishihokuetsu/kinri.txt | 固定金利選択型 / 当初固定 金利期間 3年 / 当初固定 金利期間 5年 / 当初固定 金利期間 10年 / 当初固定 金利期間 15年 / 当初固定 金利期間 20年 / 年2.850% / 年3.100% / 年3... |
| 固定金利選択型3年（手数料定額タイプ・保証料前払型） / upfront_fee_yen | 55000 | raw/daishihokuetsu/teigaku.txt | ・保証会社事務取扱手数料（第四北越信用保証（株）の場合・お借り入れ時） 55,000円 |
| 固定金利選択型5年（手数料定額タイプ・保証料前払型） / rate_pct | 3.1 | raw/daishihokuetsu/kinri.txt | 固定金利選択型 / 当初固定 金利期間 3年 / 当初固定 金利期間 5年 / 当初固定 金利期間 10年 / 当初固定 金利期間 15年 / 当初固定 金利期間 20年 / 年2.850% / 年3.100% / 年3... |
| 固定金利選択型5年（手数料定額タイプ・保証料前払型） / upfront_fee_yen | 55000 | raw/daishihokuetsu/teigaku.txt | ・保証会社事務取扱手数料（第四北越信用保証（株）の場合・お借り入れ時） 55,000円 |
| 固定金利選択型10年（手数料定額タイプ・保証料前払型） / rate_pct | 3.35 | raw/daishihokuetsu/kinri.txt | 固定金利選択型 / 当初固定 金利期間 3年 / 当初固定 金利期間 5年 / 当初固定 金利期間 10年 / 当初固定 金利期間 15年 / 当初固定 金利期間 20年 / 年2.850% / 年3.100% / 年3... |
| 固定金利選択型10年（手数料定額タイプ・保証料前払型） / upfront_fee_yen | 55000 | raw/daishihokuetsu/teigaku.txt | ・保証会社事務取扱手数料（第四北越信用保証（株）の場合・お借り入れ時） 55,000円 |
| 固定金利選択型15年（手数料定額タイプ・保証料前払型） / rate_pct | 3.7 | raw/daishihokuetsu/kinri.txt | 固定金利選択型 / 当初固定 金利期間 3年 / 当初固定 金利期間 5年 / 当初固定 金利期間 10年 / 当初固定 金利期間 15年 / 当初固定 金利期間 20年 / 年2.850% / 年3.100% / 年3... |
| 固定金利選択型15年（手数料定額タイプ・保証料前払型） / upfront_fee_yen | 55000 | raw/daishihokuetsu/teigaku.txt | ・保証会社事務取扱手数料（第四北越信用保証（株）の場合・お借り入れ時） 55,000円 |
| 固定金利選択型20年（手数料定額タイプ・保証料前払型） / rate_pct | 4 | raw/daishihokuetsu/kinri.txt | 固定金利選択型 / 当初固定 金利期間 3年 / 当初固定 金利期間 5年 / 当初固定 金利期間 10年 / 当初固定 金利期間 15年 / 当初固定 金利期間 20年 / 年2.850% / 年3.100% / 年3... |
| 固定金利選択型20年（手数料定額タイプ・保証料前払型） / upfront_fee_yen | 55000 | raw/daishihokuetsu/teigaku.txt | ・保証会社事務取扱手数料（第四北越信用保証（株）の場合・お借り入れ時） 55,000円 |
| 固定金利選択型10年（手数料定額タイプ・保証料金利上乗せ型） / rate_pct | 3.35 | raw/daishihokuetsu/kinri.txt | 固定金利選択型 / 当初固定 金利期間 3年 / 当初固定 金利期間 5年 / 当初固定 金利期間 10年 / 当初固定 金利期間 15年 / 当初固定 金利期間 20年 / 年2.850% / 年3.100% / 年3... |
| 固定金利選択型10年（手数料定額タイプ・保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/daishihokuetsu/teigaku.txt | ・保証会社事務取扱手数料（第四北越信用保証（株）の場合・お借り入れ時） 55,000円 |
| 固定金利選択型10年（手数料定額タイプ・保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.1 | raw/daishihokuetsu/kinri.txt | 第四北越信用保証（株）の保証料率は年0.1%、年0.15%、年0.2%、年0.25%、年0.3%、年0.4%の6段階あり、審査により決定いたします。 |
| 一般団体信用生命保険（カーディフ） / addon_pct | 0 | raw/daishihokuetsu/kinri.txt | 一般団体信用生命保険(カーディフ生命保険（株） / 不要 / 年0.1％ / |
| ガン保障付団体信用生命保険（カーディフ） / addon_pct | 0.1 | raw/daishihokuetsu/kinri.txt | ガン保障付団体信用生命保険（カーディフ生命保険（株）） / 年0.1％ / 年0.3％ / |
| 8疾病保障付団体信用生命保険（カーディフ） / addon_pct | 0.15 | raw/daishihokuetsu/kinri.txt | 8疾病保障付団体信用生命保険（カーディフ生命保険（株）・カーディフ損害保険（株）） / 年0.15％ / 年0.5％ / |
| 全疾病保障付団体信用生命保険（カーディフ） / addon_pct | 0.2 | raw/daishihokuetsu/kinri.txt | 全疾病保障付団体信用生命保険（カーディフ生命保険（株）・カーディフ損害保険（株）） / 年0.2％ / 年0.6％ / |
| がん保障特約付リビング・ニーズ特約付団体信用生命保険（地銀協） / addon_pct | 0.1 | raw/daishihokuetsu/kinri.txt | がん保障特約付リビング・ニーズ特約付団体信用生命保険（地銀協） / 年0.1％ / |
| ライフサポート団体信用生命保険（地銀協） / addon_pct | 0.3 | raw/daishihokuetsu/kinri.txt | ライフサポート団体信用生命保険（地銀協） / 年0.3％ / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 全額繰上返済手数料（変動金利期間中）。公式の金利一覧・商品概要（手数料定率/定額タイプ）・金利手数料ページには繰上返済手数料額の記載がなく、nullとした。`
- `-- TODO: 要一次資料確認: 保証料前払型の返済期間35年・借入100万円あたり保証料額。公式ページの例示は期間20年・2,000万円で296,680円（保証料率0.20%の場合）のみ確認できたためnullとした。`
- `-- TODO: 要一次資料確認: ライフサポート団信の上乗せ幅。2026年12月金利一覧および団信ラインアップでは年0.3%だが商品概要ページでは全疾病と合わせて0.2%上乗せと記載があり相違する。本JSONでは金利一覧の0.3%を採用した。`
- `-- TODO: 要一次資料確認: 全期間固定35年の自社商品の有無。公式サイトでは変動金利型と固定金利選択型（3/5/10/15/20年）のみ確認できた。`
- `-- TODO: 要一次資料確認: 商品概要説明書PDF（jutaku_teiritsu.pdf）はヘルパーで取得したがスキャン画像でテキスト抽出に失敗し引用できなかったため、HTML上の商品概要で代替した。`
- `-- TODO: 要一次資料確認: 保証会社事務取扱手数料は有担保型55,000円・無担保型11,000円と異なる。本JSONでは有担保型の55,000円を採用した。`

### 中央労働金庫 (`chuorokin`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:19:01+09:00 | 200 | pdf | <https://chuo.rokin.com/rate.pdf> | pdfs/chuorokin/kinri.pdf (+ raw/chuorokin/kinri.txt) |
| 2026-12-10T00:19:03+09:00 | 200 | html | <https://chuo.rokin.com/banking/loan/housing/beginner/secured> | raw/chuorokin/secured.txt (+ raw/chuorokin/secured.html) |
| 2026-12-10T00:19:04+09:00 | 200 | html | <https://chuo.rokin.com/banking/loan/housing/beginner/type> | raw/chuorokin/tesuryo.txt (+ raw/chuorokin/tesuryo.html) |
| 2026-12-10T00:19:05+09:00 | 200 | html | <https://chuo.rokin.com/banking/loan/housing/beginner/insurance> | raw/chuorokin/danshin.txt (+ raw/chuorokin/danshin.html) |
| 2026-12-10T00:19:09+09:00 | 200 | html | <https://chuo.rokin.com/banking/loan/housing/beginner/expenses> | raw/chuorokin/expenses.txt (+ raw/chuorokin/expenses.html) |
| 2026-12-10T00:19:10+09:00 | 200 | html | <https://chuo.rokin.com/banking/loan/housing/user/advance> | raw/chuorokin/advance.txt (+ raw/chuorokin/advance.html) |
| 2026-12-10T00:19:13+09:00 | 200 | pdf | <https://chuo.rokin.com/banking/loan/pdf/jyutak_loan_fixed_rate.pdf> | pdfs/chuorokin/gaiyo_teiritsu.pdf (+ raw/chuorokin/gaiyo_teiritsu.txt) |
| 2026-12-10T00:19:14+09:00 | 200 | pdf | <https://chuo.rokin.com/banking/loan/pdf/jyutak_loan_fixed_amount.pdf> | pdfs/chuorokin/gaiyo_teigaku.pdf (+ raw/chuorokin/gaiyo_teigaku.txt) |
| 2026-12-10T00:20:11+09:00 | rendered | html (rendered) | <https://chuo.rokin.com/banking/loan/housing/beginner/secured> | raw/chuorokin/securedRender.txt (+ raw/chuorokin/securedRender.html) |
| 2026-12-10T00:20:14+09:00 | rendered | html (rendered) | <https://chuo.rokin.com/banking/loan/housing> | raw/chuorokin/housing.txt (+ raw/chuorokin/housing.html) |
| 2026-12-10T00:34:17+09:00 | rendered | html (rendered) | <https://chuo.rokin.com/banking/rate/secured/> | raw/chuorokin/kinriRender.txt (+ raw/chuorokin/kinriRender.html) |
| 2026-12-10T00:34:58+09:00 | 200 | html | <https://chuo.rokin.com/banking/loan/housing/beginner/type/> | raw/chuorokin/tesuryoType.txt (+ raw/chuorokin/tesuryoType.html) |
| 2026-12-10T00:35:03+09:00 | 200 | html | <https://chuo.rokin.com/banking/loan/housing/beginner/insurance/> | raw/chuorokin/danshin.txt (+ raw/chuorokin/danshin.html) |
| 2026-12-10T00:35:11+09:00 | 200 | html | <https://chuo.rokin.com/banking/loan/housing/beginner/expenses/> | raw/chuorokin/syohi.txt (+ raw/chuorokin/syohi.html) |
| 2026-12-10T00:35:15+09:00 | 200 | html | <https://chuo.rokin.com/banking/loan/housing/user/advance/> | raw/chuorokin/kurikage.txt (+ raw/chuorokin/kurikage.html) |
| 2026-12-10T00:35:23+09:00 | 200 | html | <https://chuo.rokin.com/banking/loan/manual/> | raw/chuorokin/manualList.txt (+ raw/chuorokin/manualList.html) |
| 2026-12-10T00:35:51+09:00 | 200 | pdf | <https://chuo.rokin.com/banking/loan/pdf/jyutak_loan_fixed_amount.pdf> | pdfs/chuorokin/gaiyouTeigaku.pdf (+ raw/chuorokin/gaiyouTeigaku.txt) |
| 2026-12-10T00:35:54+09:00 | 200 | pdf | <https://chuo.rokin.com/banking/loan/pdf/jyutak_loan_fixed_rate.pdf> | pdfs/chuorokin/gaiyouTeiritsu.pdf (+ raw/chuorokin/gaiyouTeiritsu.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/chuorokin/kinriRender.txt | 画面更新日 2026年12月1日 |
| full_prepay_fee_yen | 3300 | raw/chuorokin/gaiyouTeigaku.txt | ① 変動金利型、全期間固定金利型…借入後 3 年以内……： 3,300 円（消費税込） 変動金利型、全期間固定金利型…借入後3 年超 5 年以内： 2,200 円（消費税込） 変動金利型、全期間固定金利型…借入後 5 年... |
| 変動金利（手数料定率型） / upfront_fee_pct | 2.2 | raw/chuorokin/gaiyouTeiritsu.txt | お申込案件 1 件につき、「ご融資金額×2.2％（消費税込）」の融資手数料が必要 |
| 変動金利（手数料定率型） / guarantee_rate_addon_pct | 0.1 | raw/chuorokin/gaiyouTeiritsu.txt | 【保証料率の例示】 年 0.10％～0.22％ |
| 変動金利（手数料定額型・保証料一括前払い方式） / rate_pct | 1.425 | raw/chuorokin/kinriRender.txt | 変動金利型 / 3.375% / 1.275%～1.365% / 1.425% / 1.525%～1.615% / |
| 変動金利（手数料定額型・保証料月次後払い方式） / rate_pct | 1.425 | raw/chuorokin/kinriRender.txt | 変動金利型 / 3.375% / 1.275%～1.365% / 1.425% / 1.525%～1.615% / |
| 変動金利（手数料定額型・保証料月次後払い方式） / guarantee_rate_addon_pct | 0.1 | raw/chuorokin/gaiyouTeigaku.txt | 【保証料率の例示】 年 0.10％～0.22％ |
| 当初10年固定（手数料定率型） / upfront_fee_pct | 2.2 | raw/chuorokin/gaiyouTeiritsu.txt | お申込案件 1 件につき、「ご融資金額×2.2％（消費税込）」の融資手数料が必要 |
| 当初10年固定（手数料定率型） / guarantee_rate_addon_pct | 0.1 | raw/chuorokin/gaiyouTeiritsu.txt | 【保証料率の例示】 年 0.10％～0.22％ |
| 当初10年固定（手数料定額型・保証料一括前払い方式） / rate_pct | 3.25 | raw/chuorokin/kinriRender.txt | 10年 / 5.050% / 3.100%～ 3.190% / 3.400%～ 3.490% / 3.250% / 3.550% / |
| 当初10年固定（手数料定額型・保証料月次後払い方式） / rate_pct | 3.25 | raw/chuorokin/kinriRender.txt | 10年 / 5.050% / 3.100%～ 3.190% / 3.400%～ 3.490% / 3.250% / 3.550% / |
| 当初10年固定（手数料定額型・保証料月次後払い方式） / guarantee_rate_addon_pct | 0.1 | raw/chuorokin/gaiyouTeigaku.txt | 【保証料率の例示】 年 0.10％～0.22％ |
| 全期間固定金利型（手数料定率型） / upfront_fee_pct | 2.2 | raw/chuorokin/gaiyouTeiritsu.txt | お申込案件 1 件につき、「ご融資金額×2.2％（消費税込）」の融資手数料が必要 |
| 全期間固定金利型（手数料定率型） / guarantee_rate_addon_pct | 0.1 | raw/chuorokin/gaiyouTeiritsu.txt | 【保証料率の例示】 年 0.10％～0.22％ |
| 全期間固定金利型（手数料定額型・保証料一括前払い方式） / rate_pct | 4.15 | raw/chuorokin/kinriRender.txt | 全期間固定金利型 / 6.100% / 4.000%～4.090% / 4.150% / 4.250%～4.340% / |
| 全期間固定金利型（手数料定額型・保証料月次後払い方式） / rate_pct | 4.15 | raw/chuorokin/kinriRender.txt | 全期間固定金利型 / 6.100% / 4.000%～4.090% / 4.150% / 4.250%～4.340% / |
| 全期間固定金利型（手数料定額型・保証料月次後払い方式） / guarantee_rate_addon_pct | 0.1 | raw/chuorokin/gaiyouTeigaku.txt | 【保証料率の例示】 年 0.10％～0.22％ |
| 変動金利（手数料定額型・保証料一括前払い方式） / rate_pct | 1.425 | raw/chuorokin/securedRender.txt | 変動金利型 手数料定率型 / 標準金利 年3.375% 適用金利 年1.275%〜年1.365% / 手数料定額型 （保証料一括前払い方式） / 標準金利 年3.375% 適用金利 年1.425% / |
| 変動金利（手数料定額型・保証料一括前払い方式） / upfront_fee_yen | 11000 | raw/chuorokin/secured.txt | 不動産担保取扱手数料 団体会員の構成員の方※1、生協会員の組合員および同一生計家族の方※2：11,000円（消費税込） 上記以外の一般勤労者の方※3：33,000円（消費税込） |
| 変動金利（手数料定額型・保証料月次後払い方式） / rate_pct | 1.425 | raw/chuorokin/securedRender.txt | 手数料定額型 （保証料一括前払い方式） / 標準金利 年3.375% 適用金利 年1.425% / 手数料定額型 （保証料月次後払い方式） / 標準金利 年3.375% 適用金利 年1.525%〜年1.615% / |
| 変動金利（手数料定額型・保証料月次後払い方式） / upfront_fee_yen | 11000 | raw/chuorokin/secured.txt | 不動産担保取扱手数料 団体会員の構成員の方※1、生協会員の組合員および同一生計家族の方※2：11,000円（消費税込） 上記以外の一般勤労者の方※3：33,000円（消費税込） |
| 変動金利（手数料定額型・保証料月次後払い方式） / guarantee_rate_addon_pct | 0.1 | raw/chuorokin/housing.txt | 変動金利 「団体会員」 年 1.275 % ～年 1.365 % ※ 保証料率年0.10%～年0.19%を含みます。 |
| ろうきん団信（一般団信） / addon_pct | 0 | raw/chuorokin/danshin.txt | ローン金利に保険料相当利率の上乗せはありません。 |
| 夫婦連生団信 / addon_pct | 0.1 | raw/chuorokin/danshin.txt | 夫婦連生団信をお選びの場合、保険料相当利率（=年0.1%）をローン金利に上乗せさせていただきます。 |
| 就業不能保障団信 / addon_pct | 0.1 | raw/chuorokin/danshin.txt | 就業不能保障団信 （団体信用就業不能保障保険） 死亡または高度障がいに加え、所定の就業不能状態が3カ月を超えて継続した場合には、それ以降の返済額相当額が就業不能給付金として支払われ、また、その状態が12カ月を超えて継続し... |
| がん団信 / addon_pct | 0.1 | raw/chuorokin/danshin.txt | がん団信（がん保障特約付リビング・ニーズ特約付団体信用生命保険） 死亡または高度障がいに加え、「悪性新生物」により、所定の給付事由に該当した場合、または「余命6カ月以内」と判断されたとき（医師の診断に基づき保険会社が判断... |
| ろうきんオールマイティ保障型団信（3大疾病） / addon_pct | 0.3 | raw/chuorokin/danshin.txt | ろうきんオールマイティ保障型団信 （3大疾病保障特約・障がい特約付団体信用生命保険） 死亡または高度障がいに加え、悪性新生物（ガン）、急性心筋梗塞、脳卒中により、所定の給付事由に該当した場合、また、ケガや病気を原因として... |
| 引受緩和団信（ワイド団信相当） / addon_pct | 0.3 | raw/chuorokin/gaiyouTeigaku.txt | 引受緩和団信は、保険会社から引受緩和団信の加入見込みがあると判断されたお客様が対象とな り、引受緩和団信の査定結果が承諾となった場合にご加入いただくことができます。保障内容は ろうきん団信と同様ですが、保険料相当利率とし... |
| 一般団信（ろうきん団信） / addon_pct | 0 | raw/chuorokin/danshin.txt | ローン金利に保険料相当利率の上乗せはありません。 |
| 引受緩和団信 / addon_pct | 0.3 | raw/chuorokin/danshin.txt | 健康上の理由により、ろうきん団信にご加入できない場合（ローン金利+年0.3%～年0.5%） 引受緩和団信 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 手数料定率型（融資手数料2.2%・保証料月次後払い方式）の公表適用金利（団体会員・変動年1.275%～1.365%・当初10年固定・当初期間引下げ型年3.100%～3.190%・全期間固定年4.000%～4.090%）には保証料率が含まれており、保証料上乗せを除いたrate_pctの絶対値が一次資料に明記されていないため、定率型3プランのrate_pctはnullとした。保証料率は商品概要説明書の例示・年0.10%～0.22%の下限0.10%をguarantee_rate_addon_pctに収録。手数料タイプ紹介ページの試算例（2026年10月1日現在・団体会員・変動・定率型年1.275%・一括型年1.425%・月次型年1.525%）も同値で、保証料込みの公表金利であることを裏付ける`
- `-- TODO: 要一次資料確認: 保証料一括前払額（35年・借入100万円あたり）は商品概要説明書（手数料定額型、2026年4月1日現在）の例示表に10年・20年・30年・40年分しかなく（団体会員の最低額は10年3,809円／20年7,225円／30年10,363円／40年13,274円、生協会員・その他の最低額は10年5,714円／20年10,837円／30年15,544円／40年19,911円）、35年分が明記されていないためguarantee_upfront_yen_per_million_35yは全プランnullとした（補間・推測は採用していない）`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は返済期間により階層がある（変動金利型・全期間固定金利型は借入後3年以内3,300円／3年超5年以内2,200円／5年超無料、固定金利特約型・上限金利特約型（LooF10）は特約期間中33,000円）。本JSONでは変動金利期間中・借入後3年以内の3,300円（消費税込）を収録した`
- `-- TODO: 要一次資料確認: 金利ミックス適用時の変動金利（団体会員・定率型年1.225%～1.315%（注5）等）は、変動金利型と全期間固定金利型または固定金利特約型20年（当初期間引下げ型）の金利ミックスで借入総額の30%以上が後者である場合の金利であり、単独の変動金利型プランとしては収録していない`
- `-- TODO: 要一次資料確認: 固定金利特約型は当初期間引下げ型を採用した（当初10年の一括前払い方式年3.250%）。全期間引下げ型（同年3.550%）は特約期間終了後も引下げが続く別区分のためfixed_10yとしては未収録。固定特約3年・5年・20年および上限金利特約型（LooF10）は本タスク指定の金利タイプ（変動・当初10年・全期間固定）以外のため未収録`
- `-- TODO: 要一次資料確認: 適用金利は最も優遇される「団体会員」の場合を採用した。生協会員・団体会員以外の場合（例・変動金利型・定額型一括前払い方式年1.525%～1.625%）は審査の結果によって決定され、本JSONには含めていない。適用金利の利用には給与振込・カードローン（マイプラン）等の契約条件がある（金利一覧注3）`
- `-- TODO: 要一次資料確認: 団信のがん団信は「がん50%／がん100%」といった付保割合別の上乗せ幅の明記がなく、がん団信として年0.1%上乗せのみ確認できたため、その名称・値で収録した。全疾病団信（全疾病100%）は公式商品に見当たらず（ろうきんオールマイティ保障型団信は3大疾病＋障がい特約）。就業不能保障団信・がん団信で夫婦連生団信を選択した場合の上乗せ（年0.3%）は単独加入の値とは異なるため本JSONのdanshinには含めていない`
- `-- TODO: 要一次資料確認: 商品概要説明書PDF（手数料定額型・手数料定率型）はいずれも「2026年4月1日現在」版であり、保証料率・保証料額例示および繰上返済手数料は同版に基づく。2026年12月適用の適用金利自体は「画面更新日 2026年12月1日」の不動産担保ローン金利一覧で確認した`

### 大垣共立銀行 (`ogaki`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:20:22+09:00 | 200 | html | <https://www.okb.co.jp/personal/home-loan/rate_plan.html> | raw/ogaki/kinriok.txt (+ raw/ogaki/kinriok.html) |
| 2026-12-10T00:20:23+09:00 | 200 | pdf | <https://www.okb.co.jp/assets/pdf/lineup/b01_01l.pdf> | pdfs/ogaki/gaiyo.pdf (+ raw/ogaki/gaiyo.txt) |
| 2026-12-10T00:20:24+09:00 | 200 | html | <https://faqsearch.okb.co.jp/faq_detail.html?id=10534> | raw/ogaki/danshin.txt (+ raw/ogaki/danshin.html) |
| 2026-12-10T00:20:25+09:00 | 200 | html | <https://faqsearch.okb.co.jp/faq_detail.html?id=10518> | raw/ogaki/shohi.txt (+ raw/ogaki/shohi.html) |
| 2026-12-10T00:20:33+09:00 | 200 | html | <https://www.okb.co.jp/personal/home-loan/loan01.html> | raw/ogaki/sim.txt (+ raw/ogaki/sim.html) |
| 2026-12-10T00:21:04+09:00 | 200 | html | <https://www.okb.co.jp/personal/home-loan/customer/customer01.html> | raw/ogaki/kuriage.txt (+ raw/ogaki/kuriage.html) |
| 2026-12-10T00:21:20+09:00 | 200 | html | <https://www.okb.co.jp/personal/home-loan/group/group04.html> | raw/ogaki/danshinZen.txt (+ raw/ogaki/danshinZen.html) |
| 2026-12-10T00:21:21+09:00 | 200 | html | <https://www.okb.co.jp/personal/home-loan/group/group05.html> | raw/ogaki/danshin35.txt (+ raw/ogaki/danshin35.html) |
| 2026-12-10T00:21:23+09:00 | 200 | html | <https://www.okb.co.jp/personal/home-loan/group/group06.html> | raw/ogaki/danshin35p.txt (+ raw/ogaki/danshin35p.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/ogaki/kinriok.txt | 上記金利は、2026年12月に借り入れした場合の金利であり、適用金利は毎月見直され、実際の借入日の金利が適用されます。 |
| full_prepay_fee_yen | 55000 | raw/ogaki/kuriage.txt | 「全額繰り上げ返済」には、借入契約ごとに55,000円（消費税込）の全額繰り上げ返済手数料が必要です |
| 変動金利（金利OKプラン・保証料一括前払型） / rate_pct | 1.525 | raw/ogaki/kinriok.txt | 金利変動型 / 年1.525％ / |
| 変動金利（金利OKプラン・保証料一括前払型） / upfront_fee_yen | 55000 | raw/ogaki/sim.txt | 事務手数料（消費税込） 55,000円 |
| 変動金利（金利OKプラン・保証料一括前払型） / guarantee_upfront_yen_per_million_35y | 20664 | raw/ogaki/shohi.txt | 住宅ローン「フットワーク」におけるご融資金額100万円あたりの期間別保証料（早見表） 5年 / 4,579円 / 10年 / 8,545円 / 15年 / 11,981円 / 20年 / 14,835円 / 25年 / ... |
| 変動金利（金利OKプラン・保証料後払方式） / rate_pct | 1.525 | raw/ogaki/kinriok.txt | 金利変動型 / 年1.525％ / |
| 変動金利（金利OKプラン・保証料後払方式） / upfront_fee_yen | 55000 | raw/ogaki/sim.txt | 事務手数料（消費税込） 55,000円 |
| 当初10年固定（金利OKプラン・保証料一括前払型） / rate_pct | 4.35 | raw/ogaki/kinriok.txt | 固定金利選択型10年 / 年4.350％ / |
| 当初10年固定（金利OKプラン・保証料一括前払型） / upfront_fee_yen | 55000 | raw/ogaki/sim.txt | 事務手数料（消費税込） 55,000円 |
| 当初10年固定（金利OKプラン・保証料一括前払型） / guarantee_upfront_yen_per_million_35y | 20664 | raw/ogaki/shohi.txt | 住宅ローン「フットワーク」におけるご融資金額100万円あたりの期間別保証料（早見表） 5年 / 4,579円 / 10年 / 8,545円 / 15年 / 11,981円 / 20年 / 14,835円 / 25年 / ... |
| 当初10年固定（金利OKプラン・保証料後払方式） / rate_pct | 4.35 | raw/ogaki/kinriok.txt | 固定金利選択型10年 / 年4.350％ / |
| 当初10年固定（金利OKプラン・保証料後払方式） / upfront_fee_yen | 55000 | raw/ogaki/sim.txt | 事務手数料（消費税込） 55,000円 |
| 一般団信（地銀協団体信用生命保険） / addon_pct | 0 | raw/ogaki/danshin.txt | 地銀協団体信用生命保険 / 上乗せなし / |
| 全疾病保障付団体信用生命保険 / addon_pct | 0.1 | raw/ogaki/danshin.txt | 全疾病保障付団体信用生命保険 / 年0.1％ / |
| 3大疾病＋5つの重度慢性疾患保障付団体信用生命保険 / addon_pct | 0.2 | raw/ogaki/danshin.txt | 3大疾病＋5つの重度慢性疾患保障付団体信用生命保険 / 年0.2％ / |
| 3大疾病＋5つの重度慢性疾患保障付団体信用生命保険プレミアム / addon_pct | 0.3 | raw/ogaki/danshin.txt | 3大疾病＋5つの重度慢性疾患保障付団体信用生命保険プレミアム / 年0.3％ / |
| 加入条件緩和型団体信用生命保険 / addon_pct | 0.5 | raw/ogaki/danshin.txt | 加入条件緩和型団体信用生命保険 / 年0.5％ / |
| 夫婦連生団体信用生命保険 / addon_pct | 0.25 | raw/ogaki/danshin.txt | 夫婦連生団体信用生命保険 / 年0.25％ / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 保証料後払方式の金利上乗せ率（年%）が公式資料に数値で掲載されておらず確認できない`
- `-- TODO: 要一次資料確認: フラット35（全期間固定）の2026年12月適用金利が公式ページに数値掲載されていない`
- `-- TODO: 要一次資料確認: 団信の金利上乗せ幅は公式FAQ（2024年10月1日現在）に基づく。2026年12月時点の金利OKプランページには年0.10％～年0.50％の範囲表示のみあり、種別ごとの幅の最新個別ページでの再確認が望ましい`

### 山口銀行 (`yamaguchi`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:20:07+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/personal/borrow/house/loan> | raw/yamaguchi/loan.txt (+ raw/yamaguchi/loan.html) |
| 2026-12-10T00:20:08+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/outline/rates/loan> | raw/yamaguchi/rates.txt (+ raw/yamaguchi/rates.html) |
| 2026-12-10T00:20:10+09:00 | 200 | pdf | <https://www.yamaguchibank.co.jp/personal/borrow/house/pdf/manual.pdf> | pdfs/yamaguchi/manual.pdf (+ raw/yamaguchi/manual.txt) |
| 2026-12-10T00:20:28+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/personal/borrow/house/> | raw/yamaguchi/house.txt (+ raw/yamaguchi/house.html) |
| 2026-12-10T00:20:28+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/personal/borrow/house/maruwakari/dansin/> | raw/yamaguchi/danshin.txt (+ raw/yamaguchi/danshin.html) |
| 2026-12-10T00:20:29+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/personal/borrow/house/flat35/> | raw/yamaguchi/flat35.txt (+ raw/yamaguchi/flat35.html) |
| 2026-12-10T00:20:45+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/personal/borrow/house/tesuuryougata/> | raw/yamaguchi/tesuryo.txt (+ raw/yamaguchi/tesuryo.html) |
| 2026-12-10T00:20:56+09:00 | 200 | pdf | <https://www.yamaguchibank.co.jp/personal/borrow/house/tesuuryougata/pdf/manual.pdf> | pdfs/yamaguchi/tesuryomanual.pdf (+ raw/yamaguchi/tesuryomanual.txt) |
| 2026-12-10T00:34:58+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/personal/borrow/house/> | raw/yamaguchi/house.txt (+ raw/yamaguchi/house.html) |
| 2026-12-10T00:34:59+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/personal/borrow/house/loan/> | raw/yamaguchi/loan.txt (+ raw/yamaguchi/loan.html) |
| 2026-12-10T00:35:00+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/personal/borrow/house/tesuuryougata/> | raw/yamaguchi/tesuuryo.txt (+ raw/yamaguchi/tesuuryo.html) |
| 2026-12-10T00:35:01+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/outline/rates/loan/> | raw/yamaguchi/kinri.txt (+ raw/yamaguchi/kinri.html) |
| 2026-12-10T00:35:14+09:00 | 200 | pdf | <https://www.yamaguchibank.co.jp/personal/borrow/house/pdf/manual.pdf> | pdfs/yamaguchi/manual.pdf (+ raw/yamaguchi/manual.txt) |
| 2026-12-10T00:35:14+09:00 | 200 | pdf | <https://www.yamaguchibank.co.jp/personal/borrow/house/tesuuryougata/pdf/manual.pdf> | pdfs/yamaguchi/manual_tesuuryo.pdf (+ raw/yamaguchi/manual_tesuuryo.txt) |
| 2026-12-10T00:35:15+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/personal/borrow/house/maruwakari/dansin/> | raw/yamaguchi/danshin.txt (+ raw/yamaguchi/danshin.html) |
| 2026-12-10T00:35:16+09:00 | 200 | html | <https://www.yamaguchibank.co.jp/outline/fee/> | raw/yamaguchi/fee.txt (+ raw/yamaguchi/fee.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/yamaguchi/loan.txt | ※2026年12月1日～2026年12月31日までにお借入いただいた場合の適用金利となります。 |
| full_prepay_fee_yen | 11000 | raw/yamaguchi/manual.txt | 期限前完済 11,000円（うち消費税等1,000円） |
| 変動金利（保証料一括前払い型） / rate_pct | 1.625 | raw/yamaguchi/loan.txt | 変動金利 / 年1.625% |
| 変動金利（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/yamaguchi/manual.txt | 11 手数料等 (1) 事務取扱手数料 55,000円（うち消費税等5,000円） |
| 変動金利（保証料金利上乗せ型） / rate_pct | 1.625 | raw/yamaguchi/loan.txt | 変動金利 / 年1.625% |
| 変動金利（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/yamaguchi/manual.txt | 11 手数料等 (1) 事務取扱手数料 55,000円（うち消費税等5,000円） |
| 変動金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.1 | raw/yamaguchi/manual.txt | 10 保証料 年0.1％～年0.5％ 保証料の支払方法には「一括前払い方式」と「金利上乗せ方式」があります。 |
| 当初3年固定金利（保証料一括前払い型） / rate_pct | 2.85 | raw/yamaguchi/loan.txt | 3年 固定金利 / 年2.850% |
| 当初3年固定金利（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/yamaguchi/manual.txt | 11 手数料等 (1) 事務取扱手数料 55,000円（うち消費税等5,000円） |
| 当初3年固定金利（保証料金利上乗せ型） / rate_pct | 2.85 | raw/yamaguchi/loan.txt | 3年 固定金利 / 年2.850% |
| 当初3年固定金利（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/yamaguchi/manual.txt | 11 手数料等 (1) 事務取扱手数料 55,000円（うち消費税等5,000円） |
| 当初3年固定金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.1 | raw/yamaguchi/manual.txt | 10 保証料 年0.1％～年0.5％ 保証料の支払方法には「一括前払い方式」と「金利上乗せ方式」があります。 |
| 当初5年固定金利（保証料一括前払い型） / rate_pct | 3.05 | raw/yamaguchi/loan.txt | 5年 固定金利 / 年3.050% |
| 当初5年固定金利（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/yamaguchi/manual.txt | 11 手数料等 (1) 事務取扱手数料 55,000円（うち消費税等5,000円） |
| 当初5年固定金利（保証料金利上乗せ型） / rate_pct | 3.05 | raw/yamaguchi/loan.txt | 5年 固定金利 / 年3.050% |
| 当初5年固定金利（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/yamaguchi/manual.txt | 11 手数料等 (1) 事務取扱手数料 55,000円（うち消費税等5,000円） |
| 当初5年固定金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.1 | raw/yamaguchi/manual.txt | 10 保証料 年0.1％～年0.5％ 保証料の支払方法には「一括前払い方式」と「金利上乗せ方式」があります。 |
| 当初10年固定金利（保証料一括前払い型） / rate_pct | 3.55 | raw/yamaguchi/loan.txt | 10年 固定金利 / 年3.550% |
| 当初10年固定金利（保証料一括前払い型） / upfront_fee_yen | 55000 | raw/yamaguchi/manual.txt | 11 手数料等 (1) 事務取扱手数料 55,000円（うち消費税等5,000円） |
| 当初10年固定金利（保証料金利上乗せ型） / rate_pct | 3.55 | raw/yamaguchi/loan.txt | 10年 固定金利 / 年3.550% |
| 当初10年固定金利（保証料金利上乗せ型） / upfront_fee_yen | 55000 | raw/yamaguchi/manual.txt | 11 手数料等 (1) 事務取扱手数料 55,000円（うち消費税等5,000円） |
| 当初10年固定金利（保証料金利上乗せ型） / guarantee_rate_addon_pct | 0.1 | raw/yamaguchi/manual.txt | 10 保証料 年0.1％～年0.5％ 保証料の支払方法には「一括前払い方式」と「金利上乗せ方式」があります。 |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/yamaguchi/tesuuryo.txt | 融資手数料 / お借入時にご融資金額に対し2.20%（消費税込） / |
| 変動金利（融資手数料型） / guarantee_rate_addon_pct | 0.1 | raw/yamaguchi/manual_tesuuryo.txt | 11 保証料 年0.1％～年0.5％ 保証料の支払方法は、「金利上乗せ方式」となります。 |
| 変動金利（融資手数料型） / rate_pct | 1.525 | raw/yamaguchi/tesuryo.txt | 変動金利 （保証料込） / 年1.525% ～ 1.825% |
| 変動金利（融資手数料型） / upfront_fee_pct | 2.2 | raw/yamaguchi/tesuryo.txt | 融資手数料 / お借入時にご融資金額に対し2.20%（消費税込） |
| 全期間固定35年（機構買取型フラット35・通常方式） / rate_pct | 4.07 | raw/yamaguchi/rates.txt | 融資率 9割以下※3 / 融資率 9割超※3 / 固定金利(2026年12月融資分) / 通常方式※1 / 返済期間20年以下 / 年3.750％ / 年3.860％ / 返済期間21年以上 / 年4.070％ / 年4... |
| 全期間固定35年（機構買取型フラット35・通常方式） / upfront_fee_yen | 55000 | raw/yamaguchi/rates.txt | ※1融資手数料：55,000円（うち消費税等5,000円）の場合 |
| 全期間固定35年（機構買取型フラット35・手数料方式） / rate_pct | 3.85 | raw/yamaguchi/rates.txt | 融資率 9割以下※3 / 融資率 9割超※3 / 固定金利(2026年12月融資分) / 通常方式※1 / 返済期間20年以下 / 年3.750％ / 年3.860％ / 返済期間21年以上 / 年4.070％ / 年4... |
| 全期間固定35年（機構買取型フラット35・手数料方式） / upfront_fee_pct | 2.2 | raw/yamaguchi/rates.txt | ※2融資手数料：融資金額の2.2％（消費税込）の場合 |
| がん保障特約付団信 / addon_pct | 0 | raw/yamaguchi/house.txt | がん保障特約付住宅ローン通常金利上乗せなし！※ |
| 3大疾病保障特約付団信 / addon_pct | 0.2 | raw/yamaguchi/danshin.txt | 金利は、通常の住宅ローン金利に年０.２％上乗せとなります。 |
| 八大疾病保障特約付団信 / addon_pct | 0.2 | raw/yamaguchi/danshin.txt | 金利は、通常の住宅ローン金利に年０.２％上乗せとなります。 |
| 就業不能特約付団信（申込年齢51歳以上は年0.2%上乗せ） / addon_pct | 0 | raw/yamaguchi/house.txt | 就業不能特約付住宅ローン通常金利上乗せなし！※ |
| 夫婦連生団信付 / addon_pct | 0.1 | raw/yamaguchi/danshin.txt | 金利は、通常の住宅ローン金利に年０.１％上乗せとなります。 |
| がん診断保険金特約付団信（がん100%相当） / addon_pct | 0 | raw/yamaguchi/loan.txt | がん団信は金利上乗せなしで ご利用可能！ がん団信は金利の上乗せ不要です。安心の保障をおトクにご利用いただけます。 |
| 就業不能保障特約付団信 / addon_pct | 0 | raw/yamaguchi/house.txt | 就業不能特約付住宅ローン通常金利上乗せなし！※ |
| 夫婦連生団信付住宅ローン / addon_pct | 0.1 | raw/yamaguchi/house.txt | 夫婦連生特約付住宅ローン通常金利＋0.1%※ |
| フラット35新機構団信デュエット（夫婦連生団信） / addon_pct | 0.18 | raw/yamaguchi/rates.txt | 新機構団信デュエット（夫婦連生団信）の場合 / 新機構団信付の【フラット35】の借入金利+0.18％ / |
| フラット35新3大疾病付機構団信 / addon_pct | 0.24 | raw/yamaguchi/rates.txt | 新3大疾病付機構団信の場合 / 新機構団信付の【フラット35】の借入金利+0.24％ / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: YCG住宅ローン保証料一括前払い方式の借入100万円あたり最安ランクの保証料（商品概要説明書の例示は借入1000万円・保証料率年0.2%・35年242,390円のみで、最安ランク年0.1%相当額の明示なし）`
- `-- TODO: 要一次資料確認: YCG住宅ローン（融資手数料型）の保証料上乗せを除いた変動適用金利（表示年1.525%～1.825%は保証料込のため保証料を除いた絶対値の明示なし）`
- `-- TODO: 要一次資料確認: 一般団信単独の金利上乗せ幅（がん保障特約付は上乗せなしと明記されているが、一般団信単独の上乗せ明示なし）`

### 肥後銀行 (`higo`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:21:32+09:00 | 200 | html | <https://www.higobank.co.jp/rate/loanrate.html> | raw/higo/loanrate.txt (+ raw/higo/loanrate.html) |
| 2026-12-10T00:21:32+09:00 | 200 | html | <https://www.higobank.co.jp/individual/loan/home/> | raw/higo/home.txt (+ raw/higo/home.html) |
| 2026-12-10T00:22:08+09:00 | 200 | html | <https://www.higobank.co.jp/individual/loan/home/lineup.html> | raw/higo/lineup.txt (+ raw/higo/lineup.html) |
| 2026-12-10T00:22:09+09:00 | 200 | html | <https://www.higobank.co.jp/individual/loan/home/premiumplan.html> | raw/higo/premium.txt (+ raw/higo/premium.html) |
| 2026-12-10T00:22:10+09:00 | 200 | html | <https://www.higobank.co.jp/individual/loan/home/group_insurance.html> | raw/higo/danshin.txt (+ raw/higo/danshin.html) |
| 2026-12-10T00:22:36+09:00 | 200 | html | <https://www.higobank.co.jp/individual/description.html> | raw/higo/gaiyou_list.txt (+ raw/higo/gaiyou_list.html) |
| 2026-12-10T00:22:46+09:00 | 200 | pdf | <https://www.higobank.co.jp/individual/pdf/loan_housing.pdf> | pdfs/higo/gaiyou.pdf (+ raw/higo/gaiyou.txt) |
| 2026-12-10T00:23:01+09:00 | 200 | pdf | <https://www.higobank.co.jp/individual/pdf/loan_housing_premium.pdf> | pdfs/higo/gaiyou_premium.pdf (+ raw/higo/gaiyou_premium.txt) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/higo/loanrate.txt | 2026年12月01日 ～ 2026年12月31日 |
| full_prepay_fee_yen | 5500 | raw/higo/gaiyou.txt | 〇「変動金利型」の場合…5,500 円（消費税込）（※） |
| 変動金利（金利プラン・手数料定率型） / rate_pct | 1.525 | raw/higo/lineup.txt | 変動金利 手数料定率型 （借入金額×2.2％） / 手数料定額型 （55,000円） / 年1.525％ （変動金利選択中は基準金利からずっと年▲2.100％） |
| 変動金利（金利プラン・手数料定率型） / upfront_fee_pct | 2.2 | raw/higo/gaiyou.txt | 「定率型」借入金額×2.2％（消費税込） |
| 変動金利（金利プラン・手数料定額型） / rate_pct | 1.725 | raw/higo/lineup.txt | 手数料定額型 （55,000円） / 年1.525％ （変動金利選択中は基準金利からずっと年▲2.100％） / 年1.725％ （変動金利選択中は基準金利からずっと年▲1.900％） / |
| 変動金利（金利プラン・手数料定額型） / upfront_fee_yen | 55000 | raw/higo/gaiyou.txt | 「定額型」55,000 円（消費税込） |
| 当初3年固定（金利プラン・手数料定額型） / rate_pct | 3.175 | raw/higo/lineup.txt | 手数料定額型 （55,000円） / 当初 3年固定 / 3.175% / |
| 当初3年固定（金利プラン・手数料定額型） / upfront_fee_yen | 55000 | raw/higo/gaiyou.txt | 「定額型」55,000 円（消費税込） |
| 当初5年固定（金利プラン・手数料定額型） / rate_pct | 3.35 | raw/higo/lineup.txt | 当初 5年固定 / 3.350% / |
| 当初5年固定（金利プラン・手数料定額型） / upfront_fee_yen | 55000 | raw/higo/gaiyou.txt | 「定額型」55,000 円（消費税込） |
| 当初10年固定（金利プラン・手数料定額型） / rate_pct | 3.825 | raw/higo/lineup.txt | 当初 10年固定 / 3.825% / |
| 当初10年固定（金利プラン・手数料定額型） / upfront_fee_yen | 55000 | raw/higo/gaiyou.txt | 「定額型」55,000 円（消費税込） |
| 変動金利（プレミアムプラン・定率型） / rate_pct | 1.375 | raw/higo/premium.txt | 定率型 事務取扱手数料： お借入金額×2.2％ （消費税込） / 住宅ローン団体信用生命保険付保 （死亡・高度障害） / 変動金利 / 年1.375％ 基準金利より 年▲2.250％ / |
| 変動金利（プレミアムプラン・定率型） / upfront_fee_pct | 2.2 | raw/higo/gaiyou_premium.txt | 【定率型】借入金額×2.2％（消費税込） |
| 変動金利（プレミアムプラン・定額型） / rate_pct | 1.65 | raw/higo/premium.txt | 定額型 事務取扱手数料： 55,000円 （消費税込） / 死亡・高度障害/がん保障 プラン付 / 全疾病保障 プラン付 / 変動金利 / 年1.650％ 基準金利より 年▲1.975％ / |
| 変動金利（プレミアムプラン・定額型） / upfront_fee_yen | 55000 | raw/higo/gaiyou_premium.txt | 【定額型】55,000 円（消費税込） |
| 一般団信 / addon_pct | 0 | raw/higo/danshin.txt | 保険料 （金利に上乗せ） / なし / |
| がん保障特約付団体信用生命保険 / addon_pct | 0.15 | raw/higo/gaiyou.txt | ｢がん保障特約付団体信用生命保険｣をセットすることができます。セットする場合の適用金利は、本ローン金利＋０.１５％となります。 |
| がん保障プラン / addon_pct | 0 | raw/higo/danshin.txt | がん保障プラン がんと診断されたら 皮膚の悪性黒色腫以外の皮膚がん、上皮内がん（上皮内新生物）、大腸の粘膜内がん、膀胱や尿路、乳管等の非侵潤がんはお支払いの対象となりません。 保険料は肥後銀行が負担！ 住宅ローンの残高が... |
| 全疾病保障プラン / addon_pct | 0.2 | raw/higo/gaiyou.txt | 「全疾病保障プラン」をセットすることができます。 セットする場合の適用金利は、本ローン金利＋０.２％となります。 |
| 3大疾病保障特約付団体信用生命保険 / addon_pct | 0.3 | raw/higo/gaiyou.txt | ｢３大疾病保障特約付団体信用生 命保険｣をセットすることができます。セットする場合の適用金 利は、本ローン金 利＋０.３％となります。 |
| 引受緩和特約付団体信用生命保険（ワイド団信） / addon_pct | 0.3 | raw/higo/gaiyou.txt | 引受緩和特約付 健康上の理由から一般団信にご加入いただけない場合に、引受基準を緩和して、 団体信用生命保険 審査を行う場合にご利用いただけます。保障の内容は、死亡または所定の高度障 害状態となられた場合、住宅ローン残高の... |
| 連生団信（一般） / addon_pct | 0.15 | raw/higo/gaiyou.txt | セットする場合の適用金利は、本ローン金利＋０.１５～０.２％となります。 |
| 連生がん保障プラン / addon_pct | 0.3 | raw/higo/gaiyou.txt | セットする場合の適 用金利は、本ローン金利＋０.３％となります。 |
| 債務返済支援保険 / addon_pct | 0.2 | raw/higo/gaiyou.txt | 「債務返済支援保険」は病気・ケガによる入院等で就業できなくなった場合に返 済金を保険金でカバー（月額返済補償）する保険です。本ローンにセットする場合 ８大疾病補償付 の適用金利は、本ローン金利＋０.２％となります。 |
| 8大疾病補償付債務返済支援保険 / addon_pct | 0.1 | raw/higo/gaiyou.txt | する保険です。本ローンにセットする場合の適 用金利は、本ローン金利＋０.１％となります。 |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 保証料の金額・上乗せ率。金利プランの適用金利には保証会社の保証料（後払）が含まれると公式頁に明記されているが、その幅（年%）も一括前払い額も商品概要説明書PDF（loan_housing.pdf／loan_housing_premium.pdf）を含め開示がなく分離できないため、guarantee_rate_addon_pctとguarantee_upfront_yen_per_million_35yは全プランnullとした。rate_pctは公表金利のまま収録した`
- `-- TODO: 要一次資料確認: 金利プランの金利はZEH基準該当等の所定条件を満たす場合の値で、条件を満たさない場合は+0.075%上乗せ。+0.075%版は別プランとして収録していない`
- `-- TODO: 要一次資料確認: プレミアムプランは年収700万円以上（連帯債務収入合算900万円以上）または正規公務員等の条件付きで変動金利のみ。プレミアムプラン頁自体に2026年12月の明記はないが、ローン金利一覧2026年12月分に同値（定率型1.375%～・定額型1.650%～）が掲載されていることを根拠に収録した。保証料が金利に含まれるかも要確認`
- `-- TODO: 要一次資料確認: がん保障プランの金利上乗せ。団信頁では保険料は肥後銀行負担（上乗せなし）と読めるが、プレミアムプラン頁の定率型では一般団信1.375%に対しがん保障プラン付1.475%（+0.1%相当）と表示される。標準プランでは0として収録し、プレミアムプランでの扱いは要確認`
- `-- TODO: 要一次資料確認: 連生団信（一般）の上乗せは商品概要で年+0.15～0.2%と幅があり下限0.15を収録した。団信頁の表では連生団信+0.15%または+0.25%、連生がん保障+0.3%と記載され商品概要と一部相違する`
- `-- TODO: 要一次資料確認: 全期間固定35年。肥後銀行住宅ローン自体に全期間固定はなく、当初固定（3年・5年・10年）選択型のみ。証券化住宅ローン「ひごフラット35」があるが、適用金利は借入期間・借入金額割合・団信加入等で区分されるため本JSONには収録していない`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は変動金利型5,500円（税込）を収録した。ホームページ申込の一部繰上返済（期間短縮のみ）の無料特例は全額繰上には適用されないと商品概要に記載されているが、インターネットバンキングでの全額繰上の扱いは要確認`

### 北海道銀行 (`hokkaido`)

**取得した一次資料**

| 取得日時 | HTTP | 種別 | URL | 保存先 |
|---|---|---|---|---|
| 2026-12-10T00:22:20+09:00 | 200 | html | <https://www.hokkaidobank.co.jp/kinri/new_loan.html> | raw/hokkaido/kinri_new.txt (+ raw/hokkaido/kinri_new.html) |
| 2026-12-10T00:22:34+09:00 | 200 | html | <https://www.hokkaidobank.co.jp/loan/jyutaku/kinri-kinds/hendokinri.html> | raw/hokkaido/hendo.txt (+ raw/hokkaido/hendo.html) |
| 2026-12-10T00:22:52+09:00 | 200 | html | <https://www.hokkaidobank.co.jp/loan/jyutaku/kinri-kinds/koteikinri_sentaku.html> | raw/hokkaido/kotei.txt (+ raw/hokkaido/kotei.html) |
| 2026-12-10T00:22:58+09:00 | 200 | html | <https://www.hokkaidobank.co.jp/loan/jyutaku/kinri-kinds/tesuryo_teiritsu.html> | raw/hokkaido/tesuryo.txt (+ raw/hokkaido/tesuryo.html) |
| 2026-12-10T00:23:06+09:00 | 200 | pdf | <https://www.hokkaidobank.co.jp/pdf/20221001_housing.pdf> | pdfs/hokkaido/gaiyo.pdf (+ raw/hokkaido/gaiyo.txt) |
| 2026-12-10T00:23:20+09:00 | 200 | pdf | <https://www.hokkaidobank.co.jp/pdf/20221001_housing_fixedrate.pdf> | pdfs/hokkaido/gaiyo_fixed.pdf (+ raw/hokkaido/gaiyo_fixed.txt) |
| 2026-12-10T00:23:27+09:00 | 200 | pdf | <https://www.hokkaidobank.co.jp/documents/pamphlet_jutaku_loan.pdf> | pdfs/hokkaido/pamphlet.pdf (+ raw/hokkaido/pamphlet.txt) |
| 2026-12-10T00:23:38+09:00 | 200 | html | <https://www.hokkaidobank.co.jp/loan/jyutaku/danshin/> | raw/hokkaido/danshin.txt (+ raw/hokkaido/danshin.html) |
| 2026-12-10T00:24:23+09:00 | 200 | html | <https://www.hokkaidobank.co.jp/loan/jyutaku/net-loan/> | raw/hokkaido/netloan.txt (+ raw/hokkaido/netloan.html) |
| 2026-12-10T00:24:34+09:00 | 200 | html | <https://www.hokkaidobank.co.jp/loan/lineup/flat35.html> | raw/hokkaido/flat35.txt (+ raw/hokkaido/flat35.html) |
| 2026-12-10T00:24:48+09:00 | 200 | html | <https://www.hokkaidobank.co.jp/loan/jyutaku/kinri-kinds/simple_plan.html> | raw/hokkaido/simple.txt (+ raw/hokkaido/simple.html) |

**検証済みの値（引用つき）**

| 項目 | 値 | 出典ファイル | 引用（抜粋） |
|---|---|---|---|
| rate_month | 2026-12 | raw/hokkaido/kinri_new.txt | ローン金利：2026年12月10日現在 |
| full_prepay_fee_yen | 0 | raw/hokkaido/netloan.txt | 繰上返済手数料も金利種類変更手数料も無料！ ご返済金額、金利の種類にかかわらず、繰上返済手数料が0円 |
| 変動金利型（道銀住宅ローン） / rate_pct | 2.075 | raw/hokkaido/kinri_new.txt | 道銀住宅ローン変動金利型 「道銀住宅ローン変動金利型」について詳しく見る 金利タイプ / 新規受付 金利 / 基準金利 引下げ利率 / 変動金利型 / 2.075% / |
| 変動金利型（道銀住宅ローン） / upfront_fee_yen | 27500 | raw/hokkaido/gaiyo.txt | 住宅新築・ご購入・リフォーム等の場合 ：27,500 円（消費税込） |
| 固定金利選択型・当初10年固定（道銀住宅ローン） / rate_pct | 2.75 | raw/hokkaido/kotei.txt | 固定金利選択型 特約10年 年 2.75 % |
| 固定金利選択型・当初10年固定（道銀住宅ローン） / upfront_fee_yen | 27500 | raw/hokkaido/gaiyo.txt | 住宅新築・ご購入・リフォーム等の場合 ：27,500 円（消費税込） |
| 固定金利選択型・当初10年固定（シンプルプラン） / rate_pct | 2.65 | raw/hokkaido/simple.txt | 固定金利選択型 特約10年 年 2.65 % |
| 固定金利選択型・当初10年固定（シンプルプラン） / upfront_fee_yen | 27500 | raw/hokkaido/gaiyo.txt | 住宅新築・ご購入・リフォーム等の場合 ：27,500 円（消費税込） |
| 固定金利選択型・当初3年固定（手数料定率型） / rate_pct | 1 | raw/hokkaido/tesuryo.txt | 固定金利選択型 特約3年 年 1.00 % |
| 固定金利選択型・当初3年固定（手数料定率型） / upfront_fee_pct | 1.1 | raw/hokkaido/gaiyo_fixed.txt | (1) 固定金利選択型特約期間 3 年の場合：ご融資金額×1.10％（税込） |
| 固定金利選択型・当初5年固定（手数料定率型） / rate_pct | 1.91 | raw/hokkaido/tesuryo.txt | 固定金利選択型 特約5年 年 1.91 % |
| 固定金利選択型・当初5年固定（手数料定率型） / upfront_fee_pct | 2.2 | raw/hokkaido/gaiyo_fixed.txt | (2) 固定金利選択型特約期間 5 年の場合：ご融資金額×2.20％（税込） |
| 全期間固定35年（証券化ローン・フラット35・事務手数料定額型） / rate_pct | 4.07 | raw/hokkaido/kinri_new.txt | （1） 事務取扱 手数料 49,500円 (消費税込)の場合 / 年3.75% / 年3.86% / 年4.07% / |
| 全期間固定35年（証券化ローン・フラット35・事務手数料定額型） / upfront_fee_yen | 49500 | raw/hokkaido/flat35.txt | 次の2つよりどちらかをお選びいただきます。 (1) 49,500円（消費税込） |
| 全期間固定35年（証券化ローン・フラット35・手数料前取方式） / rate_pct | 3.85 | raw/hokkaido/kinri_new.txt | （2） 事務取扱 手数料 前取方式 融資金額 ×2.2％ (消費税込) の場合 / 年3.53% / 年3.64% / 年3.85% / |
| 全期間固定35年（証券化ローン・フラット35・手数料前取方式） / upfront_fee_pct | 2.2 | raw/hokkaido/flat35.txt | (2) 融資金額×2.20％（消費税込） |
| 一般団信（死亡・高度障害保障） / addon_pct | 0 | raw/hokkaido/hendo.txt | 満31歳以上51歳未満 / 金利の上乗せなし |
| 8疾病保障（満31歳以上51歳未満） / addon_pct | 0 | raw/hokkaido/hendo.txt | 満31歳以上51歳未満 / 金利の上乗せなし |
| 8疾病保障（満51歳以上71歳未満） / addon_pct | 0.15 | raw/hokkaido/hendo.txt | 満51歳以上71歳未満 / 上乗せなし / 年 0.15％ / |
| 全疾病保障（満18歳以上31歳未満） / addon_pct | 0 | raw/hokkaido/danshin.txt | 30歳までの方なら全疾病保障が 金利上乗せなしでご利用できます |
| 全疾病保障（満31歳以上51歳未満） / addon_pct | 0.1 | raw/hokkaido/hendo.txt | 満31歳以上51歳未満 / 金利の上乗せなし / 年 0.10％ / |
| 全疾病保障（満51歳以上71歳未満） / addon_pct | 0.4 | raw/hokkaido/hendo.txt | 満51歳以上71歳未満 / 上乗せなし / 年 0.15％ / 年 0.40％ / |

**未取得・要確認**

- `-- TODO: 要一次資料確認: 保証料の方式。商品概要説明書（2022年10月1日現在）および手数料定率型の商品概要説明書（2024年7月10日現在）とも「保証料はお客さまからお支払いいただく金利の中から銀行が保証会社に支払います」とあり、保証料の一括前払額（35年・100万円あたり）および金利上乗せ率の表示がないため guarantee_upfront_yen_per_million_35y と guarantee_rate_addon_pct はnullとした。`
- `-- TODO: 要一次資料確認: 標準型の事務手数料27,500円は住宅新築・リフォーム等の場合。中古住宅ご購入の場合は無料、借り換えの場合は49,500円と使途により異なる。本JSONでは新規借入（新築・購入）の代表値として27,500円を採用した。`
- `-- TODO: 要一次資料確認: 団信の上乗せ金利は借入時の年齢により異なる。8疾病保障は満51歳未満上乗せなし・満51歳以上71歳未満は年0.15%、全疾病保障は満31歳未満上乗せなし・満31歳以上51歳未満は年0.10%・満51歳以上71歳未満は年0.40%として年齢帯ごとに記載した。がん保障特約は8疾病保障プランに含まれるもので単独の上乗せ幅の表示はなく、ワイドカバー団信は「所定の利率を上乗せ」とあるのみで数値が確認できない。`
- `-- TODO: 要一次資料確認: 全額繰上返済手数料は住宅ローンネット手続き（インターネット）では0円。店頭窓口で申し込む場合は当行所定の手数料がかかるとあるが、商品概要説明書に金額の記載がなく「別途手数料が必要です」とのみあるため、安い方のネット0円を採用した。`
- `-- TODO: 要一次資料確認: 道銀カーボンニュートラル住宅ローン（固定金利選択型特約3年1.33%・5年2.33%・7年2.53%・10年2.73%等、手数料定率型・シンプルプランも併記）は本JSONのプランには含めていない。`
- `-- TODO: 要一次資料確認: 標準型の固定金利選択型特約3年1.35%・5年2.35%・7年2.55%およびシンプルプランの特約3年1.24%・5年2.25%・7年2.45%は金利一覧で確認したが、本JSONでは当初10年固定をプラン化した。フラット35は融資期間21年以上・融資率9割以下の金利を全期間固定35年として採用した。`

