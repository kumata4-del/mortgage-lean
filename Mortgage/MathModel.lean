module

public import Mathlib

/-!
# 住宅ローンの数理モデル（Mathlib による形式証明）

実数 `ℝ` 上で、元利均等返済・諸費用方式の逆転・住宅ローン控除・繰上返済 vs 運用を定式化する。
金額は円、`r` は **月利**（年利 ÷ 12）、`n` は返済回数（月数）、`k` は経過月数。

* §1 元利均等返済: 返済額 `payment`・残債 `balance`（漸化式）・閉形式 `balance_eq`・
  完済 `balance_final`・金利に対する単調性 `payment_strictMono_rate` / `balance_mono_rate`
* §2 逆転境界: `reversal_boundary`（低金利・高手数料プランが勝ち始める月 `k*` の一意存在）、
  `fee_vs_addon_boundary`（手数料型 vs 金利上乗せ型）、境界の上下評価 `addon_extra_interest_ge/le`
* §3 住宅ローン控除: `no_negativeCarry_of_rate_ge`（逆ザヤ消滅金利 = 控除率）、
  借入限度額・税額・所得による消滅条件
* §4 繰上返済 vs 非課税運用: `invest_better_iff`、端点解 `optimal_allocation_corner`、
  控除込み実質金利 `effectiveRate` と `invest_beats_prepay_iff`

モデルの前提（円未満の端数処理なし・金利一定・毎月末払い）は各定義の docstring を参照。
-/

@[expose] public section

open Finset

namespace Mortgage

variable {P r r₁ r₂ : ℝ} {n k : ℕ}

/-! ## §1 元利均等返済の厳密式と残債推移 -/

/-- 月次返済額（元利均等）: `A = P·r·(1+r)^n / ((1+r)^n − 1)`。 -/
noncomputable def payment (P r : ℝ) (n : ℕ) : ℝ :=
  P * r * (1 + r) ^ n / ((1 + r) ^ n - 1)

/-- `k` か月後の残債。漸化式 `B₀ = P`, `B_{k+1} = B_k·(1+r) − A` で定義する。 -/
noncomputable def balance (P r : ℝ) (n : ℕ) : ℕ → ℝ
  | 0 => P
  | k + 1 => balance P r n k * (1 + r) - payment P r n

/-- 総支払額（`n` 回分の返済額の和）。 -/
noncomputable def totalPayment (P r : ℝ) (n : ℕ) : ℝ :=
  ∑ _k ∈ range n, payment P r n

/-- 年金現価係数 `a_n(r) = ∑_{k=1}^{n} (1+r)^{-k}`。 -/
noncomputable def annuity (r : ℝ) (n : ℕ) : ℝ :=
  ∑ k ∈ range n, ((1 + r) ^ (k + 1))⁻¹

@[simp] theorem balance_zero (P r : ℝ) (n : ℕ) : balance P r n 0 = P := rfl

theorem balance_succ (P r : ℝ) (n k : ℕ) :
    balance P r n (k + 1) = balance P r n k * (1 + r) - payment P r n := rfl

theorem one_lt_pow_rate (hr : 0 < r) (hn : 0 < n) : 1 < (1 + r) ^ n :=
  one_lt_pow₀ (by linarith) hn.ne'

theorem pow_rate_sub_one_pos (hr : 0 < r) (hn : 0 < n) : 0 < (1 + r) ^ n - 1 :=
  sub_pos.mpr (one_lt_pow_rate hr hn)

/-- 残債の閉形式（その1）: `B_k = P(1+r)^k − A·((1+r)^k − 1)/r`。 -/
theorem balance_closed (P : ℝ) (hr : 0 < r) (n k : ℕ) :
    balance P r n k = P * (1 + r) ^ k - payment P r n * (((1 + r) ^ k - 1) / r) := by
  have hr' : r ≠ 0 := hr.ne'
  induction k with
  | zero => simp
  | succ k ih =>
    rw [balance_succ, ih]
    field_simp
    ring

/-- 残債の閉形式（その2）: `B_k = P·((1+r)^n − (1+r)^k) / ((1+r)^n − 1)`。 -/
theorem balance_eq (P : ℝ) (hr : 0 < r) (hn : 0 < n) (k : ℕ) :
    balance P r n k = P * ((1 + r) ^ n - (1 + r) ^ k) / ((1 + r) ^ n - 1) := by
  have hr' : r ≠ 0 := hr.ne'
  have hq : (1 + r) ^ n - 1 ≠ 0 := (pow_rate_sub_one_pos hr hn).ne'
  rw [balance_closed P hr, payment]
  field_simp
  ring

/-- **完済条件**: `n` か月後の残債はちょうど 0。 -/
theorem balance_final (P : ℝ) (hr : 0 < r) (hn : 0 < n) : balance P r n n = 0 := by
  rw [balance_eq P hr hn]
  simp

/-- 残債は経過月数について単調減少。 -/
theorem balance_anti (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n) {j k : ℕ} (hjk : j ≤ k) :
    balance P r n k ≤ balance P r n j := by
  rw [balance_eq P hr hn, balance_eq P hr hn]
  have h1 : (1 + r) ^ j ≤ (1 + r) ^ k := pow_le_pow_right₀ (by linarith) hjk
  have h2 := pow_rate_sub_one_pos hr hn
  rw [div_eq_mul_inv, div_eq_mul_inv]
  exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (by linarith) hP)
    (inv_nonneg.mpr h2.le)

theorem balance_nonneg (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n) (hk : k ≤ n) :
    0 ≤ balance P r n k := by
  have h := balance_anti hP hr hn hk
  rwa [balance_final P hr hn] at h

theorem balance_le_principal (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n) (k : ℕ) :
    balance P r n k ≤ P := by
  simpa using balance_anti hP hr hn (Nat.zero_le k)

theorem balance_pos (hP : 0 < P) (hr : 0 < r) (hk : k < n) : 0 < balance P r n k := by
  have hn : 0 < n := by omega
  rw [balance_eq P hr hn]
  have h1 : (1 + r) ^ k < (1 + r) ^ n := pow_lt_pow_right₀ (by linarith) hk
  exact div_pos (mul_pos hP (by linarith)) (pow_rate_sub_one_pos hr hn)

/-- 年金現価係数の閉形式: `r·a_n(r) = 1 − (1+r)^{-n}`。 -/
theorem annuity_mul (hr : 0 < r) (n : ℕ) : r * annuity r n = 1 - ((1 + r) ^ n)⁻¹ := by
  have hq : (1 + r) ≠ 0 := (by linarith : (0 : ℝ) < 1 + r).ne'
  induction n with
  | zero => simp [annuity]
  | succ n ih =>
    have hstep : annuity r (n + 1) = annuity r n + ((1 + r) ^ (n + 1))⁻¹ := by
      simp [annuity, sum_range_succ]
    rw [hstep, mul_add, ih]
    field_simp
    ring

