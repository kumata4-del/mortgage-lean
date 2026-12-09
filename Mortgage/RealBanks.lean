module

public import Mortgage.MathModel

/-!
# 実在銀行どうしのコスト逆転定理（2026年12月適用金利）

`Mortgage/MathModel.lean` の一般論（`exitCost`・`costGap_strictMono`・`reversal_boundary_exact`）を、
各行の公式サイト・商品概要説明書（`raw/`・`pdfs/`、取得記録は `sources.md`）から取った実在プランに適用する。

* §0 一般補題: コスト差の単調性から「ある月で決着していれば、その前後もずっと決着している」
* §1 `Plan`: 実在プランの費用構造（適用金利・定率費用・定額費用・全額繰上返済手数料）と総コスト
* §2 実在プランの定義（数値は Fable 5.2 が一次資料の原文を直接再確認したもの。出典は各 docstring）
* §3 1 円あたりコストの数値評価（閉形式を有理数計算で上下から 10⁻¹² の幅で挟む）
* §4 **全期間逆転**: 表面金利が低いのに、35 年間のどの月で売却・完済しても高くつく
* §4b みずほ銀行の公表済み金利改定（+0.25%）を織り込んだ比較
* §5 **途中売却での逆転**と逆転境界月
* §6 **同じ銀行の中での方式逆転**（境界月は借入額に依らない）
* §7 表面金利の順位と実質コストの順位（5 年売却・35 年完済）
* §8 住宅ローン控除（0.7%）の逆ザヤは実在プランでは起きない

**みずほ銀行についての注意**: 同行の 2026年12月の表示金利は 2026年11月の短期プライムレート改定の反映前で、
公式サイトに「2027年7月返済分から年1.525％～（= +0.25%）が適用」と明記されている。表示金利のままの定理には
その旨を注記し、改定後金利（`mizuhoRevised`・`mizuhoZeroRevised`）で比べ直した定理を §4b・§7 に置く。
同種の注記は、名前を挙げた他行の一次資料には見当たらない（三菱UFJは 2026年12月から基準金利見直しを反映済み）。

前提: 元利均等返済・毎月末払い・円未満の端数処理なし・金利は借入時から一定（変動金利の将来の変動は
`scripts/simulate.py` のシナリオ側で扱う）・各行の最優遇金利（審査や取引条件で変わる）・団信特約の上乗せなし。
借入時費用は融資（事務）手数料・保証料・保証会社事務手数料のうち一次資料で確認できたものだけで、
印紙税・登記費用などは含まない。返済期間は 35 年（`n = 420`）。
-/

@[expose] public section

set_option exponentiation.threshold 1000

open Finset

namespace Mortgage

/-! ## §0 一般補題: コスト差の単調性の言い換え -/

section General

variable {P r₁ r₂ F₁ F₂ : ℝ} {n : ℕ}

/-- ある月 `k₀` で高金利プラン `(r₂, F₂)` がまだ高くないなら、それより前のどの月で売却・完済しても
高金利プランのほうが真に安い（低金利プランは `k₀` より前には逆転できない）。 -/
theorem exitCost_lt_of_le_later (hP : 0 < P) (h₁ : 0 < r₁) (h : r₁ < r₂) {j k₀ : ℕ}
    (hj : j < k₀) (hk₀ : k₀ ≤ n) (hlo : exitCost F₂ P r₂ n k₀ ≤ exitCost F₁ P r₁ n k₀) :
    exitCost F₂ P r₂ n j < exitCost F₁ P r₁ n j := by
  have hmono := costGap_strictMono (F₁ := F₁) (F₂ := F₂) hP h₁ h hj hk₀
  unfold costGap at hmono
  linarith

/-- 上の補題の広義版（`j ≤ k₀`）。 -/
theorem exitCost_le_of_le_later (hP : 0 < P) (h₁ : 0 < r₁) (h : r₁ < r₂) {j k₀ : ℕ}
    (hj : j ≤ k₀) (hk₀ : k₀ ≤ n) (hlo : exitCost F₂ P r₂ n k₀ ≤ exitCost F₁ P r₁ n k₀) :
    exitCost F₂ P r₂ n j ≤ exitCost F₁ P r₁ n j := by
  rcases hj.eq_or_lt with rfl | hlt
  · exact hlo
  · exact (exitCost_lt_of_le_later hP h₁ h hlt hk₀ hlo).le

/-- ある月 `k₁` で低金利プラン `(r₁, F₁)` が安ければ、それ以降は満期までずっと安い。 -/
theorem exitCost_lt_of_lt_earlier (hP : 0 < P) (h₁ : 0 < r₁) (h : r₁ < r₂) {k₁ k : ℕ}
    (hk₁ : k₁ ≤ k) (hk : k ≤ n) (hhi : exitCost F₁ P r₁ n k₁ < exitCost F₂ P r₂ n k₁) :
    exitCost F₁ P r₁ n k < exitCost F₂ P r₂ n k := by
  rcases hk₁.eq_or_lt with rfl | hlt
  · exact hhi
  · have hmono := costGap_strictMono (F₁ := F₁) (F₂ := F₂) hP h₁ h hlt hk
    unfold costGap at hmono
    linarith

end General

/-! ## §1 実在プランの費用構造と総コスト -/

/-- 実在の住宅ローンプランの費用構造。 -/
structure Plan where
  /-- 契約上の適用金利（年 %）。保証料の金利上乗せ分を含み、団信特約の上乗せは含まない（= 表面金利）。 -/
  ratePct : ℝ
  /-- 借入額に比例する借入時費用の料率（融資手数料 2.2% → `0.022`、
  保証料 21,033 円 / 100 万円 → `0.021033`）。 -/
  feeRate : ℝ
  /-- 定額の借入時費用（円）。 -/
  feeYen : ℝ
  /-- 全額繰上返済（期限前完済）手数料（円）。 -/
  prepayYen : ℝ

namespace Plan

variable {P : ℝ} {n k : ℕ}

/-- 月利 = 年利(%) ÷ 1200。 -/
noncomputable def monthly (p : Plan) : ℝ := p.ratePct / 1200

/-- 借入時費用（円）= 料率 × 借入額 + 定額分。 -/
noncomputable def upfront (p : Plan) (P : ℝ) : ℝ := p.feeRate * P + p.feeYen

/-- `k` か月後に売却・一括完済した場合の総コスト = 借入時費用 + 利息累計 + 全額繰上返済手数料。 -/
noncomputable def earlyCost (p : Plan) (P : ℝ) (n k : ℕ) : ℝ :=
  exitCost (p.upfront P + p.prepayYen) P p.monthly n k

/-- 満期まで返済した場合の総コスト = 借入時費用 + 総利息（繰上返済手数料はかからない）。 -/
noncomputable def maturityCost (p : Plan) (P : ℝ) (n : ℕ) : ℝ :=
  exitCost (p.upfront P) P p.monthly n n

/-- **総コスト**: `k < n`（満期前の売却・完済）なら繰上返済手数料込み、`k = n` なら満期まで返済。 -/
noncomputable def cost (p : Plan) (P : ℝ) (n k : ℕ) : ℝ :=
  if k < n then p.earlyCost P n k else p.maturityCost P n

/-- 借入額 1 円あたりのコスト（定額費用を除く）。 -/
noncomputable def unitCost (p : Plan) (n k : ℕ) : ℝ :=
  exitCost p.feeRate 1 p.monthly n k

theorem cost_of_lt (p : Plan) (P : ℝ) (hk : k < n) : p.cost P n k = p.earlyCost P n k := by
  simp [cost, hk]

@[simp] theorem cost_self (p : Plan) (P : ℝ) (n : ℕ) : p.cost P n n = p.maturityCost P n := by
  simp [cost]

/-- 総コストは借入額の 1 次式: `P × (1 円あたりコスト) + 定額費用 + 繰上返済手数料`。 -/
theorem earlyCost_eq (p : Plan) (P : ℝ) (n k : ℕ) :
    p.earlyCost P n k = P * p.unitCost n k + (p.feeYen + p.prepayYen) := by
  have h := interestPaid_smul P 1 p.monthly n k
  rw [mul_one] at h
  unfold earlyCost upfront unitCost exitCost
  rw [h]
  ring

theorem maturityCost_eq (p : Plan) (P : ℝ) (n : ℕ) :
    p.maturityCost P n = P * p.unitCost n n + p.feeYen := by
  have h := interestPaid_smul P 1 p.monthly n n
  rw [mul_one] at h
  unfold maturityCost upfront unitCost exitCost
  rw [h]
  ring

/-- 1 円あたりコストの閉形式（数値評価用）。 -/
theorem unitCost_closed (p : Plan) (hr : 0 < p.ratePct) (hn : 0 < n) (k : ℕ) :
    p.unitCost n k
      = p.feeRate
          + k * (p.ratePct / 1200 * (1 + p.ratePct / 1200) ^ n
              / ((1 + p.ratePct / 1200) ^ n - 1))
          + ((1 + p.ratePct / 1200) ^ n - (1 + p.ratePct / 1200) ^ k)
              / ((1 + p.ratePct / 1200) ^ n - 1)
          - 1 := by
  have hm : 0 < p.monthly := div_pos hr (by norm_num)
  unfold unitCost
  rw [exitCost_closed _ _ hm hn]
  unfold monthly
  ring

theorem monthly_pos {p : Plan} (hr : 0 < p.ratePct) : 0 < p.monthly :=
  div_pos hr (by norm_num)

theorem monthly_lt {A B : Plan} (h : A.ratePct < B.ratePct) : A.monthly < B.monthly :=
  div_lt_div_of_pos_right h (by norm_num)

/-! ### 1 円あたりコストの上下評価から総コストの大小へ -/

/-- `A` の 1 円あたりコスト `< aHi`、`B` の 1 円あたりコスト `> bLo` で、
`P·aHi + (A の定額分) ≤ P·bLo + (B の定額分)` なら、途中売却の総コストは `A < B`。 -/
theorem earlyCost_lt_of_unit (A B : Plan) {aHi bLo : ℝ} (hP : 0 < P)
    (ha : A.unitCost n k < aHi) (hb : bLo < B.unitCost n k)
    (h : P * aHi + (A.feeYen + A.prepayYen) ≤ P * bLo + (B.feeYen + B.prepayYen)) :
    A.earlyCost P n k < B.earlyCost P n k := by
  rw [earlyCost_eq, earlyCost_eq]
  have h1 := mul_lt_mul_of_pos_left ha hP
  have h2 := mul_lt_mul_of_pos_left hb hP
  linarith

/-- 満期まで返済した場合の総コスト版。 -/
theorem maturityCost_lt_of_unit (A B : Plan) {aHi bLo : ℝ} (hP : 0 < P)
    (ha : A.unitCost n n < aHi) (hb : bLo < B.unitCost n n)
    (h : P * aHi + A.feeYen ≤ P * bLo + B.feeYen) :
    A.maturityCost P n < B.maturityCost P n := by
  rw [maturityCost_eq, maturityCost_eq]
  have h1 := mul_lt_mul_of_pos_left ha hP
  have h2 := mul_lt_mul_of_pos_left hb hP
  linarith

/-! ### 逆転の型（`A` = 表面金利が低い側、`B` = 高い側） -/

/-- **全期間逆転の判定**: 表面金利が低い `A` が、「満期月に繰上返済手数料を払ったとしても」と
「満期まで返済しても」の両方で `B` より高いなら、35 年間のどの月で売却・完済しても `B` のほうが安い。 -/
theorem cost_lt_of_dominates_at_maturity (A B : Plan) (hP : 0 < P) (hA : 0 < A.ratePct)
    (hAB : A.ratePct < B.ratePct) (hEarly : B.earlyCost P n n ≤ A.earlyCost P n n)
    (hMat : B.maturityCost P n < A.maturityCost P n) (hk : k ≤ n) :
    B.cost P n k < A.cost P n k := by
  rcases hk.eq_or_lt with rfl | hlt
  · rw [cost_self, cost_self]
    exact hMat
  · rw [cost_of_lt _ _ hlt, cost_of_lt _ _ hlt]
    exact exitCost_lt_of_le_later hP (monthly_pos hA) (monthly_lt hAB) hlt le_rfl hEarly

/-- 月 `k₀ < n` で高金利の `B` がまだ高くないなら、`k₀` 以前のどの月で売却・完済しても `B` は高くない。 -/
theorem cost_le_of_le_until (A B : Plan) (hP : 0 < P) (hA : 0 < A.ratePct)
    (hAB : A.ratePct < B.ratePct) {k₀ : ℕ} (hk₀ : k₀ < n)
    (hlo : B.earlyCost P n k₀ ≤ A.earlyCost P n k₀) (hk : k ≤ k₀) :
    B.cost P n k ≤ A.cost P n k := by
  have hkn : k < n := lt_of_le_of_lt hk hk₀
  rw [cost_of_lt _ _ hkn, cost_of_lt _ _ hkn]
  exact exitCost_le_of_le_later hP (monthly_pos hA) (monthly_lt hAB) hk hk₀.le hlo

