import CriminalFineReplacement.Basic
import CriminalFineReplacement.Generated

open CriminalFineReplacement.Generated

/-
`lake build` elaborates every theorem.
These commands record the axioms of one theorem of each kind.
`tools/verify.py` prints the axioms of every theorem.
-/

#print axioms sanction_count
#print axioms community_hours_pass_the_limit
#print axioms grave_fine_can_miss_the_band
#print axioms whole_fine_is_below_the_band
#print axioms CriminalFineReplacement.surely_below_is_below
