/-
Replacement of an unpaid fine under the Criminal Code.

Fines are non-taxable minimums. Community works are hours, correctional works
are months, imprisonment by replacement is counted in days and limited in
years. Nothing is divided: a rate of `p` minimums for one unit is kept as a
product, and limits in years are compared in days through the number of days
in a year, which stays a parameter between 365 and 366.

The classes of article 12 are repeated from the neighbouring slice on purpose;
the slices share no code.
-/

namespace CriminalFineReplacement

inductive Crime where
  | minor
  | grave
  | especiallyGrave
deriving Repr, DecidableEq, BEq

inductive Gravity where
  | misdemeanor
  | crime (c : Crime)
deriving Repr, DecidableEq, BEq

def rank : Gravity → Nat
  | .misdemeanor => 0
  | .crime .minor => 1
  | .crime .grave => 2
  | .crime .especiallyGrave => 3

/-- The numbers of article 12: fines up to which an offence is a misdemeanor, a
minor crime, a grave crime; terms up to which a crime is minor, grave. -/
structure Classes where
  fineMisdemeanor : Nat
  fineMinor : Nat
  fineGrave : Nat
  termMinor : Nat
  termGrave : Nat
deriving Repr, DecidableEq

/-- Imprisonment makes the offence a crime; the term picks the class. -/
def byTerm (c : Classes) (years : Nat) : Gravity :=
  if years ≤ c.termMinor then .crime .minor
  else if years ≤ c.termGrave then .crime .grave
  else .crime .especiallyGrave

def byFine (c : Classes) (fine : Nat) : Gravity :=
  if fine ≤ c.fineMisdemeanor then .misdemeanor
  else if fine ≤ c.fineMinor then .crime .minor
  else if fine ≤ c.fineGrave then .crime .grave
  else .crime .especiallyGrave

/-- `term = 0`: the sanction sets no imprisonment. `fineLow = none`: the fine is
written with an upper end only. -/
structure Sanction where
  line : Nat
  fineLow : Option Nat
  fineHigh : Nat
  term : Nat
deriving Repr, DecidableEq, BEq

/-- Article 12 with its part 7: where imprisonment is set, the term decides. -/
def gravity (c : Classes) (s : Sanction) : Gravity :=
  if s.term = 0 then byFine c s.fineHigh else byTerm c s.term

/-- Limits of imprisonment by replacement, in years. -/
structure Band where
  low : Nat
  high : Nat
deriving Repr, DecidableEq

/-- Days in a year: calendar facts, not numbers of the Code. They are used only as
bounds on the parameter `yearDays`. -/
def shortYear : Nat := 365
def longYear : Nat := 366

/-- At `perDay` minimums for a day, the sum `unpaid` gives fewer days than the lower
end of the band. Multiplied through by `perDay`. -/
def belowBand (perDay : Nat) (b : Band) (yearDays unpaid : Nat) : Prop :=
  unpaid < perDay * (b.low * yearDays)

/-- The sum gives more days than the upper end of the band. -/
def aboveBand (perDay : Nat) (b : Band) (yearDays unpaid : Nat) : Prop :=
  perDay * (b.high * yearDays) < unpaid

/-- Below the band even in the shortest year. -/
def surelyBelow (perDay : Nat) (b : Band) (fine : Nat) : Bool :=
  decide (fine < perDay * (b.low * shortYear))

/-- The lowest fine of the sanction is above the band even in the longest year. -/
def lowSurelyAbove (perDay : Nat) (b : Band) (s : Sanction) : Bool :=
  match s.fineLow with
  | none => false
  | some low => decide (perDay * (b.high * longYear) < low)

/-- The sanction belongs to a crime of class `k` and its fine can pass `small`. -/
def largeFor (c : Classes) (small : Nat) (k : Crime) (s : Sanction) : Bool :=
  gravity c s == .crime k && decide (small < s.fineHigh)

/-- For every year of at least 365 days: what is below the band in the shortest year
is below it. -/
theorem surely_below_is_below (perDay : Nat) (b : Band) (fine yearDays : Nat)
    (hy : shortYear ≤ yearDays) (h : surelyBelow perDay b fine = true) :
    belowBand perDay b yearDays fine := by
  have h1 : fine < perDay * (b.low * shortYear) := of_decide_eq_true h
  exact Nat.lt_of_lt_of_le h1 (Nat.mul_le_mul_left perDay (Nat.mul_le_mul_left b.low hy))

/-- For every year of at most 366 days: what is above the band in the longest year is
above it. -/
theorem surely_above_is_above (perDay : Nat) (b : Band) (fine yearDays : Nat)
    (hy : yearDays ≤ longYear) (h : perDay * (b.high * longYear) < fine) :
    aboveBand perDay b yearDays fine :=
  Nat.lt_of_le_of_lt (Nat.mul_le_mul_left perDay (Nat.mul_le_mul_left b.high hy)) h

end CriminalFineReplacement