/-- 月 `k₁` で低金利の `A` が安く、満期まで返済しても安いなら、`k₁` 以降は満期までずっと `A` が安い。 -/
theorem cost_lt_of_lt_from (A B : Plan) (hP : 0 < P) (hA : 0 < A.ratePct)
    (hAB : A.ratePct < B.ratePct) {k₁ : ℕ} (hhi : A.earlyCost P n k₁ < B.earlyCost P n k₁)
    (hMat : A.maturityCost P n < B.maturityCost P n) (hk₁ : k₁ ≤ k) (hk : k ≤ n) :
    A.cost P n k < B.cost P n k := by
  rcases hk.eq_or_lt with rfl | hlt
  · rw [cost_self, cost_self]
    exact hMat
  · rw [cost_of_lt _ _ hlt, cost_of_lt _ _ hlt]
    exact exitCost_lt_of_lt_earlier hP (monthly_pos hA) (monthly_lt hAB) hk₁ hlt.le hhi

/-- **逆転境界月の特定**: 月 `k₀` では低金利の `A` がまだ安くなく、翌月 `k₁ = k₀ + 1` には安く、
満期まで返済しても安いなら、満期までのどの月 `k` でも「`A` が安い ⇔ `k₁ ≤ k`」。 -/
theorem boundary_exact (A B : Plan) (hP : 0 < P) (hA : 0 < A.ratePct)
    (hAB : A.ratePct < B.ratePct) {k₀ k₁ : ℕ} (hk : k₁ = k₀ + 1) (hk₁ : k₁ < n)
    (hlo : B.earlyCost P n k₀ ≤ A.earlyCost P n k₀)
    (hhi : A.earlyCost P n k₁ < B.earlyCost P n k₁)
    (hMat : A.maturityCost P n < B.maturityCost P n) :
    ∀ k ≤ n, (A.cost P n k < B.cost P n k ↔ k₁ ≤ k) := by
  intro k hkn
  constructor
  · intro hlt
    by_contra hcon
    have hle := cost_le_of_le_until A B hP hA hAB (show k₀ < n by omega) hlo
      (show k ≤ k₀ by omega)
    linarith
  · intro hle
    exact cost_lt_of_lt_from A B hP hA hAB hhi hMat hle hkn

/-- 定額費用と繰上返済手数料が同じ 2 プラン（同じ銀行の方式違いなど）では、
総コストの大小は 1 円あたりコストの大小と一致し、借入額に依らない。 -/
theorem cost_lt_iff_unit (A B : Plan) (hP : 0 < P) (hfee : A.feeYen = B.feeYen)
    (hpre : A.prepayYen = B.prepayYen) (hk : k ≤ n) :
    A.cost P n k < B.cost P n k ↔ A.unitCost n k < B.unitCost n k := by
  rcases hk.eq_or_lt with rfl | hlt
  · rw [cost_self, cost_self, maturityCost_eq, maturityCost_eq, hfee]
    constructor
    · intro h
      exact lt_of_mul_lt_mul_left (by linarith) hP.le
    · intro h
      have := mul_lt_mul_of_pos_left h hP
      linarith
  · rw [cost_of_lt _ _ hlt, cost_of_lt _ _ hlt, earlyCost_eq, earlyCost_eq, hfee, hpre]
    constructor
    · intro h
      exact lt_of_mul_lt_mul_left (by linarith) hP.le
    · intro h
      have := mul_lt_mul_of_pos_left h hP
      linarith

/-- **借入額に依らない逆転境界**: 定額費用と繰上返済手数料が同じ 2 プランについて、
1 円あたりコストで境界月 `k₁` を確かめれば、どんな借入額 `P > 0` でも
「低金利の `A` が安い ⇔ `k₁ ≤ k`」が満期まで成り立つ。 -/
theorem boundary_exact_all_loans (A B : Plan) (hA : 0 < A.ratePct) (hAB : A.ratePct < B.ratePct)
    (hfee : A.feeYen = B.feeYen) (hpre : A.prepayYen = B.prepayYen) {k₀ k₁ : ℕ}
    (hk : k₁ = k₀ + 1) (hk₁ : k₁ ≤ n) (hlo : B.unitCost n k₀ ≤ A.unitCost n k₀)
    (hhi : A.unitCost n k₁ < B.unitCost n k₁) :
    ∀ P : ℝ, 0 < P → ∀ k ≤ n, (A.cost P n k < B.cost P n k ↔ k₁ ≤ k) := by
  intro P hP k hkn
  rw [cost_lt_iff_unit A B hP hfee hpre hkn]
  exact reversal_boundary_exact one_pos (monthly_pos hA) (monthly_lt hAB) hk hk₁ hlo hhi k hkn

/-- **支配**: 表面金利が低く、借入時費用も繰上返済手数料も高くないプランは、
1 か月目以降どの月で売却・完済しても必ず安い（逆転は起きない）。 -/
theorem cost_lt_of_rate_lt_of_fees_le (A B : Plan) (hP : 0 < P) (hA : 0 < A.ratePct)
    (hAB : A.ratePct < B.ratePct) (hup : A.upfront P ≤ B.upfront P)
    (hpre : A.prepayYen ≤ B.prepayYen) (hk1 : 0 < k) (hk : k ≤ n) :
    A.cost P n k < B.cost P n k := by
  have key : ∀ F₁ F₂ : ℝ, F₁ ≤ F₂ →
      exitCost F₁ P A.monthly n k < exitCost F₂ P B.monthly n k := by
    intro F₁ F₂ hF
    have hmono := costGap_strictMono (F₁ := F₁) (F₂ := F₂) hP (monthly_pos hA) (monthly_lt hAB)
      hk1 hk
    unfold costGap at hmono
    rw [exitCost_zero, exitCost_zero] at hmono
    linarith
  rcases hk.eq_or_lt with rfl | hlt
  · rw [cost_self, cost_self]
    exact key _ _ hup
  · rw [cost_of_lt _ _ hlt, cost_of_lt _ _ hlt]
    exact key _ _ (by linarith)

end Plan

/-! ## §2 実在プラン（2026年12月適用・各行の最優遇金利）

数値はすべて `raw/<bank_id>/*.txt`（公式サイト・商品概要説明書のテキスト化、SHA-256 は
`raw/<bank_id>/manifest.jsonl`）の原文を直接確認したもの。 -/

namespace RealBanks

/-- **第四北越銀行** 住宅ローン（手数料定率タイプ）変動金利。
`raw/daishihokuetsu/kinri.txt`「2026年12月1日現在 … 変動金利 年1.15%～年2.05%（金利引き下げ後 最優遇金利
年0.95%～年1.85%）… 保証料は金利に含まれます」、`raw/daishihokuetsu/jutaku.txt`「住宅ローン契約手数料
お借り入れ金額×2.2％（消費税込み）」。全額繰上返済手数料は未取得のため 0 円（＝コストの下限）として扱う。 -/
noncomputable def daishiHokuetsu : Plan :=
  { ratePct := 0.95, feeRate := 0.022, feeYen := 0, prepayYen := 0 }

/-- **関西みらい銀行** 変動金利（融資手数料型）。
`raw/kansaimirai/kinriRender.txt`「2026年12月01日現在 … 変動金利 | 3.575% | 1.145% | 1.175%」、
`raw/kansaimirai/feeRender.txt`「融資手数料 | お借入金額×2.2％（消費税等込）」「保証会社事務取扱手数料 |
55,000円（消費税等込）」「＜全額繰上返済手数料＞ … 変動金利型 | 11,000円」。 -/
noncomputable def kansaiMirai : Plan :=
  { ratePct := 1.145, feeRate := 0.022, feeYen := 55000, prepayYen := 11000 }

/-- **関西みらい銀行** 変動金利（保証料金利上乗せ型）。
`raw/kansaimirai/kinriRender.txt`「※「金利上乗せ型」の場合は、「一括前払い型」の金利に年0.2％を加えた
金利となります」（一括前払い型 1.175% + 0.2% = 1.375%）、`raw/kansaimirai/feeRender.txt`「保証料金利上乗せ型 …
融資手数料 | 0円 … 保証会社事務取扱手数料 | 55,000円（消費税等込） | 銀行事務取扱手数料 | 33,000円
（消費税等込）」（定額費用は合計 88,000 円）。 -/
noncomputable def kansaiMiraiAddon : Plan :=
  { ratePct := 1.375, feeRate := 0, feeYen := 88000, prepayYen := 11000 }

/-- **みずほ銀行** 変動金利（ローン取扱手数料型）。
`raw/mizuho/kinriichiran.txt`「2026年12月にお借り入れいただく場合の当初の金利 … ローン取扱手数料型 |
借入時負担ゼロ型 … 1.275％～1.725％ | 1.475％～1.925％」、`raw/mizuho/lineupbranch.txt`
「ローン取扱手数料(お借入金額の2.2%)」。全額繰上返済手数料 44,000 円（`data/verified/mizuho.json`）。
**注意**: 同ページ「変動金利の注意事項 … 2027年3月31日までに年1.275％～でお借り入れした場合、2027年7月返済分
から年1.525％～が適用されます。（… 2026年11月2日の短期プライムレート改定を反映した後の金利 …）」。
つまりこの表示金利は短プラ改定の反映前で、借入後まもなく +0.25% されることが公表済み。 -/
noncomputable def mizuho : Plan :=
  { ratePct := 1.275, feeRate := 0.022, feeYen := 0, prepayYen := 44000 }

/-- **みずほ銀行** 変動金利（借入時負担ゼロ型）。
`raw/mizuho/zerotype.txt`「初期費用が0円 *例：年1.475%」「適用金利 | 年1.475% … 初期費用 | 0円」。 -/
noncomputable def mizuhoZero : Plan :=
  { ratePct := 1.475, feeRate := 0, feeYen := 0, prepayYen := 44000 }

/-- **みずほ銀行** ローン取扱手数料型の**改定後金利**版（比較用）。上の注意のとおり 2027年7月返済分から
適用される年1.525% を、借入当初から適用したもの（みずほに不利な側に倒した見積もり）。 -/
noncomputable def mizuhoRevised : Plan :=
  { ratePct := 1.525, feeRate := 0.022, feeYen := 0, prepayYen := 44000 }

/-- **みずほ銀行** 借入時負担ゼロ型の**改定後金利**版（比較用）。年1.475% + 0.25% = 年1.725% を借入当初から
適用したもの。+0.25% は `raw/mizuho/lineupbranch.txt`「お借入後の金利の見直しは … 短期プライムレート連動
長期貸出金利の変更幅と同じだけ引き上げ、または引き下げ」に基づく計算値で、ゼロ型の改定後金利そのものの
記載は一次資料にない。 -/
noncomputable def mizuhoZeroRevised : Plan :=
  { ratePct := 1.725, feeRate := 0, feeYen := 0, prepayYen := 44000 }

/-- **三菱UFJ銀行** 変動金利（ずーっと一律優遇コース）。
`raw/mufg/kinri.txt`「【ずーっと一律優遇コース】適用金利 | 変動金利 | 年1.445%（店頭表示金利 年3.625%）」
「借入時に借入金額の2.2％を当行へお支払いいただきます。保証料は不要です。」「（2026年12月1日現在）」、
`raw/mufg/tesuryo.txt`「期限前完済 … インターネット | 店頭窓口 | 16,500円 | 33,000円」。 -/
noncomputable def mufg : Plan :=
  { ratePct := 1.445, feeRate := 0.022, feeYen := 0, prepayYen := 16500 }

/-- **足利銀行** 住宅ローン「暮らし上手NEXT」変動金利（WEB受付金利）。
`raw/ashikaga/nextland.txt`「※本ページに表示した金利は、2026年12月時点にお借入れいただいた場合の金利です。…
変動金利 … WEB受付金利 年 1.525 ％」「保証料は銀行が負担します。別途事務取扱手数料55,000円(税込)が
かかります。」、`raw/ashikaga/tesuryo.txt`「全額繰上返済 … 変動金利など上記以外の場合 | 22,000円」。 -/
noncomputable def ashikaga : Plan :=
  { ratePct := 1.525, feeRate := 0, feeYen := 55000, prepayYen := 22000 }