theorem annuity_pos (hr : 0 < r) (hn : 0 < n) : 0 < annuity r n := by
  unfold annuity
  have hq : (0 : ℝ) < 1 + r := by linarith
  exact sum_pos (fun k _ => by positivity) (nonempty_range_iff.mpr hn.ne')

/-- 返済額は「元本 ÷ 年金現価係数」。 -/
theorem payment_eq_div_annuity (P : ℝ) (hr : 0 < r) (hn : 0 < n) :
    payment P r n = P / annuity r n := by
  have hr' : r ≠ 0 := hr.ne'
  have hq : (0 : ℝ) < 1 + r := by linarith
  have hqn : (1 + r) ^ n ≠ 0 := (pow_pos hq n).ne'
  have hd : (1 + r) ^ n - 1 ≠ 0 := (pow_rate_sub_one_pos hr hn).ne'
  have ha : annuity r n = (1 - ((1 + r) ^ n)⁻¹) / r := by
    rw [← annuity_mul hr n]
    field_simp
  rw [ha, payment]
  field_simp

/-- **現在価値の恒等式**: `n` 回の返済額を月利 `r` で割り引いた合計は元本に等しい。 -/
theorem principal_eq_pv (P : ℝ) (hr : 0 < r) (hn : 0 < n) :
    ∑ k ∈ range n, payment P r n / (1 + r) ^ (k + 1) = P := by
  have ha := (annuity_pos hr hn).ne'
  simp only [div_eq_mul_inv]
  rw [← mul_sum, ← annuity, payment_eq_div_annuity P hr hn]
  field_simp

theorem annuity_strictAnti (hn : 0 < n) (h₁ : 0 < r₁) (h : r₁ < r₂) :
    annuity r₂ n < annuity r₁ n := by
  unfold annuity
  apply sum_lt_sum_of_nonempty (nonempty_range_iff.mpr hn.ne')
  intro k _
  have hq : (0 : ℝ) < 1 + r₁ := by linarith
  have hpos : (0 : ℝ) < (1 + r₁) ^ (k + 1) := by positivity
  have hlt : (1 + r₁) ^ (k + 1) < (1 + r₂) ^ (k + 1) :=
    pow_lt_pow_left₀ (by linarith) hq.le (Nat.succ_ne_zero k)
  exact (inv_lt_inv₀ (hpos.trans hlt) hpos).mpr hlt

/-- **金利に対する単調増加性（月次返済額）**: 元本・回数が同じなら、金利が高いほど返済額は真に大きい。 -/
theorem payment_strictMono_rate (hP : 0 < P) (hn : 0 < n) (h₁ : 0 < r₁) (h : r₁ < r₂) :
    payment P r₁ n < payment P r₂ n := by
  rw [payment_eq_div_annuity P h₁ hn, payment_eq_div_annuity P (h₁.trans h) hn]
  exact div_lt_div_of_pos_left hP (annuity_pos (h₁.trans h) hn) (annuity_strictAnti hn h₁ h)

theorem totalPayment_eq (P r : ℝ) (n : ℕ) : totalPayment P r n = n * payment P r n := by
  simp [totalPayment]

/-- **金利に対する単調増加性（総支払額）**。 -/
theorem totalPayment_strictMono_rate (hP : 0 < P) (hn : 0 < n) (h₁ : 0 < r₁) (h : r₁ < r₂) :
    totalPayment P r₁ n < totalPayment P r₂ n := by
  rw [totalPayment_eq, totalPayment_eq]
  exact mul_lt_mul_of_pos_left (payment_strictMono_rate hP hn h₁ h) (by exact_mod_cast hn)

/-- 返済額は初月の利息より真に大きい（だから元本が減る）。 -/
theorem interest_lt_payment (hP : 0 < P) (hr : 0 < r) (hn : 0 < n) : r * P < payment P r n := by
  have h2 := pow_rate_sub_one_pos hr hn
  rw [payment, lt_div_iff₀ h2]
  nlinarith [mul_pos hP hr]

/-- `(1+r)^m − 1 = r · ∑_{i<m} (1+r)^i`。 -/
theorem pow_sub_one_eq_mul_geom (r : ℝ) (m : ℕ) :
    (1 + r) ^ m - 1 = r * ∑ i ∈ range m, (1 + r) ^ i := by
  have h := mul_geom_sum (1 + r) m
  rw [add_sub_cancel_left] at h
  exact h.symm

/-- 等比級数の比 `s_k(q)/s_n(q)`（`k ≤ n`）は `q` について単調減少、の交差積形。 -/
theorem geom_ratio_le {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) {k n : ℕ} (hkn : k ≤ n) :
    (∑ i ∈ range k, y ^ i) * (∑ i ∈ range n, x ^ i)
      ≤ (∑ i ∈ range k, x ^ i) * (∑ i ∈ range n, y ^ i) := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hkn
  have hy : 0 ≤ y := hx.trans hxy
  have split : ∀ z : ℝ, ∑ i ∈ range (k + m), z ^ i
      = ∑ i ∈ range k, z ^ i + z ^ k * ∑ i ∈ range m, z ^ i := by
    intro z
    rw [sum_range_add, mul_sum]
    simp [pow_add]
  have h1 : (∑ i ∈ range k, y ^ i) * x ^ k ≤ (∑ i ∈ range k, x ^ i) * y ^ k := by
    rw [sum_mul, sum_mul]
    apply sum_le_sum
    intro i hi
    obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le (mem_range.mp hi).le
    have hd : x ^ d ≤ y ^ d := pow_le_pow_left₀ hx hxy d
    calc y ^ i * x ^ (i + d) = (y ^ i * x ^ i) * x ^ d := by ring
      _ ≤ (y ^ i * x ^ i) * y ^ d := mul_le_mul_of_nonneg_left hd (by positivity)
      _ = x ^ i * y ^ (i + d) := by ring
  have h2 : ∑ i ∈ range m, x ^ i ≤ ∑ i ∈ range m, y ^ i :=
    sum_le_sum fun i _ => pow_le_pow_left₀ hx hxy i
  have h3 : 0 ≤ ∑ i ∈ range m, x ^ i := sum_nonneg fun i _ => pow_nonneg hx i
  have h4 : 0 ≤ (∑ i ∈ range k, x ^ i) * y ^ k :=
    mul_nonneg (sum_nonneg fun i _ => pow_nonneg hx i) (pow_nonneg hy k)
  have h5 := mul_le_mul h1 h2 h3 h4
  rw [split x, split y]
  nlinarith [h5]

/-- 残債の等比級数表示: `B_k = P·(1 − s_k/s_n)`、`s_m = ∑_{i<m} (1+r)^i`。 -/
theorem balance_eq_geom (P : ℝ) (hr : 0 < r) (hn : 0 < n) (k : ℕ) :
    balance P r n k
      = P * (1 - (∑ i ∈ range k, (1 + r) ^ i) / (∑ i ∈ range n, (1 + r) ^ i)) := by
  have hr' : r ≠ 0 := hr.ne'
  have hq : (0 : ℝ) < 1 + r := by linarith
  have hS : (∑ i ∈ range n, (1 + r) ^ i) ≠ 0 :=
    (sum_pos (fun i _ => pow_pos hq i) (nonempty_range_iff.mpr hn.ne')).ne'
  rw [balance_eq P hr hn,
    show (1 + r) ^ n - (1 + r) ^ k = ((1 + r) ^ n - 1) - ((1 + r) ^ k - 1) by ring,
    pow_sub_one_eq_mul_geom r n, pow_sub_one_eq_mul_geom r k]
  field_simp

/-- **金利が高いほど残債は減りにくい**: 同じ元本・回数なら、各時点の残債は金利について単調増加。 -/
theorem balance_mono_rate (hP : 0 ≤ P) (hn : 0 < n) (hk : k ≤ n) (h₁ : 0 < r₁) (h : r₁ ≤ r₂) :
    balance P r₁ n k ≤ balance P r₂ n k := by
  have h₂ : 0 < r₂ := h₁.trans_le h
  have hS : ∀ {r : ℝ}, 0 < r → 0 < ∑ i ∈ range n, (1 + r) ^ i := fun {r} hr =>
    sum_pos (fun i _ => pow_pos (by linarith) i) (nonempty_range_iff.mpr hn.ne')
  rw [balance_eq_geom P h₁ hn, balance_eq_geom P h₂ hn]
  have hratio : (∑ i ∈ range k, (1 + r₂) ^ i) / (∑ i ∈ range n, (1 + r₂) ^ i)
      ≤ (∑ i ∈ range k, (1 + r₁) ^ i) / (∑ i ∈ range n, (1 + r₁) ^ i) := by
    rw [div_le_div_iff₀ (hS h₂) (hS h₁)]
    exact geom_ratio_le (by linarith) (by linarith) hk
  exact mul_le_mul_of_nonneg_left (by linarith) hP

/-- `k` か月目までの支払利息累計 `I_k = ∑_{j<k} r·B_j`。 -/
noncomputable def interestPaid (P r : ℝ) (n k : ℕ) : ℝ :=
  ∑ j ∈ range k, r * balance P r n j

theorem interestPaid_succ (P r : ℝ) (n k : ℕ) :
    interestPaid P r n (k + 1) = interestPaid P r n k + r * balance P r n k := by
  simp [interestPaid, sum_range_succ]

/-- 利息累計 = 返済額累計 − 元本の減少分。 -/
theorem interestPaid_eq (P r : ℝ) (n k : ℕ) :
    interestPaid P r n k = k * payment P r n - (P - balance P r n k) := by
  induction k with
  | zero => simp [interestPaid]
  | succ k ih =>
    rw [interestPaid_succ, ih, balance_succ]
    push_cast
    ring

/-- 満期までの総利息 = 総支払額 − 元本。 -/
theorem interestPaid_full (P : ℝ) (hr : 0 < r) (hn : 0 < n) :
    interestPaid P r n n = totalPayment P r n - P := by
  rw [interestPaid_eq, balance_final P hr hn, totalPayment_eq]
  ring

/-! ## §2 「表面金利が一番安いのにトータルで逆転する」境界定理 -/

/-- 借入時に諸費用 `F` を払い、`k` か月後に売却・一括繰上返済したときの
「元本以外に払った総コスト」= 諸費用 + それまでの利息。 -/
noncomputable def exitCost (F P r : ℝ) (n k : ℕ) : ℝ :=
  F + interestPaid P r n k

/-- 上の定義はキャッシュフロー（諸費用 + 返済額累計 + 一括返済額 − 借入額）と一致する。 -/
theorem exitCost_eq_cashflow (F P r : ℝ) (n k : ℕ) :
    exitCost F P r n k = F + k * payment P r n + balance P r n k - P := by
  rw [exitCost, interestPaid_eq]
  ring

@[simp] theorem exitCost_zero (F P r : ℝ) (n : ℕ) : exitCost F P r n 0 = F := by
  simp [exitCost, interestPaid]

/-! ### 借入額に対する斉次性（コストは借入額に比例する） -/

theorem payment_smul (c P r : ℝ) (n : ℕ) : payment (c * P) r n = c * payment P r n := by
  unfold payment
  ring

theorem balance_smul (c P r : ℝ) (n k : ℕ) :
    balance (c * P) r n k = c * balance P r n k := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [balance_succ, balance_succ, ih, payment_smul]
    ring

theorem interestPaid_smul (c P r : ℝ) (n k : ℕ) :
    interestPaid (c * P) r n k = c * interestPaid P r n k := by
  unfold interestPaid
  rw [mul_sum]
  apply sum_congr rfl
  intro j _
  rw [balance_smul]
  ring

/-- 諸費用も借入額に比例するなら、総コスト全体が借入額に比例する。
よって「借入額 × 料率」型どうしの逆転境界月は借入額に依らない。 -/
theorem exitCost_smul (c F P r : ℝ) (n k : ℕ) :
    exitCost (c * F) (c * P) r n k = c * exitCost F P r n k := by
  unfold exitCost
  rw [interestPaid_smul]
  ring

/-- 各月の利息は金利について狭義単調増加（金利が高いと残債も多く残るので二重に効く）。 -/
theorem monthly_interest_lt (hP : 0 < P) (hk : k < n) (h₁ : 0 < r₁) (h : r₁ < r₂) :
    r₁ * balance P r₁ n k < r₂ * balance P r₂ n k := by
  have hn : 0 < n := by omega
  have hB := balance_pos hP h₁ hk
  have hmono := balance_mono_rate hP.le hn hk.le h₁ h.le
  calc r₁ * balance P r₁ n k < r₂ * balance P r₁ n k := mul_lt_mul_of_pos_right h hB
    _ ≤ r₂ * balance P r₂ n k := mul_le_mul_of_nonneg_left hmono (h₁.trans h).le

/-- コスト差 `Δ(k) = (高金利・低諸費用プランのコスト) − (低金利・高諸費用プランのコスト)`。
正なら低金利プランの勝ち。 -/
noncomputable def costGap (F₁ F₂ P r₁ r₂ : ℝ) (n k : ℕ) : ℝ :=
  exitCost F₂ P r₂ n k - exitCost F₁ P r₁ n k

theorem costGap_succ_gt {F₁ F₂ : ℝ} (hP : 0 < P) (hk : k < n) (h₁ : 0 < r₁) (h : r₁ < r₂) :
    costGap F₁ F₂ P r₁ r₂ n k < costGap F₁ F₂ P r₁ r₂ n (k + 1) := by
  unfold costGap exitCost
  rw [interestPaid_succ, interestPaid_succ]
  linarith [monthly_interest_lt hP hk h₁ h]

/-- コスト差は満期まで **狭義単調増加**: 長く持つほど低金利プランが有利になる。 -/
theorem costGap_strictMono {F₁ F₂ : ℝ} (hP : 0 < P) (h₁ : 0 < r₁) (h : r₁ < r₂)
    {j k : ℕ} (hjk : j < k) (hk : k ≤ n) :
    costGap F₁ F₂ P r₁ r₂ n j < costGap F₁ F₂ P r₁ r₂ n k := by
  induction k with
  | zero => omega
  | succ k ih =>
    have hstep := costGap_succ_gt (F₁ := F₁) (F₂ := F₂) hP (show k < n by omega) h₁ h
    rcases Nat.lt_succ_iff_lt_or_eq.mp hjk with hlt | rfl
    · exact (ih hlt (by omega)).trans hstep
    · exact hstep

/-- **逆転境界定理（一般形）**
金利 `r₁ < r₂`、諸費用 `F₁, F₂` の2プランについて、ある境界月 `k*` が存在して、
満期までのどの売却・完済月 `k` でも

  「低金利プラン(r₁, F₁) の総コスト < 高金利プラン(r₂, F₂) の総コスト」 ⇔ `k* ≤ k`

が成り立つ（`k* = n+1` は「満期まで一度も逆転しない」を表す）。
つまり勝敗は高々1回しか入れ替わらず、その境界は一意に定まる。 -/
theorem reversal_boundary (hP : 0 < P) (h₁ : 0 < r₁) (h : r₁ < r₂) (F₁ F₂ : ℝ) (n : ℕ) :
    ∃ kstar : ℕ, ∀ k ≤ n,
      (exitCost F₁ P r₁ n k < exitCost F₂ P r₂ n k ↔ kstar ≤ k) := by
  classical
  by_cases hex : ∃ k, k ≤ n ∧ 0 < costGap F₁ F₂ P r₁ r₂ n k
  · refine ⟨Nat.find hex, fun k hk => ⟨fun hlt => ?_, fun hle => ?_⟩⟩
    · exact Nat.find_min' hex ⟨hk, sub_pos.mpr hlt⟩
    · have hspec := Nat.find_spec hex
      have hmono : costGap F₁ F₂ P r₁ r₂ n (Nat.find hex) ≤ costGap F₁ F₂ P r₁ r₂ n k := by
        rcases hle.eq_or_lt with heq | hlt
        · rw [heq]
        · exact (costGap_strictMono hP h₁ h hlt hk).le
      exact sub_pos.mp (lt_of_lt_of_le hspec.2 hmono)
  · refine ⟨n + 1, fun k hk => ⟨fun hlt => ?_, fun hle => ?_⟩⟩
    · exact absurd ⟨k, hk, sub_pos.mpr hlt⟩ hex
    · omega

/-- 諸費用が高い側（`F₂ < F₁`）は、借りた直後（`k = 0`）には必ず負けている。
したがって境界月は `k* ≥ 1`: **表面金利が低くても、早く売ると必ず逆転する期間がある**。 -/
theorem reversal_boundary_pos (hP : 0 < P) (h₁ : 0 < r₁) (h : r₁ < r₂) {F₁ F₂ : ℝ}
    (hF : F₂ < F₁) (n : ℕ) :
    ∃ kstar : ℕ, 0 < kstar ∧ ∀ k ≤ n,
      (exitCost F₁ P r₁ n k < exitCost F₂ P r₂ n k ↔ kstar ≤ k) := by
  obtain ⟨kstar, hk⟩ := reversal_boundary hP h₁ h F₁ F₂ n
  refine ⟨kstar, ?_, hk⟩
  by_contra hzero
  have h0 : kstar = 0 := by omega
  have := (hk 0 (Nat.zero_le n)).mpr (by omega)
  simp at this
  linarith

/-- **境界月の特定**: ある月 `k₀` では低金利プランがまだ安くなく、翌月 `k₁ = k₀+1` には安いことを
確かめれば、逆転境界はちょうど `k₁` か月目である（実在銀行の数値検証に使う）。 -/
theorem reversal_boundary_exact (hP : 0 < P) (h₁ : 0 < r₁) (h : r₁ < r₂) {F₁ F₂ : ℝ}
    {k₀ k₁ : ℕ} (hk : k₁ = k₀ + 1) (hk₁ : k₁ ≤ n)
    (hlo : exitCost F₂ P r₂ n k₀ ≤ exitCost F₁ P r₁ n k₀)
    (hhi : exitCost F₁ P r₁ n k₁ < exitCost F₂ P r₂ n k₁) :
    ∀ k ≤ n, (exitCost F₁ P r₁ n k < exitCost F₂ P r₂ n k ↔ k₁ ≤ k) := by
  subst hk
  have hlo' : costGap F₁ F₂ P r₁ r₂ n k₀ ≤ 0 := sub_nonpos.mpr hlo
  have hhi' : 0 < costGap F₁ F₂ P r₁ r₂ n (k₀ + 1) := sub_pos.mpr hhi
  intro k hk
  constructor
  · intro hlt
    by_contra hcon
    have hgap : 0 < costGap F₁ F₂ P r₁ r₂ n k := sub_pos.mpr hlt
    have hle : costGap F₁ F₂ P r₁ r₂ n k ≤ costGap F₁ F₂ P r₁ r₂ n k₀ := by
      rcases (show k ≤ k₀ by omega).eq_or_lt with heq | hlt'
      · rw [heq]
      · exact (costGap_strictMono hP h₁ h hlt' (by omega)).le
    linarith
  · intro hle
    have hmono : costGap F₁ F₂ P r₁ r₂ n (k₀ + 1) ≤ costGap F₁ F₂ P r₁ r₂ n k := by
      rcases hle.eq_or_lt with heq | hlt'
      · rw [heq]
      · exact (costGap_strictMono hP h₁ h hlt' hk).le
    exact sub_pos.mp (lt_of_lt_of_le hhi' hmono)

/-- 「借入額 × 料率」の諸費用は 1 円あたりのコストに帰着できる。 -/
theorem exitCost_unit (φ P r : ℝ) (n k : ℕ) :
    exitCost (φ * P) P r n k = P * exitCost φ 1 r n k := by
  rw [← exitCost_smul, mul_one, mul_comm]

/-- 1 円あたりで成り立つ大小は、任意の借入額 `P > 0` でそのまま成り立つ（狭義）。 -/
theorem exitCost_unit_lt {φ₁ φ₂ : ℝ} {j : ℕ} (hP : 0 < P)
    (h : exitCost φ₁ 1 r₁ n j < exitCost φ₂ 1 r₂ n j) :
    exitCost (φ₁ * P) P r₁ n j < exitCost (φ₂ * P) P r₂ n j := by
  rw [exitCost_unit, exitCost_unit]
  exact mul_lt_mul_of_pos_left h hP

/-- 1 円あたりで成り立つ大小は、任意の借入額 `P ≥ 0` でそのまま成り立つ（広義）。 -/
theorem exitCost_unit_le {φ₁ φ₂ : ℝ} {j : ℕ} (hP : 0 ≤ P)
    (h : exitCost φ₁ 1 r₁ n j ≤ exitCost φ₂ 1 r₂ n j) :
    exitCost (φ₁ * P) P r₁ n j ≤ exitCost (φ₂ * P) P r₂ n j := by
  rw [exitCost_unit, exitCost_unit]
  exact mul_le_mul_of_nonneg_left h hP

/-- 売却・完済月 `k` での総コストの閉形式（数値評価用）。 -/
theorem exitCost_closed (F P : ℝ) (hr : 0 < r) (hn : 0 < n) (k : ℕ) :
    exitCost F P r n k
      = F + k * (P * r * (1 + r) ^ n / ((1 + r) ^ n - 1))
          + P * ((1 + r) ^ n - (1 + r) ^ k) / ((1 + r) ^ n - 1) - P := by
  rw [exitCost_eq_cashflow, balance_eq P hr hn, payment]

/-- 満期までに逆転が起きる（低金利プランがどこかで勝つ）ための必要十分条件:
諸費用の差 < 満期までの返済額の差の合計。 -/
theorem reversal_occurs_iff (hP : 0 < P) (hn : 0 < n) (h₁ : 0 < r₁) (h : r₁ < r₂) (F₁ F₂ : ℝ) :
    (∃ k ≤ n, exitCost F₁ P r₁ n k < exitCost F₂ P r₂ n k)
      ↔ F₁ - F₂ < n * (payment P r₂ n - payment P r₁ n) := by
  have hfull : costGap F₁ F₂ P r₁ r₂ n n
      = F₂ - F₁ + n * (payment P r₂ n - payment P r₁ n) := by
    unfold costGap exitCost
    rw [interestPaid_full P h₁ hn, interestPaid_full P (h₁.trans h) hn,
      totalPayment_eq, totalPayment_eq]
    ring
  constructor
  · rintro ⟨k, hk, hlt⟩
    have hgap : 0 < costGap F₁ F₂ P r₁ r₂ n k := sub_pos.mpr hlt
    have hle : costGap F₁ F₂ P r₁ r₂ n k ≤ costGap F₁ F₂ P r₁ r₂ n n := by
      rcases hk.eq_or_lt with heq | hlt'
      · rw [heq]
      · exact (costGap_strictMono hP h₁ h hlt' le_rfl).le
    linarith
  · intro hlt
    refine ⟨n, le_rfl, sub_pos.mp ?_⟩
    have : 0 < costGap F₁ F₂ P r₁ r₂ n n := by rw [hfull]; linarith
    exact this

/-- **事務手数料型**: 借入額 × `φ`（例 2.2%）を前払い、金利 `r`。 -/
noncomputable def feeTypeCost (φ P r : ℝ) (n k : ℕ) : ℝ :=
  exitCost (φ * P) P r n k

/-- **金利上乗せ型**: 前払いなし、金利 `r + δ`（例 年0.2% ⇒ `δ = 0.002/12`）。 -/
noncomputable def addonTypeCost (δ P r : ℝ) (n k : ℕ) : ℝ :=
  exitCost 0 P (r + δ) n k

/-- **保証料一括型**: 借入額 × `γ` を前払いし、`k` か月後の完済時にその `ρ k` 割が返戻される。
`ρ` は保証会社所定の返戻率（`0 ≤ ρ k ≤ 1`）で、モデルの外から与える。 -/
noncomputable def guaranteeTypeCost (γ : ℝ) (ρ : ℕ → ℝ) (P r : ℝ) (n k : ℕ) : ℝ :=
  exitCost (γ * P * (1 - ρ k)) P r n k

/-- **手数料型 vs 金利上乗せ型の逆転境界**
同じ基準金利 `r` に対し、手数料型（`φ·P` 前払い）と金利上乗せ型（`+δ`）を比べると、
境界月 `k* ≥ 1` が一意に存在し、`k < k*` で売却・完済すると手数料型は負け、
`k ≥ k*` なら手数料型の勝ちになる。 -/
theorem fee_vs_addon_boundary {φ δ : ℝ} (hP : 0 < P) (hr : 0 < r) (hφ : 0 < φ) (hδ : 0 < δ)
    (n : ℕ) :
    ∃ kstar : ℕ, 0 < kstar ∧ ∀ k ≤ n,
      (feeTypeCost φ P r n k < addonTypeCost δ P r n k ↔ kstar ≤ k) :=
  reversal_boundary_pos hP hr (by linarith) (mul_pos hφ hP) n

/-- 金利上乗せで余分に払う利息の **下界**: `δ × (低金利側の残債の累計)` 以上。
（上乗せは残債の減りも遅くするので、単純計算 `δ × 残債累計` より必ず高くつく。） -/
theorem addon_extra_interest_ge {δ : ℝ} (hP : 0 ≤ P) (hn : 0 < n) (hr : 0 < r) (hδ : 0 ≤ δ)
    (hk : k ≤ n) :
    δ * ∑ j ∈ range k, balance P r n j
      ≤ interestPaid P (r + δ) n k - interestPaid P r n k := by
  unfold interestPaid
  rw [mul_sum, ← sum_sub_distrib]
  apply sum_le_sum
  intro j hj
  have hjn : j ≤ n := (mem_range.mp hj).le.trans hk
  have hmono := balance_mono_rate hP hn hjn hr (by linarith : r ≤ r + δ)
  have hmul := mul_le_mul_of_nonneg_left hmono (by linarith : 0 ≤ r + δ)
  linarith

/-- 金利上乗せで余分に払う利息の **上界**: `δ·P·k + r × (元本返済額の累計)` 以下。 -/
theorem addon_extra_interest_le {δ : ℝ} (hP : 0 ≤ P) (hn : 0 < n) (hr : 0 < r) (hδ : 0 ≤ δ)
    (k : ℕ) :
    interestPaid P (r + δ) n k - interestPaid P r n k
      ≤ δ * P * k + r * ∑ j ∈ range k, (P - balance P r n j) := by
  have hrw : δ * P * k + r * ∑ j ∈ range k, (P - balance P r n j)
      = ∑ j ∈ range k, (δ * P + r * (P - balance P r n j)) := by
    rw [sum_add_distrib, mul_sum]
    simp only [sum_const, card_range, nsmul_eq_mul]
    ring
  rw [hrw]
  unfold interestPaid
  rw [← sum_sub_distrib]
  apply sum_le_sum
  intro j _
  have hle := balance_le_principal hP (by linarith : 0 < r + δ) hn j
  have hmul := mul_le_mul_of_nonneg_left hle (by linarith : 0 ≤ r + δ)
  linarith

/-- **手数料型が勝つ十分条件**（逆転境界の上からの評価）:
`φ·P < δ × (残債の累計)` となる月まで持てば、手数料型が確実に安い。 -/
theorem fee_wins_of_cum_balance {φ δ : ℝ} (hP : 0 ≤ P) (hn : 0 < n) (hr : 0 < r) (hδ : 0 ≤ δ)
    (hk : k ≤ n) (h : φ * P < δ * ∑ j ∈ range k, balance P r n j) :
    feeTypeCost φ P r n k < addonTypeCost δ P r n k := by
  have := addon_extra_interest_ge hP hn hr hδ hk
  unfold feeTypeCost addonTypeCost exitCost
  linarith

/-- **手数料型が負ける十分条件**（逆転境界の下からの評価）:
`δ·P·k + r × (元本返済額の累計) ≤ φ·P` の間に売却・完済すると、金利上乗せ型のほうが安い。 -/
theorem fee_loses_of_short {φ δ : ℝ} (hP : 0 ≤ P) (hn : 0 < n) (hr : 0 < r) (hδ : 0 ≤ δ)
    (h : δ * P * k + r * ∑ j ∈ range k, (P - balance P r n j) ≤ φ * P) :
    addonTypeCost δ P r n k ≤ feeTypeCost φ P r n k := by
  have := addon_extra_interest_le hP hn hr hδ k
  unfold feeTypeCost addonTypeCost exitCost
  linarith

/-- 保証料一括型のコストは「返戻なし」の場合を上限とする。 -/
theorem guaranteeTypeCost_le_noRefund {γ : ℝ} {ρ : ℕ → ℝ} (hγ : 0 ≤ γ) (hP : 0 ≤ P)
    (hρ : 0 ≤ ρ k) :
    guaranteeTypeCost γ ρ P r n k ≤ exitCost (γ * P) P r n k := by
  unfold guaranteeTypeCost exitCost
  nlinarith [mul_nonneg (mul_nonneg hγ hP) hρ]

/-- **保証料一括型 vs 金利上乗せ型**（同じ基準金利）:
実質負担した保証料 `γ·P·(1−ρ_k)` が `δ × 残債累計` を下回れば、一括型のほうが安い。 -/
theorem guarantee_wins_of_cum_balance {γ δ : ℝ} {ρ : ℕ → ℝ} (hP : 0 ≤ P) (hn : 0 < n)
    (hr : 0 < r) (hδ : 0 ≤ δ) (hk : k ≤ n)
    (h : γ * P * (1 - ρ k) < δ * ∑ j ∈ range k, balance P r n j) :
    guaranteeTypeCost γ ρ P r n k < addonTypeCost δ P r n k := by
  have := addon_extra_interest_ge hP hn hr hδ hk
  unfold guaranteeTypeCost addonTypeCost exitCost
  linarith

/-- **3方式の満期比較**: 満期（`k = n`、返戻なし）では、
各方式のコストは「前払い費用 + 総支払額 − 元本」で完全に決まる。 -/
theorem three_way_at_maturity {φ γ δ : ℝ} {ρ : ℕ → ℝ} (hr : 0 < r) (hδ : 0 ≤ δ) (hn : 0 < n)
    (hρ : ρ n = 0) (r_f : ℝ) (hrf : 0 < r_f) :
    feeTypeCost φ P r_f n n = φ * P + totalPayment P r_f n - P
      ∧ guaranteeTypeCost γ ρ P r n n = γ * P + totalPayment P r n - P
      ∧ addonTypeCost δ P r n n = totalPayment P (r + δ) n - P := by
  refine ⟨?_, ?_, ?_⟩
  · unfold feeTypeCost exitCost
    rw [interestPaid_full P hrf hn]
    ring
  · unfold guaranteeTypeCost exitCost
    rw [interestPaid_full P hr hn, hρ]
    ring
  · unfold addonTypeCost exitCost
    rw [interestPaid_full P (by linarith : 0 < r + δ) hn]
    ring

/-! ## §3 住宅ローン控除（年末残高 × 0.7% ・ 13年）と「逆ザヤ消滅金利」 -/

/-- 住宅ローン控除の年間控除額。
`c`: 控除率（0.7% なら `0.007`）、`L`: 借入限度額、`T`: その年に控除しきれる税額の上限、
`income ≤ incomeCap`: 所得要件。控除額 = `min(c × min(年末残高, L), T)`、所得要件を外れると 0。 -/
noncomputable def taxCredit (c L T income incomeCap B : ℝ) : ℝ :=
  if income ≤ incomeCap then min (c * min B L) T else 0

/-- 第 `y` 年（0 始まり）の 12 か月間に支払う利息。 -/
noncomputable def yearInterest (P r : ℝ) (n y : ℕ) : ℝ :=
  ∑ j ∈ range 12, r * balance P r n (12 * y + j)

/-- 第 `y` 年の年末残高。 -/
noncomputable def yearEndBalance (P r : ℝ) (n y : ℕ) : ℝ :=
  balance P r n (12 * (y + 1))

/-- **逆ザヤ**（実質マイナス金利）: その年の控除額が、その年に払った利息を上回る状態。 -/
def NegativeCarry (c L T income incomeCap P r : ℝ) (n y : ℕ) : Prop :=
  yearInterest P r n y < taxCredit c L T income incomeCap (yearEndBalance P r n y)

variable {c L T income incomeCap B : ℝ} {y : ℕ}

theorem taxCredit_le_rate_mul (hc : 0 ≤ c) (hB : 0 ≤ B) :
    taxCredit c L T income incomeCap B ≤ c * B := by
  unfold taxCredit
  split_ifs
  · exact (min_le_left _ _).trans (mul_le_mul_of_nonneg_left (min_le_left _ _) hc)
  · exact mul_nonneg hc hB

theorem taxCredit_le_cap (hc : 0 ≤ c) (hL : 0 ≤ L) :
    taxCredit c L T income incomeCap B ≤ c * L := by
  unfold taxCredit
  split_ifs
  · exact (min_le_left _ _).trans (mul_le_mul_of_nonneg_left (min_le_right _ _) hc)
  · exact mul_nonneg hc hL

theorem taxCredit_le_tax (hT : 0 ≤ T) : taxCredit c L T income incomeCap B ≤ T := by
  unfold taxCredit
  split_ifs
  · exact min_le_right _ _
  · exact hT

theorem taxCredit_of_income_gt (h : incomeCap < income) :
    taxCredit c L T income incomeCap B = 0 := by
  simp [taxCredit, not_le.mpr h]

theorem taxCredit_of_income_le (h : income ≤ incomeCap) :
    taxCredit c L T income incomeCap B = min (c * min B L) T := by
  simp [taxCredit, h]

/-- 年間利息は「年利 `12r` × 年末残高」以上（残債は年内で減っていくため）。 -/
theorem yearInterest_ge (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n) (y : ℕ) :
    12 * r * yearEndBalance P r n y ≤ yearInterest P r n y := by
  unfold yearInterest yearEndBalance
  have hconst : (12 : ℝ) * r * balance P r n (12 * (y + 1))
      = ∑ _j ∈ range 12, r * balance P r n (12 * (y + 1)) := by
    simp only [sum_const, card_range, nsmul_eq_mul]
    push_cast
    ring
  rw [hconst]
  apply sum_le_sum
  intro j hj
  have hj' : j < 12 := mem_range.mp hj
  exact mul_le_mul_of_nonneg_left (balance_anti hP hr hn (by omega)) hr.le

/-- 年間利息は「年利 `12r` × 年初残高」以下。 -/
theorem yearInterest_le (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n) (y : ℕ) :
    yearInterest P r n y ≤ 12 * r * balance P r n (12 * y) := by
  unfold yearInterest
  have hconst : (12 : ℝ) * r * balance P r n (12 * y)
      = ∑ _j ∈ range 12, r * balance P r n (12 * y) := by
    simp only [sum_const, card_range, nsmul_eq_mul]
    push_cast
    ring
  rw [hconst]
  apply sum_le_sum
  intro j _
  exact mul_le_mul_of_nonneg_left (balance_anti hP hr hn (by omega)) hr.le

/-- 年ごとの利息の和は利息累計に一致する。 -/
theorem sum_yearInterest (P r : ℝ) (n N : ℕ) :
    ∑ y ∈ range N, yearInterest P r n y = interestPaid P r n (12 * N) := by
  induction N with
  | zero => simp [interestPaid]
  | succ N ih =>
    rw [sum_range_succ, ih, yearInterest, interestPaid, interestPaid,
      show 12 * (N + 1) = 12 * N + 12 by ring, sum_range_add]

/-- **逆ザヤ消滅金利**
年利 `12r` が控除率 `c` 以上（0.7% 控除なら年利 0.7% 以上）なら、借入限度額・税額・所得に
かかわらず、どの年も「控除 ≤ 利息」であり逆ザヤは起きない。 -/
theorem no_negativeCarry_of_rate_ge (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n) (hc : 0 ≤ c)
    (hy : 12 * (y + 1) ≤ n) (hrate : c ≤ 12 * r) :
    ¬ NegativeCarry c L T income incomeCap P r n y := by
  unfold NegativeCarry
  intro hneg
  have hB : 0 ≤ yearEndBalance P r n y := balance_nonneg hP hr hn hy
  have h1 := taxCredit_le_rate_mul (L := L) (T := T) (income := income)
    (incomeCap := incomeCap) hc hB
  have h2 := yearInterest_ge hP hr hn y
  have h3 : c * yearEndBalance P r n y ≤ 12 * r * yearEndBalance P r n y :=
    mul_le_mul_of_nonneg_right hrate hB
  linarith

/-- 逆ザヤが成立するなら年利は控除率未満（**金利の上限**）。 -/
theorem NegativeCarry.rate_lt (h : NegativeCarry c L T income incomeCap P r n y)
    (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n) (hc : 0 ≤ c) (hy : 12 * (y + 1) ≤ n) :
    12 * r < c := by
  by_contra hcon
  exact no_negativeCarry_of_rate_ge hP hr hn hc hy (not_lt.mp hcon) h

/-- **借入限度額による消滅条件**: 逆ザヤが成立するなら `12r × 年末残高 < c × L`。
残高が限度額を大きく超える（`年末残高 ≥ c·L/(12r)`）と逆ザヤは消える。 -/
theorem NegativeCarry.cap_bound (h : NegativeCarry c L T income incomeCap P r n y)
    (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n) (hc : 0 ≤ c) (hL : 0 ≤ L) :
    12 * r * yearEndBalance P r n y < c * L := by
  unfold NegativeCarry at h
  have h1 := taxCredit_le_cap (T := T) (income := income) (incomeCap := incomeCap)
    (B := yearEndBalance P r n y) hc hL
  have h2 := yearInterest_ge hP hr hn y
  linarith

/-- **税額による消滅条件**: 逆ザヤが成立するなら、その年の利息は控除可能税額 `T` 未満。 -/
theorem NegativeCarry.tax_bound (h : NegativeCarry c L T income incomeCap P r n y)
    (hT : 0 ≤ T) : yearInterest P r n y < T := by
  unfold NegativeCarry at h
  have h1 := taxCredit_le_tax (c := c) (L := L) (income := income) (incomeCap := incomeCap)
    (B := yearEndBalance P r n y) hT
  linarith

/-- **所得上限による消滅条件**: 所得が上限を超えると控除は 0 になり、逆ザヤは成立しない。 -/
theorem no_negativeCarry_of_income_gt (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n)
    (hy : 12 * (y + 1) ≤ n) (hinc : incomeCap < income) :
    ¬ NegativeCarry c L T income incomeCap P r n y := by
  unfold NegativeCarry
  intro hneg
  rw [taxCredit_of_income_gt hinc] at hneg
  have hB : 0 ≤ yearEndBalance P r n y := balance_nonneg hP hr hn hy
  have h2 := yearInterest_ge hP hr hn y
  nlinarith [mul_nonneg (mul_nonneg (by norm_num : (0 : ℝ) ≤ 12) hr.le) hB]

/-- **逆ザヤ成立の十分条件**: 所得要件を満たし、
`12r × 年初残高 < min(c × min(年末残高, L), T)` なら、その年は控除が利息を上回る。 -/
theorem negativeCarry_of (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n) (hinc : income ≤ incomeCap)
    (h : 12 * r * balance P r n (12 * y) < min (c * min (yearEndBalance P r n y) L) T) :
    NegativeCarry c L T income incomeCap P r n y := by
  unfold NegativeCarry
  rw [taxCredit_of_income_le hinc]
  exact lt_of_le_of_lt (yearInterest_le hP hr hn y) h

/-- 限度額・税額が効かない領域では、逆ザヤ ⇔ 「年間利息 < c × 年末残高」。 -/
theorem negativeCarry_iff_uncapped (hinc : income ≤ incomeCap)
    (hL : yearEndBalance P r n y ≤ L) (hT : c * yearEndBalance P r n y ≤ T) :
    NegativeCarry c L T income incomeCap P r n y
      ↔ yearInterest P r n y < c * yearEndBalance P r n y := by
  unfold NegativeCarry
  rw [taxCredit_of_income_le hinc, min_eq_left hL, min_eq_left hT]

/-- **控除期間トータルでも同じ**: 年利が控除率以上なら、`N` 年間（例 13年）の控除合計は
同じ期間に払った利息の合計を超えない。 -/
theorem cumulative_credit_le_interest (hP : 0 ≤ P) (hr : 0 < r) (hn : 0 < n) (hc : 0 ≤ c)
    (N : ℕ) (hN : 12 * N ≤ n) (hrate : c ≤ 12 * r) :
    ∑ y ∈ range N, taxCredit c L T income incomeCap (yearEndBalance P r n y)
      ≤ interestPaid P r n (12 * N) := by
  rw [← sum_yearInterest]
  apply sum_le_sum
  intro y hy
  have hy' : y < N := mem_range.mp hy
  exact not_lt.mp (no_negativeCarry_of_rate_ge hP hr hn hc (by omega) hrate)

/-- 限度額を超えている間は、残高を多少減らしても控除額は変わらない（限界控除ゼロ）。 -/
theorem taxCredit_eq_of_above_cap {B₁ B₂ : ℝ} (h₁ : L ≤ B₁) (h₂ : L ≤ B₂) :
    taxCredit c L T income incomeCap B₁ = taxCredit c L T income incomeCap B₂ := by
  unfold taxCredit
  rw [min_eq_right h₁, min_eq_right h₂]

/-- 限度額・税額が効かない領域では、残高 1 円あたり控除は `c` 円増える（限界控除 = `c`）。 -/
theorem taxCredit_sub_of_uncapped {B₁ B₂ : ℝ} (hinc : income ≤ incomeCap)
    (h₁ : B₁ ≤ L) (h₂ : B₂ ≤ L) (hT₁ : c * B₁ ≤ T) (hT₂ : c * B₂ ≤ T) :
    taxCredit c L T income incomeCap B₁ - taxCredit c L T income incomeCap B₂
      = c * (B₁ - B₂) := by
  rw [taxCredit_of_income_le hinc, taxCredit_of_income_le hinc, min_eq_left h₁,
    min_eq_left h₂, min_eq_left hT₁, min_eq_left hT₂]
  ring

/-! ## §4 繰上返済 vs 新NISA（非課税運用）の優位性定理 -/

/-- 返済額 `A` を固定したときの残債推移: `D₀ = B₀`, `D_{m+1} = D_m·(1+r) − A`。 -/
noncomputable def debt (B₀ r A : ℝ) : ℕ → ℝ
  | 0 => B₀
  | m + 1 => debt B₀ r A m * (1 + r) - A

@[simp] theorem debt_zero (B₀ r A : ℝ) : debt B₀ r A 0 = B₀ := rfl

theorem debt_succ (B₀ r A : ℝ) (m : ℕ) :
    debt B₀ r A (m + 1) = debt B₀ r A m * (1 + r) - A := rfl

/-- 元利均等の残債は `debt` の特別な場合。 -/
theorem balance_eq_debt (P r : ℝ) (n k : ℕ) :
    balance P r n k = debt P r (payment P r n) k := by
  induction k with
  | zero => rfl
  | succ k ih => rw [balance_succ, debt_succ, ih]

/-- **繰上返済の効果は複利で効く**: いま `X` 円返すと（返済額据え置きなら）
`m` か月後の残債はちょうど `X·(1+r)^m` 円少ない。 -/
theorem debt_prepay (B₀ r A X : ℝ) (m : ℕ) :
    debt (B₀ - X) r A m = debt B₀ r A m - X * (1 + r) ^ m := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [debt_succ, debt_succ, ih]
    ring

/-- 余剰資金 `X` のうち割合 `θ` を繰上返済に、残り `1−θ` を月次利回り `g`（非課税）の
運用に回したときの、`m` か月後の純資産（運用残高 − 残債）。 -/
noncomputable def netWorth (B₀ r A g X θ : ℝ) (m : ℕ) : ℝ :=
  (1 - θ) * X * (1 + g) ^ m - debt (B₀ - θ * X) r A m

variable {B₀ A g X θ : ℝ} {m : ℕ}

/-- 純資産は配分 `θ` の1次式。 -/
theorem netWorth_eq (B₀ r A g X θ : ℝ) (m : ℕ) :
    netWorth B₀ r A g X θ m
      = X * (1 + g) ^ m - debt B₀ r A m + θ * X * ((1 + r) ^ m - (1 + g) ^ m) := by
  unfold netWorth
  rw [debt_prepay]
  ring

/-- 「全額運用」と「全額繰上返済」の純資産の差は `X·((1+g)^m − (1+r)^m)`。 -/
theorem invest_minus_prepay (B₀ r A g X : ℝ) (m : ℕ) :
    netWorth B₀ r A g X 0 m - netWorth B₀ r A g X 1 m
      = X * ((1 + g) ^ m - (1 + r) ^ m) := by
  rw [netWorth_eq, netWorth_eq]
  ring

/-- **繰上返済 vs 運用の優位性定理**: 全額運用が全額繰上返済に勝つ ⇔ 運用利回り `g` > ローン金利 `r`。 -/
theorem invest_better_iff (hX : 0 < X) (hm : 0 < m) (hr : -1 < r) (hg : -1 < g) :
    netWorth B₀ r A g X 1 m < netWorth B₀ r A g X 0 m ↔ r < g := by
  have hkey := invest_minus_prepay B₀ r A g X m
  have hpow : (1 + r) ^ m < (1 + g) ^ m ↔ 1 + r < 1 + g :=
    pow_lt_pow_iff_left₀ (by linarith) (by linarith) hm.ne'
  constructor
  · intro hlt
    have h1 : 0 < X * ((1 + g) ^ m - (1 + r) ^ m) := by linarith
    have h2 : 0 < (1 + g) ^ m - (1 + r) ^ m := (mul_pos_iff_of_pos_left hX).mp h1
    linarith [hpow.mp (by linarith)]
  · intro hlt
    have h2 : (1 + r) ^ m < (1 + g) ^ m := hpow.mpr (by linarith)
    have h1 : 0 < X * ((1 + g) ^ m - (1 + r) ^ m) := mul_pos hX (by linarith)
    linarith

/-- **最適配分（運用側）**: `r ≤ g` なら、どんな配分 `θ ≥ 0` も全額運用（`θ = 0`）を超えない。 -/
theorem optimal_allocation_invest (hX : 0 ≤ X) (hr : -1 ≤ r) (hrg : r ≤ g) (hθ : 0 ≤ θ) :
    netWorth B₀ r A g X θ m ≤ netWorth B₀ r A g X 0 m := by
  rw [netWorth_eq, netWorth_eq]
  have hpow : (1 + r) ^ m ≤ (1 + g) ^ m := pow_le_pow_left₀ (by linarith) (by linarith) m
  nlinarith [mul_nonneg (mul_nonneg hθ hX) (sub_nonneg.mpr hpow)]

/-- **最適配分（繰上返済側）**: `g ≤ r` なら、どんな配分 `θ ≤ 1` も全額繰上返済（`θ = 1`）を超えない。 -/
theorem optimal_allocation_prepay (hX : 0 ≤ X) (hg : -1 ≤ g) (hgr : g ≤ r) (hθ : θ ≤ 1) :
    netWorth B₀ r A g X θ m ≤ netWorth B₀ r A g X 1 m := by
  rw [netWorth_eq, netWorth_eq]
  have hpow : (1 + g) ^ m ≤ (1 + r) ^ m := pow_le_pow_left₀ (by linarith) (by linarith) m
  nlinarith [mul_nonneg (mul_nonneg (sub_nonneg.mpr hθ) hX) (sub_nonneg.mpr hpow)]

/-- **最適配分は端点解**: 純資産は `θ` の1次式なので、`θ ∈ [0,1]` の最適解は
「全額運用」か「全額繰上返済」のどちらか（中途半端な分散は最適にならない）。 -/
theorem optimal_allocation_corner (hX : 0 ≤ X) (hr : -1 ≤ r) (hg : -1 ≤ g)
    (hθ₀ : 0 ≤ θ) (hθ₁ : θ ≤ 1) :
    netWorth B₀ r A g X θ m
      ≤ max (netWorth B₀ r A g X 0 m) (netWorth B₀ r A g X 1 m) := by
  rcases le_total r g with hrg | hgr
  · exact le_max_of_le_left (optimal_allocation_invest hX hr hrg hθ₀)
  · exact le_max_of_le_right (optimal_allocation_prepay hX hg hgr hθ₁)

/-- 住宅ローン控除の期間中（限度額・税額が効かない領域）に、`X` 円を繰上返済せず運用した場合の、
`Y` 年後の純資産の増分（対 繰上返済）。`u = 1 + 年間運用利回り`、`v = 1 + 年間ローン金利`。

* `X·u^Y`: 運用残高
* `−X·v^Y`: 繰上返済していれば減っていたはずの残債（`debt_prepay`）
* `∑ c·(X·v^{y+1})·u^{Y−1−y}`: 残債が `X·v^{y+1}` 多いぶん毎年末に増える控除（`taxCredit_sub_of_uncapped`）
  を、受け取ってから満期まで再投資したもの -/
noncomputable def investAdvantage (c X u v : ℝ) (Y : ℕ) : ℝ :=
  X * u ^ Y - X * v ^ Y + ∑ y ∈ range Y, c * (X * v ^ (y + 1)) * u ^ (Y - 1 - y)

/-- 増分の因数分解: `X·(u − (1−c)·v)·∑ v^y·u^{Y−1−y}`。 -/
theorem investAdvantage_eq (c X u v : ℝ) (Y : ℕ) :
    investAdvantage c X u v Y
      = X * (u - (1 - c) * v) * ∑ y ∈ range Y, v ^ y * u ^ (Y - 1 - y) := by
  have hgeom := geom_sum₂_mul v u Y
  have hsum : ∑ y ∈ range Y, c * (X * v ^ (y + 1)) * u ^ (Y - 1 - y)
      = c * X * v * ∑ y ∈ range Y, v ^ y * u ^ (Y - 1 - y) := by
    rw [mul_sum]
    apply sum_congr rfl
    intro y _
    ring
  unfold investAdvantage
  rw [hsum]
  linear_combination X * hgeom

/-- **控除込みの優位性定理**: 控除期間中は、運用が繰上返済に勝つ ⇔ `(1−c)·v < u`。
保有年数 `Y` に依らない。 -/
theorem investAdvantage_pos_iff {u v : ℝ} {Y : ℕ} (hX : 0 < X) (hu : 0 < u) (hv : 0 < v)
    (hY : 0 < Y) :
    0 < investAdvantage c X u v Y ↔ (1 - c) * v < u := by
  have hS : 0 < ∑ y ∈ range Y, v ^ y * u ^ (Y - 1 - y) :=
    sum_pos (fun y _ => by positivity) (nonempty_range_iff.mpr hY.ne')
  rw [investAdvantage_eq, mul_pos_iff_of_pos_right hS, mul_pos_iff_of_pos_left hX, sub_pos]

/-- **ローンの実質金利（年率）**: 控除率 `c`、年利 `R` のとき `R_eff = (1−c)(1+R) − 1`。
控除がなければ（`c = 0`）`R_eff = R`。 -/
noncomputable def effectiveRate (c R : ℝ) : ℝ :=
  (1 - c) * (1 + R) - 1

@[simp] theorem effectiveRate_zero (R : ℝ) : effectiveRate 0 R = R := by
  simp [effectiveRate]

/-- **繰上返済 vs 新NISA**: 非課税運用利回り `G` とローン実質金利 `R_eff` の大小だけで決まる。
`G > R_eff` なら運用、`G < R_eff` なら繰上返済（`optimal_allocation_corner` より中間は最適でない）。 -/
theorem invest_beats_prepay_iff {G R : ℝ} {Y : ℕ} (hX : 0 < X) (hG : -1 < G) (hR : -1 < R)
    (hY : 0 < Y) :
    0 < investAdvantage c X (1 + G) (1 + R) Y ↔ effectiveRate c R < G := by
  rw [investAdvantage_pos_iff hX (by linarith) (by linarith) hY]
  unfold effectiveRate
  constructor <;> intro h <;> linarith

/-- 実質金利がマイナスになる条件: `R < c/(1−c)`（`c = 0.7%` なら年利 約0.7049% 未満）。 -/
theorem effectiveRate_neg_iff {R : ℝ} (hc : c < 1) :
    effectiveRate c R < 0 ↔ R < c / (1 - c) := by
  have h1 : 0 < 1 - c := by linarith
  unfold effectiveRate
  rw [lt_div_iff₀ h1]
  constructor <;> intro h <;> nlinarith

/-- **実質マイナス金利なら、利回りゼロの現金で持っていても繰上返済に勝つ。** -/
theorem cash_beats_prepay {R : ℝ} {Y : ℕ} (hX : 0 < X) (hc : c < 1) (hR : -1 < R)
    (hRc : R < c / (1 - c)) (hY : 0 < Y) :
    0 < investAdvantage c X 1 (1 + R) Y := by
  have h := (invest_beats_prepay_iff (c := c) (G := 0) hX (by norm_num) hR hY).mpr
    ((effectiveRate_neg_iff hc).mpr hRc)
  simpa using h

/-! ### 数値例（控除率 0.7%） -/

/-- 控除率 0.7% のとき、実質金利がマイナスになる年利の上限は `7/993 ≈ 0.70493%`。 -/
example : (0.007 : ℝ) / (1 - 0.007) = 7 / 993 := by norm_num

/-- 年利 0.5%・控除率 0.7% なら実質金利は `−0.2035%`。 -/
example : effectiveRate 0.007 0.005 = -0.002035 := by norm_num [effectiveRate]

/-- 年利 1.5%・控除率 0.7% なら実質金利は `+0.7895%`: これを超える非課税利回りなら運用が勝つ。 -/
example : effectiveRate 0.007 0.015 = 0.007895 := by norm_num [effectiveRate]

end Mortgage