/-- **中央労働金庫** 変動金利型・手数料定額型（保証料月次後払い方式）・団体会員。
`raw/chuorokin/securedRender.txt`「2026年12月の金利 「団体会員」の場合 … 手数料定額型（保証料月次後払い
方式） | 標準金利 年3.375% 適用金利 年1.525%〜年1.615%」、`raw/chuorokin/secured.txt`「不動産担保取扱手数料
団体会員の構成員の方 … 11,000円（消費税込）… 融資手数料【手数料定額型】の場合、必要ありません。」、
`raw/chuorokin/gaiyouTeigaku.txt`「全額繰上げ返済 … 借入後 3 年以内 3,300 円 … 5 年超 無料」
（ここでは最も高い 3,300 円を常に課す＝コストの上限として扱う）。 -/
noncomputable def chuoRokin : Plan :=
  { ratePct := 1.525, feeRate := 0, feeYen := 11000, prepayYen := 3300 }

/-- **福岡銀行** プレミアム住宅ローン 変動金利型（融資手数料型）。
`raw/fukuoka/shinki.txt`「2026年12月1日（火）～2026年12月30日（水）までのお借り入れ分 … 融資手数料型 |
保証料一括型 | 保証料内包型 | 年1.525% … 年1.575% … 年1.775%」「融資手数料型 お借入金額×2.20%（消費税込）
※左記手数料には保証会社手数料55,000円（消費税込）/件を含みます。」、
`raw/fukuoka/gaiyou.txt`「全額繰上げ返済 | 44,000円 | 22,000円」（変動金利は 22,000 円）。 -/
noncomputable def fukuokaFee : Plan :=
  { ratePct := 1.525, feeRate := 0.022, feeYen := 0, prepayYen := 22000 }

/-- **福岡銀行** 同（保証料一括型）。`raw/fukuoka/gaiyou.txt`「【融資期間：35年】保証料：21,033円」
（ご融資金額 100 万円あたり）、`raw/fukuoka/shinki.txt`「保証料一括型・保証料内包型 保証会社手数料として
ご融資１件につき55,000円（消費税込）」。繰上返済時の保証料返戻は含めない（§6 で別に扱う）。 -/
noncomputable def fukuokaLump : Plan :=
  { ratePct := 1.575, feeRate := 0.021033, feeYen := 55000, prepayYen := 22000 }

/-- **福岡銀行** 同（保証料内包型）。`raw/fukuoka/shinki.txt`「保証料内包型をご選択の方のご融資金利は、
保証料一括型のご融資金利に年0.2%を上乗せした金利を適用」（表示は年1.775%）。 -/
noncomputable def fukuokaAddon : Plan :=
  { ratePct := 1.775, feeRate := 0, feeYen := 55000, prepayYen := 22000 }

/-- **PayPay銀行** 変動金利（事務手数料定率型）。
`raw/paypay/kinriR.txt`「（2026年12月10日現在）… 定率型 … 変動金利（新規お借り入れ・お借り換え） | 1.700％ |
3.530％ | -1.830％」、`raw/paypay/gaiyo.txt`「【定率型】お借入時、お借入金額に対して2.20％（消費税含む）の
事務手数料」「全額繰上返済 … 手数料：33,000円（消費税含む）」。 -/
noncomputable def paypay : Plan :=
  { ratePct := 1.7, feeRate := 0.022, feeYen := 0, prepayYen := 33000 }

/-- **PayPay銀行** 変動金利（事務手数料0円型）。
`raw/paypay/kinriR.txt`「0円型 … 変動金利（新規お借り入れ・お借り換え） | 2.000％ | 3.530％ | -1.530％」、
`raw/paypay/gaiyo.txt`「【0円型】※適用金利は手数料定率型の適用金利に年0.3％上乗せとなります。」。 -/
noncomputable def paypayZero : Plan :=
  { ratePct := 2, feeRate := 0, feeYen := 0, prepayYen := 33000 }

/-- **auじぶん銀行** 変動金利（全期間引下げプラン・借入金額割合80％以下）。
`raw/aujibun/kinri.txt`「2026年12月にお借り入れの場合の金利 … 80％以下 | 1.734%」、
`raw/aujibun/charge.txt`「事務手数料 | 借入金額×2.20％（税込）」「全額繰上返済（期日前完済）変動金利適用中 | 無料」。 -/
noncomputable def auJibun : Plan :=
  { ratePct := 1.734, feeRate := 0.022, feeYen := 0, prepayYen := 0 }

/-- **仮想プラン**（実在しない比較対象）: auじぶん銀行と同じ基準金利で、手数料 2.2% の代わりに
金利を年 0.2% 上乗せした場合。`scripts/simulate.py` の自己テストと同じ組み合わせ。 -/
noncomputable def auJibunPlus : Plan :=
  { ratePct := 1.934, feeRate := 0, feeYen := 0, prepayYen := 0 }

/-! ## §3 1 円あたりコストの数値評価（35 年返済 = 420 回）

閉形式 `unitCost_closed` を有理数として厳密に計算し（分子・分母は数千桁）、幅 10⁻¹² の区間で挟む。
10⁻¹² は借入 1 億円でも 0.0001 円の誤差にしかならない。 -/

/-- 1 円あたりコストを閉形式に展開し、`norm_num` の有理数計算で上下の評価を示す。 -/
local macro "unit_bounds " p:ident : tactic =>
  `(tactic| (rw [Plan.unitCost_closed _ (by norm_num [$p:ident]) (by norm_num)]
             constructor <;> norm_num [$p:ident]))

theorem unit_daishiHokuetsu_46 :
    (0.056752137116 : ℝ) < daishiHokuetsu.unitCost 420 46 ∧ daishiHokuetsu.unitCost 420 46 < 0.056752137117 := by
  unit_bounds daishiHokuetsu

theorem unit_daishiHokuetsu_60 :
    (0.066642808137 : ℝ) < daishiHokuetsu.unitCost 420 60 ∧ daishiHokuetsu.unitCost 420 60 < 0.066642808138 := by
  unit_bounds daishiHokuetsu

theorem unit_daishiHokuetsu_420 :
    (0.197838245726 : ℝ) < daishiHokuetsu.unitCost 420 420 ∧ daishiHokuetsu.unitCost 420 420 < 0.197838245727 := by
  unit_bounds daishiHokuetsu

theorem unit_kansaiMirai_60 :
    (0.075917868230 : ℝ) < kansaiMirai.unitCost 420 60 ∧ kansaiMirai.unitCost 420 60 < 0.075917868231 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMirai_86 :
    (0.097119802814 : ℝ) < kansaiMirai.unitCost 420 86 ∧ kansaiMirai.unitCost 420 86 < 0.097119802815 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMirai_87 :
    (0.097908420854 : ℝ) < kansaiMirai.unitCost 420 87 ∧ kansaiMirai.unitCost 420 87 < 0.097908420855 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMirai_88 :
    (0.098695032931 : ℝ) < kansaiMirai.unitCost 420 88 ∧ kansaiMirai.unitCost 420 88 < 0.098695032932 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMirai_89 :
    (0.099479637132 : ℝ) < kansaiMirai.unitCost 420 89 ∧ kansaiMirai.unitCost 420 89 < 0.099479637133 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMirai_420 :
    (0.236193371129 : ℝ) < kansaiMirai.unitCost 420 420 ∧ kansaiMirai.unitCost 420 420 < 0.236193371130 := by
  unit_bounds kansaiMirai

theorem unit_mizuho_60 :
    (0.082120858400 : ℝ) < mizuho.unitCost 420 60 ∧ mizuho.unitCost 420 60 < 0.082120858401 := by
  unit_bounds mizuho

theorem unit_mizuho_149 :
    (0.156968005049 : ℝ) < mizuho.unitCost 420 149 ∧ mizuho.unitCost 420 149 < 0.156968005050 := by
  unit_bounds mizuho

theorem unit_mizuho_150 :
    (0.157706439056 : ℝ) < mizuho.unitCost 420 150 ∧ mizuho.unitCost 420 150 < 0.157706439057 := by
  unit_bounds mizuho

theorem unit_mizuho_420 :
    (0.262187536590 : ℝ) < mizuho.unitCost 420 420 ∧ mizuho.unitCost 420 420 < 0.262187536591 := by
  unit_bounds mizuho

theorem unit_mizuhoZero_46 :
    (0.054183408711 : ℝ) < mizuhoZero.unitCost 420 46 ∧ mizuhoZero.unitCost 420 46 < 0.054183408712 := by
  unit_bounds mizuhoZero

theorem unit_mizuhoZero_60 :
    (0.069693600398 : ℝ) < mizuhoZero.unitCost 420 60 ∧ mizuhoZero.unitCost 420 60 < 0.069693600399 := by
  unit_bounds mizuhoZero

theorem unit_mizuhoZero_86 :
    (0.097240983835 : ℝ) < mizuhoZero.unitCost 420 86 ∧ mizuhoZero.unitCost 420 86 < 0.097240983836 := by
  unit_bounds mizuhoZero

theorem unit_mizuhoZero_87 :
    (0.098267306367 : ℝ) < mizuhoZero.unitCost 420 87 ∧ mizuhoZero.unitCost 420 87 < 0.098267306368 := by
  unit_bounds mizuhoZero

theorem unit_mizuhoZero_88 :
    (0.099291141937 : ℝ) < mizuhoZero.unitCost 420 88 ∧ mizuhoZero.unitCost 420 88 < 0.099291141938 := by
  unit_bounds mizuhoZero

theorem unit_mizuhoZero_89 :
    (0.100312487489 : ℝ) < mizuhoZero.unitCost 420 89 ∧ mizuhoZero.unitCost 420 89 < 0.100312487490 := by
  unit_bounds mizuhoZero

theorem unit_mizuhoZero_149 :
    (0.156918604857 : ℝ) < mizuhoZero.unitCost 420 149 ∧ mizuhoZero.unitCost 420 149 < 0.156918604858 := by
  unit_bounds mizuhoZero

theorem unit_mizuhoZero_150 :
    (0.157782126722 : ℝ) < mizuhoZero.unitCost 420 150 ∧ mizuhoZero.unitCost 420 150 < 0.157782126723 := by
  unit_bounds mizuhoZero

theorem unit_mizuhoZero_420 :
    (0.280837473464 : ℝ) < mizuhoZero.unitCost 420 420 ∧ mizuhoZero.unitCost 420 420 < 0.280837473465 := by
  unit_bounds mizuhoZero

theorem unit_mufg_60 :
    (0.090255438196 : ℝ) < mufg.unitCost 420 60 ∧ mufg.unitCost 420 60 < 0.090255438197 := by
  unit_bounds mufg

theorem unit_mufg_420 :
    (0.296689238621 : ℝ) < mufg.unitCost 420 420 ∧ mufg.unitCost 420 420 < 0.296689238622 := by
  unit_bounds mufg

theorem unit_ashikaga_60 :
    (0.072092275001 : ℝ) < ashikaga.unitCost 420 60 ∧ ashikaga.unitCost 420 60 < 0.072092275002 := by
  unit_bounds ashikaga

theorem unit_ashikaga_420 :
    (0.291124211556 : ℝ) < ashikaga.unitCost 420 420 ∧ ashikaga.unitCost 420 420 < 0.291124211557 := by
  unit_bounds ashikaga

theorem unit_chuoRokin_46 :
    (0.056041647808 : ℝ) < chuoRokin.unitCost 420 46 ∧ chuoRokin.unitCost 420 46 < 0.056041647809 := by
  unit_bounds chuoRokin

theorem unit_chuoRokin_60 :
    (0.072092275001 : ℝ) < chuoRokin.unitCost 420 60 ∧ chuoRokin.unitCost 420 60 < 0.072092275002 := by
  unit_bounds chuoRokin

theorem unit_chuoRokin_420 :
    (0.291124211556 : ℝ) < chuoRokin.unitCost 420 420 ∧ chuoRokin.unitCost 420 420 < 0.291124211557 := by
  unit_bounds chuoRokin

theorem unit_fukuokaFee_60 :
    (0.094092275001 : ℝ) < fukuokaFee.unitCost 420 60 ∧ fukuokaFee.unitCost 420 60 < 0.094092275002 := by
  unit_bounds fukuokaFee

theorem unit_fukuokaFee_104 :
    (0.141344741940 : ℝ) < fukuokaFee.unitCost 420 104 ∧ fukuokaFee.unitCost 420 104 < 0.141344741941 := by
  unit_bounds fukuokaFee

theorem unit_fukuokaFee_108 :
    (0.145393862617 : ℝ) < fukuokaFee.unitCost 420 108 ∧ fukuokaFee.unitCost 420 108 < 0.145393862618 := by
  unit_bounds fukuokaFee

theorem unit_fukuokaFee_109 :
    (0.146399588036 : ℝ) < fukuokaFee.unitCost 420 109 ∧ fukuokaFee.unitCost 420 109 < 0.146399588037 := by
  unit_bounds fukuokaFee

theorem unit_fukuokaFee_112 :
    (0.149400979532 : ℝ) < fukuokaFee.unitCost 420 112 ∧ fukuokaFee.unitCost 420 112 < 0.149400979533 := by
  unit_bounds fukuokaFee

theorem unit_fukuokaFee_420 :
    (0.313124211556 : ℝ) < fukuokaFee.unitCost 420 420 ∧ fukuokaFee.unitCost 420 420 < 0.313124211557 := by
  unit_bounds fukuokaFee

theorem unit_fukuokaLump_60 :
    (0.095526103536 : ℝ) < fukuokaLump.unitCost 420 60 ∧ fukuokaLump.unitCost 420 60 < 0.095526103537 := by
  unit_bounds fukuokaLump

theorem unit_fukuokaLump_139 :
    (0.179575241304 : ℝ) < fukuokaLump.unitCost 420 139 ∧ fukuokaLump.unitCost 420 139 < 0.179575241305 := by
  unit_bounds fukuokaLump

theorem unit_fukuokaLump_140 :
    (0.180530506105 : ℝ) < fukuokaLump.unitCost 420 140 ∧ fukuokaLump.unitCost 420 140 < 0.180530506106 := by
  unit_bounds fukuokaLump

theorem unit_fukuokaAddon_104 :
    (0.139502075349 : ℝ) < fukuokaAddon.unitCost 420 104 ∧ fukuokaAddon.unitCost 420 104 < 0.139502075350 := by
  unit_bounds fukuokaAddon

theorem unit_fukuokaAddon_108 :
    (0.144258279677 : ℝ) < fukuokaAddon.unitCost 420 108 ∧ fukuokaAddon.unitCost 420 108 < 0.144258279678 := by
  unit_bounds fukuokaAddon

theorem unit_fukuokaAddon_109 :
    (0.145439895121 : ℝ) < fukuokaAddon.unitCost 420 109 ∧ fukuokaAddon.unitCost 420 109 < 0.145439895122 := by
  unit_bounds fukuokaAddon

theorem unit_fukuokaAddon_112 :
    (0.148966825453 : ℝ) < fukuokaAddon.unitCost 420 112 ∧ fukuokaAddon.unitCost 420 112 < 0.148966825454 := by
  unit_bounds fukuokaAddon

theorem unit_fukuokaAddon_139 :
    (0.179481195846 : ℝ) < fukuokaAddon.unitCost 420 139 ∧ fukuokaAddon.unitCost 420 139 < 0.179481195847 := by
  unit_bounds fukuokaAddon

theorem unit_fukuokaAddon_140 :
    (0.180568255084 : ℝ) < fukuokaAddon.unitCost 420 140 ∧ fukuokaAddon.unitCost 420 140 < 0.180568255085 := by
  unit_bounds fukuokaAddon

theorem unit_fukuokaAddon_420 :
    (0.343298715181 : ℝ) < fukuokaAddon.unitCost 420 420 ∧ fukuokaAddon.unitCost 420 420 < 0.343298715182 := by
  unit_bounds fukuokaAddon

theorem unit_paypay_93 :
    (0.142710882965 : ℝ) < paypay.unitCost 420 93 ∧ paypay.unitCost 420 93 < 0.142710882966 := by
  unit_bounds paypay

theorem unit_paypay_94 :
    (0.143882127240 : ℝ) < paypay.unitCost 420 94 ∧ paypay.unitCost 420 94 < 0.143882127241 := by
  unit_bounds paypay

theorem unit_paypayZero_93 :
    (0.142648067449 : ℝ) < paypayZero.unitCost 420 93 ∧ paypayZero.unitCost 420 93 < 0.142648067450 := by
  unit_bounds paypayZero

theorem unit_paypayZero_94 :
    (0.144039023602 : ℝ) < paypayZero.unitCost 420 94 ∧ paypayZero.unitCost 420 94 < 0.144039023603 := by
  unit_bounds paypayZero

theorem unit_auJibun_146 :
    (0.204529676891 : ℝ) < auJibun.unitCost 420 146 ∧ auJibun.unitCost 420 146 < 0.204529676892 := by
  unit_bounds auJibun

theorem unit_auJibun_147 :
    (0.205568020973 : ℝ) < auJibun.unitCost 420 147 ∧ auJibun.unitCost 420 147 < 0.205568020974 := by
  unit_bounds auJibun

theorem unit_auJibunPlus_146 :
    (0.204528885588 : ℝ) < auJibunPlus.unitCost 420 146 ∧ auJibunPlus.unitCost 420 146 < 0.204528885589 := by
  unit_bounds auJibunPlus

theorem unit_auJibunPlus_147 :
    (0.205698658664 : ℝ) < auJibunPlus.unitCost 420 147 ∧ auJibunPlus.unitCost 420 147 < 0.205698658665 := by
  unit_bounds auJibunPlus

theorem unit_kansaiMirai_120 :
    (0.122795932619 : ℝ) < kansaiMirai.unitCost 420 120 ∧ kansaiMirai.unitCost 420 120 < 0.122795932620 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMirai_123 :
    (0.124947706056 : ℝ) < kansaiMirai.unitCost 420 123 ∧ kansaiMirai.unitCost 420 123 < 0.124947706057 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMirai_124 :
    (0.125660814445 : ℝ) < kansaiMirai.unitCost 420 124 ∧ kansaiMirai.unitCost 420 124 < 0.125660814446 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMirai_126 :
    (0.127080795209 : ℝ) < kansaiMirai.unitCost 420 126 ∧ kansaiMirai.unitCost 420 126 < 0.127080795210 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMiraiAddon_60 :
    (0.064902796392 : ℝ) < kansaiMiraiAddon.unitCost 420 60 ∧ kansaiMiraiAddon.unitCost 420 60 < 0.064902796393 := by
  unit_bounds kansaiMiraiAddon

theorem unit_kansaiMiraiAddon_120 :
    (0.121614967455 : ℝ) < kansaiMiraiAddon.unitCost 420 120 ∧ kansaiMiraiAddon.unitCost 420 120 < 0.121614967456 := by
  unit_bounds kansaiMiraiAddon

theorem unit_kansaiMiraiAddon_123 :
    (0.124225294067 : ℝ) < kansaiMiraiAddon.unitCost 420 123 ∧ kansaiMiraiAddon.unitCost 420 123 < 0.124225294068 := by
  unit_bounds kansaiMiraiAddon

theorem unit_kansaiMiraiAddon_124 :
    (0.125090517819 : ℝ) < kansaiMiraiAddon.unitCost 420 124 ∧ kansaiMiraiAddon.unitCost 420 124 < 0.125090517820 := by
  unit_bounds kansaiMiraiAddon

theorem unit_kansaiMiraiAddon_126 :
    (0.126813620848 : ℝ) < kansaiMiraiAddon.unitCost 420 126 ∧ kansaiMiraiAddon.unitCost 420 126 < 0.126813620849 := by
  unit_bounds kansaiMiraiAddon

theorem unit_kansaiMiraiAddon_420 :
    (0.260412924750 : ℝ) < kansaiMiraiAddon.unitCost 420 420 ∧ kansaiMiraiAddon.unitCost 420 420 < 0.260412924751 := by
  unit_bounds kansaiMiraiAddon

theorem unit_mizuhoRevised_60 :
    (0.094092275001 : ℝ) < mizuhoRevised.unitCost 420 60 ∧ mizuhoRevised.unitCost 420 60 < 0.094092275002 := by
  unit_bounds mizuhoRevised

theorem unit_mizuhoRevised_147 :
    (0.182638505677 : ℝ) < mizuhoRevised.unitCost 420 147 ∧ mizuhoRevised.unitCost 420 147 < 0.182638505678 := by
  unit_bounds mizuhoRevised

theorem unit_mizuhoRevised_148 :
    (0.183539202488 : ℝ) < mizuhoRevised.unitCost 420 148 ∧ mizuhoRevised.unitCost 420 148 < 0.183539202489 := by
  unit_bounds mizuhoRevised

theorem unit_mizuhoRevised_420 :
    (0.313124211556 : ℝ) < mizuhoRevised.unitCost 420 420 ∧ mizuhoRevised.unitCost 420 420 < 0.313124211557 := by
  unit_bounds mizuhoRevised

theorem unit_mizuhoZeroRevised_60 :
    (0.081708304424 : ℝ) < mizuhoZeroRevised.unitCost 420 60 ∧ mizuhoZeroRevised.unitCost 420 60 < 0.081708304425 := by
  unit_bounds mizuhoZeroRevised

theorem unit_mizuhoZeroRevised_96 :
    (0.126092084668 : ℝ) < mizuhoZeroRevised.unitCost 420 96 ∧ mizuhoZeroRevised.unitCost 420 96 < 0.126092084669 := by
  unit_bounds mizuhoZeroRevised

theorem unit_mizuhoZeroRevised_98 :
    (0.128450918087 : ℝ) < mizuhoZeroRevised.unitCost 420 98 ∧ mizuhoZeroRevised.unitCost 420 98 < 0.128450918088 := by
  unit_bounds mizuhoZeroRevised

theorem unit_mizuhoZeroRevised_99 :
    (0.129626034562 : ℝ) < mizuhoZeroRevised.unitCost 420 99 ∧ mizuhoZeroRevised.unitCost 420 99 < 0.129626034563 := by
  unit_bounds mizuhoZeroRevised

theorem unit_mizuhoZeroRevised_100 :
    (0.130798278720 : ℝ) < mizuhoZeroRevised.unitCost 420 100 ∧ mizuhoZeroRevised.unitCost 420 100 < 0.130798278721 := by
  unit_bounds mizuhoZeroRevised

theorem unit_mizuhoZeroRevised_147 :
    (0.182576433238 : ℝ) < mizuhoZeroRevised.unitCost 420 147 ∧ mizuhoZeroRevised.unitCost 420 147 < 0.182576433239 := by
  unit_bounds mizuhoZeroRevised

theorem unit_mizuhoZeroRevised_148 :
    (0.183605839282 : ℝ) < mizuhoZeroRevised.unitCost 420 148 ∧ mizuhoZeroRevised.unitCost 420 148 < 0.183605839283 := by
  unit_bounds mizuhoZeroRevised

theorem unit_mizuhoZeroRevised_420 :
    (0.332765374208 : ℝ) < mizuhoZeroRevised.unitCost 420 420 ∧ mizuhoZeroRevised.unitCost 420 420 < 0.332765374209 := by
  unit_bounds mizuhoZeroRevised

theorem unit_mufg_96 :
    (0.127156871920 : ℝ) < mufg.unitCost 420 96 ∧ mufg.unitCost 420 96 < 0.127156871921 := by
  unit_bounds mufg

theorem unit_mufg_98 :
    (0.129114297385 : ℝ) < mufg.unitCost 420 98 ∧ mufg.unitCost 420 98 < 0.129114297386 := by
  unit_bounds mufg

theorem unit_mufg_99 :
    (0.130089295250 : ℝ) < mufg.unitCost 420 99 ∧ mufg.unitCost 420 99 < 0.130089295251 := by
  unit_bounds mufg

theorem unit_mufg_100 :
    (0.131061812560 : ℝ) < mufg.unitCost 420 100 ∧ mufg.unitCost 420 100 < 0.131061812561 := by
  unit_bounds mufg

theorem unit_kansaiMirai_72 :
    (0.085869591741 : ℝ) < kansaiMirai.unitCost 420 72 ∧ kansaiMirai.unitCost 420 72 < 0.085869591742 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMirai_73 :
    (0.086686093299 : ℝ) < kansaiMirai.unitCost 420 73 ∧ kansaiMirai.unitCost 420 73 < 0.086686093300 := by
  unit_bounds kansaiMirai

theorem unit_kansaiMirai_74 :
    (0.087500615500 : ℝ) < kansaiMirai.unitCost 420 74 ∧ kansaiMirai.unitCost 420 74 < 0.087500615501 := by
  unit_bounds kansaiMirai

theorem unit_ashikaga_72 :
    (0.085464957076 : ℝ) < ashikaga.unitCost 420 72 ∧ ashikaga.unitCost 420 72 < 0.085464957077 := by
  unit_bounds ashikaga

theorem unit_ashikaga_73 :
    (0.086563121493 : ℝ) < ashikaga.unitCost 420 73 ∧ ashikaga.unitCost 420 73 < 0.086563121494 := by
  unit_bounds ashikaga

theorem unit_ashikaga_74 :
    (0.087658774820 : ℝ) < ashikaga.unitCost 420 74 ∧ ashikaga.unitCost 420 74 < 0.087658774821 := by
  unit_bounds ashikaga

/-! ## §4 全期間逆転: 表面金利が低いのに、35 年間ずっと高くつく

借入額 3,000 万円以上のすべて（上限なし）、売却・完済月 0〜420 か月のすべてで成り立つ。
現実の比較として最も堅いのは足利銀行・中央労働金庫との組み合わせ（`ashikaga_cheaper_than_mufg_always`・
`chuoRokin_cheaper_than_mufg_always`）。みずほゼロ型との組み合わせは「表示金利が続くなら」という条件付き。 -/

/-- **三菱UFJ銀行（年1.445%・手数料2.2%）vs みずほ銀行 借入時負担ゼロ型（年1.475%・初期費用0円）**
表面金利は三菱UFJのほうが 0.03% 低いが、借入額が 3,000 万円以上ならどの金額でも、
35 年間のどの月で売却・完済しても（満期まで返済しても）、みずほ「借入時負担ゼロ型」のほうが真に安い。
**ただしこれは 2026年12月の表示金利（年1.475%）が続くと仮定した場合の定理**。みずほは +0.25% の改定を
公表済みなので、現実の比較には §4b の `mufg_vs_mizuhoZeroRevised_boundary_5000` を使うこと
（改定後金利では約 8 年 3 か月で三菱UFJが逆転する）。 -/
theorem mizuhoZero_cheaper_than_mufg_always {P : ℝ} (hlo : 30000000 ≤ P)
    {k : ℕ} (hk : k ≤ 420) : mizuhoZero.cost P 420 k < mufg.cost P 420 k := by
  have hP : (0 : ℝ) < P := by linarith
  refine Plan.cost_lt_of_dominates_at_maturity mufg mizuhoZero hP (by norm_num [mufg])
    (by norm_num [mufg, mizuhoZero]) ?_ ?_ hk
  · exact (Plan.earlyCost_lt_of_unit mizuhoZero mufg hP unit_mizuhoZero_420.2 unit_mufg_420.1
      (by norm_num [mufg, mizuhoZero]; linarith)).le
  · exact Plan.maturityCost_lt_of_unit mizuhoZero mufg hP unit_mizuhoZero_420.2 unit_mufg_420.1
      (by norm_num [mufg, mizuhoZero]; linarith)

/-- **三菱UFJ銀行（年1.445%・手数料2.2%）vs 足利銀行 暮らし上手NEXT（年1.525%・定額55,000円）**
金利差が 0.08% あっても、借入額 3,000 万円以上・35 年間のどの月でも足利銀行のほうが真に安い。 -/
theorem ashikaga_cheaper_than_mufg_always {P : ℝ} (hlo : 30000000 ≤ P)
    {k : ℕ} (hk : k ≤ 420) : ashikaga.cost P 420 k < mufg.cost P 420 k := by
  have hP : (0 : ℝ) < P := by linarith
  refine Plan.cost_lt_of_dominates_at_maturity mufg ashikaga hP (by norm_num [mufg])
    (by norm_num [mufg, ashikaga]) ?_ ?_ hk
  · exact (Plan.earlyCost_lt_of_unit ashikaga mufg hP unit_ashikaga_420.2 unit_mufg_420.1
      (by norm_num [mufg, ashikaga]; linarith)).le
  · exact Plan.maturityCost_lt_of_unit ashikaga mufg hP unit_ashikaga_420.2 unit_mufg_420.1
      (by norm_num [mufg, ashikaga]; linarith)

/-- **三菱UFJ銀行（年1.445%・手数料2.2%）vs 中央労働金庫 手数料定額型（年1.525%・定額11,000円）**
同じく、借入額 3,000 万円以上・35 年間のどの月でも中央労働金庫（団体会員）のほうが真に安い。 -/
theorem chuoRokin_cheaper_than_mufg_always {P : ℝ} (hlo : 30000000 ≤ P)
    {k : ℕ} (hk : k ≤ 420) : chuoRokin.cost P 420 k < mufg.cost P 420 k := by
  have hP : (0 : ℝ) < P := by linarith
  refine Plan.cost_lt_of_dominates_at_maturity mufg chuoRokin hP (by norm_num [mufg])
    (by norm_num [mufg, chuoRokin]) ?_ ?_ hk
  · exact (Plan.earlyCost_lt_of_unit chuoRokin mufg hP unit_chuoRokin_420.2 unit_mufg_420.1
      (by norm_num [mufg, chuoRokin]; linarith)).le
  · exact Plan.maturityCost_lt_of_unit chuoRokin mufg hP unit_chuoRokin_420.2 unit_mufg_420.1
      (by norm_num [mufg, chuoRokin]; linarith)

/-- 金額の具体例（借入 5,000 万円）: 三菱UFJ − みずほゼロ型 の差は、
35 年完済でも 79 万円超、5 年（60 か月）で売却すると 100 万円超。 -/
theorem mufg_minus_mizuhoZero_5000 :
    790000 < mufg.cost 50000000 420 420 - mizuhoZero.cost 50000000 420 420
      ∧ 1000000 < mufg.cost 50000000 420 60 - mizuhoZero.cost 50000000 420 60 := by
  obtain ⟨a, -⟩ := unit_mufg_420
  obtain ⟨-, b⟩ := unit_mizuhoZero_420
  obtain ⟨c, -⟩ := unit_mufg_60
  obtain ⟨-, d⟩ := unit_mizuhoZero_60
  constructor
  · rw [Plan.cost_self, Plan.cost_self, Plan.maturityCost_eq, Plan.maturityCost_eq]
    generalize mufg.unitCost 420 420 = x at a ⊢
    generalize mizuhoZero.unitCost 420 420 = y at b ⊢
    norm_num [mufg, mizuhoZero] at a b ⊢
    linarith
  · rw [Plan.cost_of_lt _ _ (by norm_num), Plan.cost_of_lt _ _ (by norm_num), Plan.earlyCost_eq,
      Plan.earlyCost_eq]
    generalize mufg.unitCost 420 60 = x at c ⊢
    generalize mizuhoZero.unitCost 420 60 = y at d ⊢
    norm_num [mufg, mizuhoZero] at c d ⊢
    linarith

/-- 金額の具体例（借入 5,000 万円）: 三菱UFJ − 足利 の差は、5 年（60 か月）で売却すると 84 万円超、
35 年完済でも 22 万円超。 -/
theorem mufg_minus_ashikaga_5000 :
    840000 < mufg.cost 50000000 420 60 - ashikaga.cost 50000000 420 60
      ∧ 220000 < mufg.cost 50000000 420 420 - ashikaga.cost 50000000 420 420 := by
  obtain ⟨a, -⟩ := unit_mufg_60
  obtain ⟨-, b⟩ := unit_ashikaga_60
  obtain ⟨c, -⟩ := unit_mufg_420
  obtain ⟨-, d⟩ := unit_ashikaga_420
  constructor
  · rw [Plan.cost_of_lt _ _ (by norm_num), Plan.cost_of_lt _ _ (by norm_num), Plan.earlyCost_eq,
      Plan.earlyCost_eq]
    generalize mufg.unitCost 420 60 = x at a ⊢
    generalize ashikaga.unitCost 420 60 = y at b ⊢
    norm_num [mufg, ashikaga] at a b ⊢
    linarith
  · rw [Plan.cost_self, Plan.cost_self, Plan.maturityCost_eq, Plan.maturityCost_eq]
    generalize mufg.unitCost 420 420 = x at c ⊢
    generalize ashikaga.unitCost 420 420 = y at d ⊢
    norm_num [mufg, ashikaga] at c d ⊢
    linarith

/-- 金額の具体例（借入 5,000 万円）: 三菱UFJ − 中央労働金庫 の差は、5 年で売却すると 91 万円超、
35 年完済でも 26 万円超。 -/
theorem mufg_minus_chuoRokin_5000 :
    910000 < mufg.cost 50000000 420 60 - chuoRokin.cost 50000000 420 60
      ∧ 260000 < mufg.cost 50000000 420 420 - chuoRokin.cost 50000000 420 420 := by
  obtain ⟨a, -⟩ := unit_mufg_60
  obtain ⟨-, b⟩ := unit_chuoRokin_60
  obtain ⟨c, -⟩ := unit_mufg_420
  obtain ⟨-, d⟩ := unit_chuoRokin_420
  constructor
  · rw [Plan.cost_of_lt _ _ (by norm_num), Plan.cost_of_lt _ _ (by norm_num), Plan.earlyCost_eq,
      Plan.earlyCost_eq]
    generalize mufg.unitCost 420 60 = x at a ⊢
    generalize chuoRokin.unitCost 420 60 = y at b ⊢
    norm_num [mufg, chuoRokin] at a b ⊢
    linarith
  · rw [Plan.cost_self, Plan.cost_self, Plan.maturityCost_eq, Plan.maturityCost_eq]
    generalize mufg.unitCost 420 420 = x at c ⊢
    generalize chuoRokin.unitCost 420 420 = y at d ⊢
    norm_num [mufg, chuoRokin] at c d ⊢
    linarith

/-! ## §4b みずほ銀行の公表済み金利改定（+0.25%）を織り込んだ比較

改定後金利を借入当初から適用する（みずほに不利な側に倒した）プラン `mizuhoRevised`・`mizuhoZeroRevised` を使う。 -/

/-- **みずほ銀行（改定後金利）: ローン取扱手数料型（年1.525%+2.2%）vs 借入時負担ゼロ型（年1.725%）**
どんな借入額でも、逆転境界はちょうど 148 か月目（12 年 4 か月）。表示金利のままの場合
（`mizuho_fee_vs_zero_boundary` の 150 か月目）とほぼ同じで、同じ銀行の中の方式比較は金利改定に左右されにくい。 -/
theorem mizuho_fee_vs_zero_boundary_revised :
    ∀ P : ℝ, 0 < P → ∀ k ≤ 420,
      (mizuhoRevised.cost P 420 k < mizuhoZeroRevised.cost P 420 k ↔ 148 ≤ k) := by
  refine Plan.boundary_exact_all_loans mizuhoRevised mizuhoZeroRevised (by norm_num [mizuhoRevised])
    (by norm_num [mizuhoRevised, mizuhoZeroRevised]) rfl rfl (k₀ := 147) rfl (by norm_num) ?_ ?_
  · exact (unit_mizuhoZeroRevised_147.2.trans
      (lt_of_le_of_lt (by norm_num) unit_mizuhoRevised_147.1)).le
  · exact unit_mizuhoRevised_148.2.trans (lt_of_le_of_lt (by norm_num) unit_mizuhoZeroRevised_148.1)

/-- **三菱UFJ銀行（年1.445%+2.2%）vs みずほ銀行 借入時負担ゼロ型の改定後金利（年1.725%）**
借入 5,000 万円では、逆転境界はちょうど 99 か月目（8 年 3 か月）: それより早く売却・完済するなら、
改定後の金利で見てもみずほゼロ型のほうが安く、99 か月目以降は三菱UFJのほうが安い。 -/
theorem mufg_vs_mizuhoZeroRevised_boundary_5000 :
    ∀ k ≤ 420, (mufg.cost 50000000 420 k < mizuhoZeroRevised.cost 50000000 420 k ↔ 99 ≤ k) := by
  refine Plan.boundary_exact mufg mizuhoZeroRevised (by norm_num) (by norm_num [mufg])
    (by norm_num [mufg, mizuhoZeroRevised]) (k₀ := 98) rfl (by norm_num) ?_ ?_ ?_
  · exact (Plan.earlyCost_lt_of_unit mizuhoZeroRevised mufg (by norm_num) unit_mizuhoZeroRevised_98.2
      unit_mufg_98.1 (by norm_num [mufg, mizuhoZeroRevised])).le
  · exact Plan.earlyCost_lt_of_unit mufg mizuhoZeroRevised (by norm_num) unit_mufg_99.2
      unit_mizuhoZeroRevised_99.1 (by norm_num [mufg, mizuhoZeroRevised])
  · exact Plan.maturityCost_lt_of_unit mufg mizuhoZeroRevised (by norm_num) unit_mufg_420.2
      unit_mizuhoZeroRevised_420.1 (by norm_num [mufg, mizuhoZeroRevised])

/-- 同じ組み合わせを借入額 3,000 万〜1 億円の全域で: 96 か月目（8 年）までは改定後のみずほゼロ型が高くなく、
100 か月目（8 年 4 か月）以降は満期まで三菱UFJが真に安い。 -/
theorem mufg_vs_mizuhoZeroRevised_window {P : ℝ} (hlo : 30000000 ≤ P) (hhi : P ≤ 100000000) :
    (∀ k ≤ 96, mizuhoZeroRevised.cost P 420 k ≤ mufg.cost P 420 k)
      ∧ (∀ k, 100 ≤ k → k ≤ 420 → mufg.cost P 420 k < mizuhoZeroRevised.cost P 420 k) := by
  have hP : (0 : ℝ) < P := by linarith
  have hA : (0 : ℝ) < mufg.ratePct := by norm_num [mufg]
  have hAB : mufg.ratePct < mizuhoZeroRevised.ratePct := by norm_num [mufg, mizuhoZeroRevised]
  constructor
  · intro k hk
    exact Plan.cost_le_of_le_until mufg mizuhoZeroRevised hP hA hAB (by norm_num)
      (Plan.earlyCost_lt_of_unit mizuhoZeroRevised mufg hP unit_mizuhoZeroRevised_96.2
        unit_mufg_96.1 (by norm_num [mufg, mizuhoZeroRevised]; linarith)).le hk
  · intro k hk₁ hk
    exact Plan.cost_lt_of_lt_from mufg mizuhoZeroRevised hP hA hAB
      (Plan.earlyCost_lt_of_unit mufg mizuhoZeroRevised hP unit_mufg_100.2
        unit_mizuhoZeroRevised_100.1 (by norm_num [mufg, mizuhoZeroRevised]; linarith))
      (Plan.maturityCost_lt_of_unit mufg mizuhoZeroRevised hP unit_mufg_420.2
        unit_mizuhoZeroRevised_420.1 (by norm_num [mufg, mizuhoZeroRevised]; linarith)) hk₁ hk

/-! ## §5 途中売却での逆転と逆転境界月 -/

/-- **関西みらい銀行（年1.145%・手数料2.2%+55,000円、表面金利 2 位）vs 足利銀行（年1.525%・定額55,000円）**
借入 5,000 万円では、逆転境界はちょうど 73 か月目（6 年 1 か月）:
満期までのどの月 `k` でも「関西みらいのほうが安い ⇔ `73 ≤ k`」。
それより早く売却・完済すると、金利が 0.38% 高い足利銀行のほうが安い。 -/
theorem kansaiMirai_vs_ashikaga_boundary_5000 :
    ∀ k ≤ 420, (kansaiMirai.cost 50000000 420 k < ashikaga.cost 50000000 420 k ↔ 73 ≤ k) := by
  refine Plan.boundary_exact kansaiMirai ashikaga (by norm_num) (by norm_num [kansaiMirai])
    (by norm_num [kansaiMirai, ashikaga]) (k₀ := 72) rfl (by norm_num) ?_ ?_ ?_
  · exact (Plan.earlyCost_lt_of_unit ashikaga kansaiMirai (by norm_num) unit_ashikaga_72.2
      unit_kansaiMirai_72.1 (by norm_num [kansaiMirai, ashikaga])).le
  · exact Plan.earlyCost_lt_of_unit kansaiMirai ashikaga (by norm_num) unit_kansaiMirai_73.2
      unit_ashikaga_73.1 (by norm_num [kansaiMirai, ashikaga])
  · exact Plan.maturityCost_lt_of_unit kansaiMirai ashikaga (by norm_num) unit_kansaiMirai_420.2
      unit_ashikaga_420.1 (by norm_num [kansaiMirai, ashikaga])

/-- 同じ組み合わせを借入額 3,000 万円以上の全域で: 72 か月目（6 年）までは足利銀行が高くなく、
74 か月目（6 年 2 か月）以降は満期まで関西みらいが真に安い。 -/
theorem kansaiMirai_vs_ashikaga_window {P : ℝ} (hlo : 30000000 ≤ P) :
    (∀ k ≤ 72, ashikaga.cost P 420 k ≤ kansaiMirai.cost P 420 k)
      ∧ (∀ k, 74 ≤ k → k ≤ 420 → kansaiMirai.cost P 420 k < ashikaga.cost P 420 k) := by
  have hP : (0 : ℝ) < P := by linarith
  have hA : (0 : ℝ) < kansaiMirai.ratePct := by norm_num [kansaiMirai]
  have hAB : kansaiMirai.ratePct < ashikaga.ratePct := by norm_num [kansaiMirai, ashikaga]
  constructor
  · intro k hk
    exact Plan.cost_le_of_le_until kansaiMirai ashikaga hP hA hAB (by norm_num)
      (Plan.earlyCost_lt_of_unit ashikaga kansaiMirai hP unit_ashikaga_72.2
        unit_kansaiMirai_72.1 (by norm_num [kansaiMirai, ashikaga]; linarith)).le hk
  · intro k hk₁ hk
    exact Plan.cost_lt_of_lt_from kansaiMirai ashikaga hP hA hAB
      (Plan.earlyCost_lt_of_unit kansaiMirai ashikaga hP unit_kansaiMirai_74.2
        unit_ashikaga_74.1 (by norm_num [kansaiMirai, ashikaga]; linarith))
      (Plan.maturityCost_lt_of_unit kansaiMirai ashikaga hP unit_kansaiMirai_420.2
        unit_ashikaga_420.1 (by norm_num [kansaiMirai, ashikaga]; linarith)) hk₁ hk

/-- 金額の具体例（借入 5,000 万円・5 年で売却）: 表面金利 2 位の関西みらい（年1.145%）は、
足利銀行（年1.525%）より 18 万円超高くつく。 -/
theorem kansaiMirai_minus_ashikaga_5y :
    180000 < kansaiMirai.cost 50000000 420 60 - ashikaga.cost 50000000 420 60 := by
  obtain ⟨a, -⟩ := unit_kansaiMirai_60
  obtain ⟨-, b⟩ := unit_ashikaga_60
  rw [Plan.cost_of_lt _ _ (by norm_num), Plan.cost_of_lt _ _ (by norm_num), Plan.earlyCost_eq,
    Plan.earlyCost_eq]
  generalize kansaiMirai.unitCost 420 60 = x at a ⊢
  generalize ashikaga.unitCost 420 60 = y at b ⊢
  norm_num [kansaiMirai, ashikaga] at a b ⊢
  linarith

/-- **関西みらい銀行（年1.145%・手数料2.2%+55,000円）vs みずほ銀行 借入時負担ゼロ型（年1.475%）**
（みずほは 2026年12月の表示金利のまま。改定後の年1.725% で比べると境界は 49 か月目前後まで早まる。）
借入 5,000 万円では、逆転境界はちょうど 88 か月目（7 年 4 か月）:
満期までのどの月 `k` でも「関西みらいのほうが安い ⇔ `88 ≤ k`」。
それより早く売却・完済すると、金利が 0.33% 高いみずほゼロ型のほうが安い。 -/
theorem kansaiMirai_vs_mizuhoZero_boundary_5000 :
    ∀ k ≤ 420, (kansaiMirai.cost 50000000 420 k < mizuhoZero.cost 50000000 420 k ↔ 88 ≤ k) := by
  refine Plan.boundary_exact kansaiMirai mizuhoZero (by norm_num) (by norm_num [kansaiMirai])
    (by norm_num [kansaiMirai, mizuhoZero]) (k₀ := 87) rfl (by norm_num) ?_ ?_ ?_
  · exact (Plan.earlyCost_lt_of_unit mizuhoZero kansaiMirai (by norm_num) unit_mizuhoZero_87.2
      unit_kansaiMirai_87.1 (by norm_num [kansaiMirai, mizuhoZero])).le
  · exact Plan.earlyCost_lt_of_unit kansaiMirai mizuhoZero (by norm_num) unit_kansaiMirai_88.2
      unit_mizuhoZero_88.1 (by norm_num [kansaiMirai, mizuhoZero])
  · exact Plan.maturityCost_lt_of_unit kansaiMirai mizuhoZero (by norm_num) unit_kansaiMirai_420.2
      unit_mizuhoZero_420.1 (by norm_num [kansaiMirai, mizuhoZero])

/-- 同じ組み合わせを借入額 3,000 万〜1 億円の全域で: 86 か月目（7 年 2 か月）までに売却・完済すると
みずほゼロ型のほうが高くなく、89 か月目（7 年 5 か月）以降は満期まで関西みらいのほうが真に安い。 -/
theorem kansaiMirai_vs_mizuhoZero_window {P : ℝ} (hlo : 30000000 ≤ P) (hhi : P ≤ 100000000) :
    (∀ k ≤ 86, mizuhoZero.cost P 420 k ≤ kansaiMirai.cost P 420 k)
      ∧ (∀ k, 89 ≤ k → k ≤ 420 → kansaiMirai.cost P 420 k < mizuhoZero.cost P 420 k) := by
  have hP : (0 : ℝ) < P := by linarith
  have hA : (0 : ℝ) < kansaiMirai.ratePct := by norm_num [kansaiMirai]
  have hAB : kansaiMirai.ratePct < mizuhoZero.ratePct := by norm_num [kansaiMirai, mizuhoZero]
  constructor
  · intro k hk
    exact Plan.cost_le_of_le_until kansaiMirai mizuhoZero hP hA hAB (by norm_num)
      (Plan.earlyCost_lt_of_unit mizuhoZero kansaiMirai hP unit_mizuhoZero_86.2
        unit_kansaiMirai_86.1 (by norm_num [kansaiMirai, mizuhoZero]; linarith)).le hk
  · intro k hk₁ hk
    exact Plan.cost_lt_of_lt_from kansaiMirai mizuhoZero hP hA hAB
      (Plan.earlyCost_lt_of_unit kansaiMirai mizuhoZero hP unit_kansaiMirai_89.2
        unit_mizuhoZero_89.1 (by norm_num [kansaiMirai, mizuhoZero]; linarith))
      (Plan.maturityCost_lt_of_unit kansaiMirai mizuhoZero hP unit_kansaiMirai_420.2
        unit_mizuhoZero_420.1 (by norm_num [kansaiMirai, mizuhoZero]; linarith)) hk₁ hk

/-- 金額の具体例: 5 年（60 か月）で売却すると、表面金利 2 位の関西みらい（年1.145%）は
みずほゼロ型（年1.475%）より、借入 5,000 万円で 33 万円超、1 億円で 64 万円超高くつく。 -/
theorem kansaiMirai_minus_mizuhoZero_5y :
    330000 < kansaiMirai.cost 50000000 420 60 - mizuhoZero.cost 50000000 420 60
      ∧ 640000 < kansaiMirai.cost 100000000 420 60 - mizuhoZero.cost 100000000 420 60 := by
  obtain ⟨a, -⟩ := unit_kansaiMirai_60
  obtain ⟨-, b⟩ := unit_mizuhoZero_60
  constructor <;>
  · rw [Plan.cost_of_lt _ _ (by norm_num), Plan.cost_of_lt _ _ (by norm_num), Plan.earlyCost_eq,
      Plan.earlyCost_eq]
    generalize kansaiMirai.unitCost 420 60 = x at a ⊢
    generalize mizuhoZero.unitCost 420 60 = y at b ⊢
    norm_num [kansaiMirai, mizuhoZero] at a b ⊢
    linarith

/-- **表面金利 1 位でも早く売ると負ける**: 第四北越銀行（年0.95%・手数料2.2%、調査した中で最も低い
表面金利）は、借入額が 3,000 万円以上ならどの金額でも、46 か月目（3 年 10 か月）までに売却・完済すると
中央労働金庫 手数料定額型（年1.525%・定額11,000円）より安くならない。
（第四北越の全額繰上返済手数料は 0 円と仮定しているので、実際の差はこれ以上に開く。） -/
theorem daishiHokuetsu_loses_until_46 {P : ℝ} (hlo : 30000000 ≤ P)
    {k : ℕ} (hk : k ≤ 46) : chuoRokin.cost P 420 k ≤ daishiHokuetsu.cost P 420 k := by
  have hP : (0 : ℝ) < P := by linarith
  exact Plan.cost_le_of_le_until daishiHokuetsu chuoRokin hP (by norm_num [daishiHokuetsu])
    (by norm_num [daishiHokuetsu, chuoRokin]) (by norm_num)
    (Plan.earlyCost_lt_of_unit chuoRokin daishiHokuetsu hP unit_chuoRokin_46.2
      unit_daishiHokuetsu_46.1 (by norm_num [daishiHokuetsu, chuoRokin]; linarith)).le hk

/-! ## §6 同じ銀行の中での方式逆転

定額費用と繰上返済手数料が同じなので、境界月は借入額に依らない（`boundary_exact_all_loans`）。 -/

/-- **みずほ銀行: ローン取扱手数料型（年1.275%+2.2%）vs 借入時負担ゼロ型（年1.475%）**
どんな借入額でも、逆転境界はちょうど 150 か月目（12 年 6 か月）。それより前に売却・完済するなら
ゼロ型、150 か月目以降まで持つなら手数料型が安い。 -/
theorem mizuho_fee_vs_zero_boundary :
    ∀ P : ℝ, 0 < P → ∀ k ≤ 420, (mizuho.cost P 420 k < mizuhoZero.cost P 420 k ↔ 150 ≤ k) := by
  refine Plan.boundary_exact_all_loans mizuho mizuhoZero (by norm_num [mizuho])
    (by norm_num [mizuho, mizuhoZero]) rfl rfl (k₀ := 149) rfl (by norm_num) ?_ ?_
  · exact (unit_mizuhoZero_149.2.trans (lt_of_le_of_lt (by norm_num) unit_mizuho_149.1)).le
  · exact unit_mizuho_150.2.trans (lt_of_le_of_lt (by norm_num) unit_mizuhoZero_150.1)

/-- **PayPay銀行: 事務手数料定率型（年1.700%+2.2%）vs 0円型（年2.000%）**
どんな借入額でも、逆転境界はちょうど 94 か月目（7 年 10 か月）。 -/
theorem paypay_fee_vs_zero_boundary :
    ∀ P : ℝ, 0 < P → ∀ k ≤ 420, (paypay.cost P 420 k < paypayZero.cost P 420 k ↔ 94 ≤ k) := by
  refine Plan.boundary_exact_all_loans paypay paypayZero (by norm_num [paypay])
    (by norm_num [paypay, paypayZero]) rfl rfl (k₀ := 93) rfl (by norm_num) ?_ ?_
  · exact (unit_paypayZero_93.2.trans (lt_of_le_of_lt (by norm_num) unit_paypay_93.1)).le
  · exact unit_paypay_94.2.trans (lt_of_le_of_lt (by norm_num) unit_paypayZero_94.1)

/-- **福岡銀行: 保証料一括型（年1.575%+保証料21,033円/100万円）vs 保証料内包型（年1.775%）**
保証料の返戻がない場合、どんな借入額でも逆転境界はちょうど 140 か月目（11 年 8 か月）。 -/
theorem fukuoka_lump_vs_addon_boundary :
    ∀ P : ℝ, 0 < P → ∀ k ≤ 420,
      (fukuokaLump.cost P 420 k < fukuokaAddon.cost P 420 k ↔ 140 ≤ k) := by
  refine Plan.boundary_exact_all_loans fukuokaLump fukuokaAddon (by norm_num [fukuokaLump])
    (by norm_num [fukuokaLump, fukuokaAddon]) rfl rfl (k₀ := 139) rfl (by norm_num) ?_ ?_
  · exact (unit_fukuokaAddon_139.2.trans (lt_of_le_of_lt (by norm_num) unit_fukuokaLump_139.1)).le
  · exact unit_fukuokaLump_140.2.trans (lt_of_le_of_lt (by norm_num) unit_fukuokaAddon_140.1)

/-- **関西みらい銀行: 融資手数料型（年1.145%+2.2%+55,000円）vs 保証料金利上乗せ型（年1.375%+88,000円）**
借入 5,000 万円では、逆転境界はちょうど 124 か月目（10 年 4 か月）。
それより早く売却・完済するなら、金利が 0.23% 高い上乗せ型のほうが安い。 -/
theorem kansaiMirai_fee_vs_addon_boundary_5000 :
    ∀ k ≤ 420,
      (kansaiMirai.cost 50000000 420 k < kansaiMiraiAddon.cost 50000000 420 k ↔ 124 ≤ k) := by
  refine Plan.boundary_exact kansaiMirai kansaiMiraiAddon (by norm_num)
    (by norm_num [kansaiMirai]) (by norm_num [kansaiMirai, kansaiMiraiAddon]) (k₀ := 123) rfl
    (by norm_num) ?_ ?_ ?_
  · exact (Plan.earlyCost_lt_of_unit kansaiMiraiAddon kansaiMirai (by norm_num)
      unit_kansaiMiraiAddon_123.2 unit_kansaiMirai_123.1
      (by norm_num [kansaiMirai, kansaiMiraiAddon])).le
  · exact Plan.earlyCost_lt_of_unit kansaiMirai kansaiMiraiAddon (by norm_num)
      unit_kansaiMirai_124.2 unit_kansaiMiraiAddon_124.1
      (by norm_num [kansaiMirai, kansaiMiraiAddon])
  · exact Plan.maturityCost_lt_of_unit kansaiMirai kansaiMiraiAddon (by norm_num)
      unit_kansaiMirai_420.2 unit_kansaiMiraiAddon_420.1
      (by norm_num [kansaiMirai, kansaiMiraiAddon])

/-- 同じ組み合わせを借入額 3,000 万〜1 億円の全域で: 120 か月目（10 年）までは上乗せ型が高くなく、
126 か月目（10 年 6 か月）以降は満期まで手数料型が真に安い。 -/
theorem kansaiMirai_fee_vs_addon_window {P : ℝ} (hlo : 30000000 ≤ P) (hhi : P ≤ 100000000) :
    (∀ k ≤ 120, kansaiMiraiAddon.cost P 420 k ≤ kansaiMirai.cost P 420 k)
      ∧ (∀ k, 126 ≤ k → k ≤ 420 → kansaiMirai.cost P 420 k < kansaiMiraiAddon.cost P 420 k) := by
  have hP : (0 : ℝ) < P := by linarith
  have hA : (0 : ℝ) < kansaiMirai.ratePct := by norm_num [kansaiMirai]
  have hAB : kansaiMirai.ratePct < kansaiMiraiAddon.ratePct := by
    norm_num [kansaiMirai, kansaiMiraiAddon]
  constructor
  · intro k hk
    exact Plan.cost_le_of_le_until kansaiMirai kansaiMiraiAddon hP hA hAB (by norm_num)
      (Plan.earlyCost_lt_of_unit kansaiMiraiAddon kansaiMirai hP unit_kansaiMiraiAddon_120.2
        unit_kansaiMirai_120.1 (by norm_num [kansaiMirai, kansaiMiraiAddon]; linarith)).le hk
  · intro k hk₁ hk
    exact Plan.cost_lt_of_lt_from kansaiMirai kansaiMiraiAddon hP hA hAB
      (Plan.earlyCost_lt_of_unit kansaiMirai kansaiMiraiAddon hP unit_kansaiMirai_126.2
        unit_kansaiMiraiAddon_126.1 (by norm_num [kansaiMirai, kansaiMiraiAddon]; linarith))
      (Plan.maturityCost_lt_of_unit kansaiMirai kansaiMiraiAddon hP unit_kansaiMirai_420.2
        unit_kansaiMiraiAddon_420.1 (by norm_num [kansaiMirai, kansaiMiraiAddon]; linarith)) hk₁ hk

/-- 金額の具体例（借入 5,000 万円・5 年で売却）: 関西みらい銀行の中で、
上乗せ型（年1.375%）は手数料型（年1.145%）より 51 万円超安い。 -/
theorem kansaiMirai_fee_minus_addon_5y :
    510000 < kansaiMirai.cost 50000000 420 60 - kansaiMiraiAddon.cost 50000000 420 60 := by
  obtain ⟨a, -⟩ := unit_kansaiMirai_60
  obtain ⟨-, b⟩ := unit_kansaiMiraiAddon_60
  rw [Plan.cost_of_lt _ _ (by norm_num), Plan.cost_of_lt _ _ (by norm_num), Plan.earlyCost_eq,
    Plan.earlyCost_eq]
  generalize kansaiMirai.unitCost 420 60 = x at a ⊢
  generalize kansaiMiraiAddon.unitCost 420 60 = y at b ⊢
  norm_num [kansaiMirai, kansaiMiraiAddon] at a b ⊢
  linarith

/-- **福岡銀行: 融資手数料型（年1.525%+2.2%）vs 保証料内包型（年1.775%+55,000円）**
借入 5,000 万円では、逆転境界はちょうど 109 か月目（9 年 1 か月）。 -/
theorem fukuoka_fee_vs_addon_boundary_5000 :
    ∀ k ≤ 420, (fukuokaFee.cost 50000000 420 k < fukuokaAddon.cost 50000000 420 k ↔ 109 ≤ k) := by
  refine Plan.boundary_exact fukuokaFee fukuokaAddon (by norm_num) (by norm_num [fukuokaFee])
    (by norm_num [fukuokaFee, fukuokaAddon]) (k₀ := 108) rfl (by norm_num) ?_ ?_ ?_
  · exact (Plan.earlyCost_lt_of_unit fukuokaAddon fukuokaFee (by norm_num) unit_fukuokaAddon_108.2
      unit_fukuokaFee_108.1 (by norm_num [fukuokaFee, fukuokaAddon])).le
  · exact Plan.earlyCost_lt_of_unit fukuokaFee fukuokaAddon (by norm_num) unit_fukuokaFee_109.2
      unit_fukuokaAddon_109.1 (by norm_num [fukuokaFee, fukuokaAddon])
  · exact Plan.maturityCost_lt_of_unit fukuokaFee fukuokaAddon (by norm_num) unit_fukuokaFee_420.2
      unit_fukuokaAddon_420.1 (by norm_num [fukuokaFee, fukuokaAddon])

/-- 同じ組み合わせを借入額 3,000 万〜1 億円の全域で: 104 か月目（8 年 8 か月）までは内包型が高くなく、
112 か月目（9 年 4 か月）以降は満期まで手数料型が真に安い。 -/
theorem fukuoka_fee_vs_addon_window {P : ℝ} (hlo : 30000000 ≤ P) (hhi : P ≤ 100000000) :
    (∀ k ≤ 104, fukuokaAddon.cost P 420 k ≤ fukuokaFee.cost P 420 k)
      ∧ (∀ k, 112 ≤ k → k ≤ 420 → fukuokaFee.cost P 420 k < fukuokaAddon.cost P 420 k) := by
  have hP : (0 : ℝ) < P := by linarith
  have hA : (0 : ℝ) < fukuokaFee.ratePct := by norm_num [fukuokaFee]
  have hAB : fukuokaFee.ratePct < fukuokaAddon.ratePct := by norm_num [fukuokaFee, fukuokaAddon]
  constructor
  · intro k hk
    exact Plan.cost_le_of_le_until fukuokaFee fukuokaAddon hP hA hAB (by norm_num)
      (Plan.earlyCost_lt_of_unit fukuokaAddon fukuokaFee hP unit_fukuokaAddon_104.2
        unit_fukuokaFee_104.1 (by norm_num [fukuokaFee, fukuokaAddon]; linarith)).le hk
  · intro k hk₁ hk
    exact Plan.cost_lt_of_lt_from fukuokaFee fukuokaAddon hP hA hAB
      (Plan.earlyCost_lt_of_unit fukuokaFee fukuokaAddon hP unit_fukuokaFee_112.2
        unit_fukuokaAddon_112.1 (by norm_num [fukuokaFee, fukuokaAddon]; linarith))
      (Plan.maturityCost_lt_of_unit fukuokaFee fukuokaAddon hP unit_fukuokaFee_420.2
        unit_fukuokaAddon_420.1 (by norm_num [fukuokaFee, fukuokaAddon]; linarith)) hk₁ hk

/-- **福岡銀行: 融資手数料型 vs 保証料一括型（返戻なし）**
借入額が 5,600 万円以下なら、手数料型は金利も借入時費用も一括型以下なので、
1 か月目以降どの月でも手数料型が真に安い（返戻がなければ一括型を選ぶ理由がない）。 -/
theorem fukuoka_fee_dominates_lump {P : ℝ} (hP : 0 < P) (hhi : P ≤ 56000000) {k : ℕ}
    (hk1 : 0 < k) (hk : k ≤ 420) : fukuokaFee.cost P 420 k < fukuokaLump.cost P 420 k := by
  refine Plan.cost_lt_of_rate_lt_of_fees_le fukuokaFee fukuokaLump hP (by norm_num [fukuokaFee])
    (by norm_num [fukuokaFee, fukuokaLump]) ?_ (by norm_num [fukuokaFee, fukuokaLump]) hk1 hk
  norm_num [Plan.upfront, fukuokaFee, fukuokaLump]
  linarith

/-- **保証料の返戻率による逆転（福岡銀行・借入 5,000 万円・5 年で売却）**
一括前払いした保証料 `0.021033 × 5,000 万 = 1,051,650` 円のうち割合 `ρ` が完済時に戻るとすると、
`ρ ≥ 13%` なら一括型が手数料型より安く、`ρ ≤ 12%` なら手数料型のほうが安い
（分岐となる返戻率は約 12.05%。実際の返戻額は保証会社所定の計算による）。 -/
theorem fukuoka_lump_refund_threshold_5y (ρ : ℝ) :
    (0.13 ≤ ρ → fukuokaLump.earlyCost 50000000 420 60 - ρ * (0.021033 * 50000000)
        < fukuokaFee.earlyCost 50000000 420 60)
      ∧ (ρ ≤ 0.12 → fukuokaFee.earlyCost 50000000 420 60
        < fukuokaLump.earlyCost 50000000 420 60 - ρ * (0.021033 * 50000000)) := by
  obtain ⟨a₁, a₂⟩ := unit_fukuokaFee_60
  obtain ⟨b₁, b₂⟩ := unit_fukuokaLump_60
  rw [Plan.earlyCost_eq, Plan.earlyCost_eq]
  generalize fukuokaFee.unitCost 420 60 = x at a₁ a₂ ⊢
  generalize fukuokaLump.unitCost 420 60 = y at b₁ b₂ ⊢
  norm_num [fukuokaFee, fukuokaLump] at a₁ a₂ b₁ b₂ ⊢
  constructor <;> intro h <;> linarith

/-- **手数料 2.2% vs 金利 +0.2%（auじぶん銀行の年1.734% を基準にした仮想比較）**
どんな借入額でも、逆転境界はちょうど 147 か月目（12 年 3 か月）。
とくに 120 か月目は「+0.2%」側が安く、180 か月目は「手数料 2.2%」側が安い
（`scripts/simulate.py` の自己テストはこの事実と一致することを確認している）。 -/
theorem auJibun_fee_vs_plus_boundary :
    ∀ P : ℝ, 0 < P → ∀ k ≤ 420, (auJibun.cost P 420 k < auJibunPlus.cost P 420 k ↔ 147 ≤ k) := by
  refine Plan.boundary_exact_all_loans auJibun auJibunPlus (by norm_num [auJibun])
    (by norm_num [auJibun, auJibunPlus]) rfl rfl (k₀ := 146) rfl (by norm_num) ?_ ?_
  · exact (unit_auJibunPlus_146.2.trans (lt_of_le_of_lt (by norm_num) unit_auJibun_146.1)).le
  · exact unit_auJibun_147.2.trans (lt_of_le_of_lt (by norm_num) unit_auJibunPlus_147.1)

/-! ## §7 表面金利の順位と実質コストの順位

直接確認した 7 プランを表面金利の低い順に並べると
第四北越 0.95% < 関西みらい 1.145% < みずほ 1.275% < 三菱UFJ 1.445% < みずほゼロ型 1.475%
< 足利 1.525% = 中央労働金庫 1.525%。
`ranking_at_5y`・`ranking_at_maturity` はみずほを 2026年12月の表示金利のまま、
`ranking_at_5y_revised`・`ranking_at_maturity_revised` は公表済みの改定後金利（+0.25%）で並べたもの。 -/

/-- **5 年（60 か月）で売却したときの実質コスト順位**（借入額 3,000 万〜1 億円の全域）:
第四北越 < みずほゼロ型 < 中央労働金庫 < 足利 < 関西みらい < みずほ < 三菱UFJ。
表面金利 2〜4 位の 3 プラン（すべて手数料 2.2% 型）が下位 3 つに落ち、
表面金利 5〜6 位の 3 プラン（初期費用が小さい型）が 2〜4 位に上がる。 -/
theorem ranking_at_5y {P : ℝ} (hlo : 30000000 ≤ P) (hhi : P ≤ 100000000) :
    daishiHokuetsu.cost P 420 60 < mizuhoZero.cost P 420 60
      ∧ mizuhoZero.cost P 420 60 < chuoRokin.cost P 420 60
      ∧ chuoRokin.cost P 420 60 < ashikaga.cost P 420 60
      ∧ ashikaga.cost P 420 60 < kansaiMirai.cost P 420 60
      ∧ kansaiMirai.cost P 420 60 < mizuho.cost P 420 60
      ∧ mizuho.cost P 420 60 < mufg.cost P 420 60 := by
  have hP : (0 : ℝ) < P := by linarith
  have h60 : ∀ p : Plan, p.cost P 420 60 = p.earlyCost P 420 60 :=
    fun p => Plan.cost_of_lt p P (by norm_num)
  simp only [h60]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_daishiHokuetsu_60.2 unit_mizuhoZero_60.1
      (by norm_num [daishiHokuetsu, mizuhoZero]; linarith)
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_mizuhoZero_60.2 unit_chuoRokin_60.1
      (by norm_num [mizuhoZero, chuoRokin]; linarith)
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_chuoRokin_60.2 unit_ashikaga_60.1
      (by norm_num [chuoRokin, ashikaga]; linarith)
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_ashikaga_60.2 unit_kansaiMirai_60.1
      (by norm_num [ashikaga, kansaiMirai]; linarith)
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_kansaiMirai_60.2 unit_mizuho_60.1
      (by norm_num [kansaiMirai, mizuho]; linarith)
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_mizuho_60.2 unit_mufg_60.1
      (by norm_num [mizuho, mufg]; linarith)

/-- **35 年完済したときの実質コスト順位**（借入額 3,000 万〜1 億円の全域）:
第四北越 < 関西みらい < みずほ < みずほゼロ型 < 中央労働金庫 < 足利 < 三菱UFJ。
満期まで持っても、表面金利 4 位の三菱UFJは 7 プラン中もっとも高くつく。 -/
theorem ranking_at_maturity {P : ℝ} (hlo : 30000000 ≤ P) (hhi : P ≤ 100000000) :
    daishiHokuetsu.cost P 420 420 < kansaiMirai.cost P 420 420
      ∧ kansaiMirai.cost P 420 420 < mizuho.cost P 420 420
      ∧ mizuho.cost P 420 420 < mizuhoZero.cost P 420 420
      ∧ mizuhoZero.cost P 420 420 < chuoRokin.cost P 420 420
      ∧ chuoRokin.cost P 420 420 < ashikaga.cost P 420 420
      ∧ ashikaga.cost P 420 420 < mufg.cost P 420 420 := by
  have hP : (0 : ℝ) < P := by linarith
  simp only [Plan.cost_self]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_daishiHokuetsu_420.2 unit_kansaiMirai_420.1
      (by norm_num [daishiHokuetsu, kansaiMirai]; linarith)
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_kansaiMirai_420.2 unit_mizuho_420.1
      (by norm_num [kansaiMirai, mizuho]; linarith)
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_mizuho_420.2 unit_mizuhoZero_420.1
      (by norm_num [mizuho, mizuhoZero]; linarith)
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_mizuhoZero_420.2 unit_chuoRokin_420.1
      (by norm_num [mizuhoZero, chuoRokin]; linarith)
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_chuoRokin_420.2 unit_ashikaga_420.1
      (by norm_num [chuoRokin, ashikaga]; linarith)
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_ashikaga_420.2 unit_mufg_420.1
      (by norm_num [ashikaga, mufg]; linarith)

/-- **5 年で売却したときの実質コスト順位（みずほは改定後金利）**（借入額 3,000 万〜1 億円の全域）:
第四北越 < 中央労働金庫 < 足利 < 関西みらい < みずほゼロ型(1.725%) < 三菱UFJ < みずほ(1.525%)。
表面金利が同率最下位（1.525%）の中央労働金庫・足利が 2・3 位に上がり、
手数料 2.2% 型の関西みらい・三菱UFJ・みずほはその下に並ぶ。 -/
theorem ranking_at_5y_revised {P : ℝ} (hlo : 30000000 ≤ P) (hhi : P ≤ 100000000) :
    daishiHokuetsu.cost P 420 60 < chuoRokin.cost P 420 60
      ∧ chuoRokin.cost P 420 60 < ashikaga.cost P 420 60
      ∧ ashikaga.cost P 420 60 < kansaiMirai.cost P 420 60
      ∧ kansaiMirai.cost P 420 60 < mizuhoZeroRevised.cost P 420 60
      ∧ mizuhoZeroRevised.cost P 420 60 < mufg.cost P 420 60
      ∧ mufg.cost P 420 60 < mizuhoRevised.cost P 420 60 := by
  have hP : (0 : ℝ) < P := by linarith
  have h60 : ∀ p : Plan, p.cost P 420 60 = p.earlyCost P 420 60 :=
    fun p => Plan.cost_of_lt p P (by norm_num)
  simp only [h60]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_daishiHokuetsu_60.2 unit_chuoRokin_60.1
      (by norm_num [daishiHokuetsu, chuoRokin]; linarith)
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_chuoRokin_60.2 unit_ashikaga_60.1
      (by norm_num [chuoRokin, ashikaga]; linarith)
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_ashikaga_60.2 unit_kansaiMirai_60.1
      (by norm_num [ashikaga, kansaiMirai]; linarith)
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_kansaiMirai_60.2 unit_mizuhoZeroRevised_60.1
      (by norm_num [kansaiMirai, mizuhoZeroRevised]; linarith)
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_mizuhoZeroRevised_60.2 unit_mufg_60.1
      (by norm_num [mizuhoZeroRevised, mufg]; linarith)
  · exact Plan.earlyCost_lt_of_unit _ _ hP unit_mufg_60.2 unit_mizuhoRevised_60.1
      (by norm_num [mufg, mizuhoRevised]; linarith)

/-- **35 年完済したときの実質コスト順位（みずほは改定後金利）**（借入額 3,000 万〜1 億円の全域）:
第四北越 < 関西みらい < 中央労働金庫 < 足利 < 三菱UFJ < みずほ(1.525%) < みずほゼロ型(1.725%)。
満期まで持っても、金利 1.525% の中央労働金庫・足利は金利 1.445% の三菱UFJより安い。 -/
theorem ranking_at_maturity_revised {P : ℝ} (hlo : 30000000 ≤ P) (hhi : P ≤ 100000000) :
    daishiHokuetsu.cost P 420 420 < kansaiMirai.cost P 420 420
      ∧ kansaiMirai.cost P 420 420 < chuoRokin.cost P 420 420
      ∧ chuoRokin.cost P 420 420 < ashikaga.cost P 420 420
      ∧ ashikaga.cost P 420 420 < mufg.cost P 420 420
      ∧ mufg.cost P 420 420 < mizuhoRevised.cost P 420 420
      ∧ mizuhoRevised.cost P 420 420 < mizuhoZeroRevised.cost P 420 420 := by
  have hP : (0 : ℝ) < P := by linarith
  simp only [Plan.cost_self]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_daishiHokuetsu_420.2 unit_kansaiMirai_420.1
      (by norm_num [daishiHokuetsu, kansaiMirai]; linarith)
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_kansaiMirai_420.2 unit_chuoRokin_420.1
      (by norm_num [kansaiMirai, chuoRokin]; linarith)
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_chuoRokin_420.2 unit_ashikaga_420.1
      (by norm_num [chuoRokin, ashikaga]; linarith)
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_ashikaga_420.2 unit_mufg_420.1
      (by norm_num [ashikaga, mufg]; linarith)
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_mufg_420.2 unit_mizuhoRevised_420.1
      (by norm_num [mufg, mizuhoRevised]; linarith)
  · exact Plan.maturityCost_lt_of_unit _ _ hP unit_mizuhoRevised_420.2 unit_mizuhoZeroRevised_420.1
      (by norm_num [mizuhoRevised, mizuhoZeroRevised]; linarith)

/-! ## §8 住宅ローン控除（控除率 0.7%）の逆ザヤは起きない -/

/-- 表面金利が年 0.7% 以上のプランでは、借入限度額・税額・所得がどうであっても、
住宅ローン控除（年末残高 × 0.7%）がその年の利息を上回る「逆ザヤ」は起きない。 -/
theorem no_negativeCarry_of_ratePct_ge (p : Plan) (hr : 0.7 ≤ p.ratePct) {P L T income incomeCap : ℝ}
    {n y : ℕ} (hP : 0 ≤ P) (hn : 0 < n) (hy : 12 * (y + 1) ≤ n) :
    ¬ NegativeCarry 0.007 L T income incomeCap P p.monthly n y := by
  have hpos : (0 : ℝ) < p.ratePct := by linarith
  refine no_negativeCarry_of_rate_ge hP (Plan.monthly_pos hpos) hn (by norm_num) hy ?_
  unfold Plan.monthly
  linarith

/-- 調査した変動金利のうち最も低い第四北越銀行の年 0.95% でも逆ザヤは起きない
（したがって、それ以上の金利であるこのファイルの全プランでも起きない）。 -/
theorem daishiHokuetsu_no_negativeCarry {P L T income incomeCap : ℝ} {y : ℕ} (hP : 0 ≤ P)
    (hy : y < 35) :
    ¬ NegativeCarry 0.007 L T income incomeCap P daishiHokuetsu.monthly 420 y :=
  no_negativeCarry_of_ratePct_ge daishiHokuetsu (by norm_num [daishiHokuetsu]) hP (by norm_num)
    (by omega)

end RealBanks

end Mortgage
