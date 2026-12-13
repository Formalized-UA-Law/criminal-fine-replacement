import CriminalFineReplacement.Basic

set_option maxHeartbeats 0
set_option maxRecDepth 100000

namespace CriminalFineReplacement.Generated

open CriminalFineReplacement

/- Corpus commit `736055ecb1cecf8a1a739a04ae59545ebcbd44fd`. -/

/-- Article 12, lines 558, 564, 567. -/
def classes : Classes :=
  { fineMisdemeanor := 3000, fineMinor := 10000, fineGrave := 25000,
    termMinor := 5, termGrave := 10 }

/-- Article 53 part 2, line 1275: the general limits of a fine, in minimums. -/
def fineLow : Nat := 30
def fineHigh : Nat := 50000

/-- Article 53 part 5, lines 1296 and 1299: the fine that splits the two branches. -/
def smallFine : Nat := 3000

/-- Line 1296: minimums for one hour of community works. -/
def perHour : Nat := 1

/-- Line 1296: minimums for one month of correctional works. -/
def perMonth : Nat := 20

/-- Line 1296: correctional works by replacement last at most so many years. -/
def capYears : Nat := 2

/-- Line 1299: minimums for one day of imprisonment. -/
def perDay : Nat := 8

/-- Lines 1302, 1305, 1308: the limits of imprisonment by replacement, in years. -/
def band : Crime → Band
  | .minor => { low := 1, high := 5 }
  | .grave => { low := 5, high := 10 }
  | .especiallyGrave => { low := 10, high := 12 }

/-- Article 56 part 2, line 1365: community works, in hours. -/
def communityLow : Nat := 60
def communityHigh : Nat := 240

/-- Article 57 part 1, line 1377: correctional works start at so many months. -/
def correctionalLowMonths : Nat := 6

/-- Article 57 part 3, line 1383: minimums of fine for one month of correctional works. -/
def backPerMonth : Nat := 3

/-- Every sanction of the Special Part that opens with a fine. `term = 0`: the
sanction sets no imprisonment. -/
def sanctions : List Sanction := [
  { line := 3327, fineLow := none, fineHigh := 10000, term := 5 },
  { line := 3672, fineLow := none, fineHigh := 50, term := 0 },
  { line := 3678, fineLow := some 50, fineHigh := 100, term := 0 },
  { line := 3690, fineLow := none, fineHigh := 50, term := 0 },
  { line := 3825, fineLow := some 50, fineHigh := 100, term := 0 },
  { line := 3861, fineLow := some 50, fineHigh := 100, term := 2 },
  { line := 3918, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 3924, fineLow := some 500, fineHigh := 1000, term := 3 },
  { line := 3942, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 3969, fineLow := none, fineHigh := 50, term := 0 },
  { line := 4014, fineLow := none, fineHigh := 200, term := 3 },
  { line := 4032, fineLow := none, fineHigh := 50, term := 3 },
  { line := 4092, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 4386, fineLow := none, fineHigh := 50, term := 0 },
  { line := 4392, fineLow := none, fineHigh := 1000, term := 0 },
  { line := 4542, fineLow := some 100, fineHigh := 300, term := 2 },
  { line := 4548, fineLow := some 200, fineHigh := 400, term := 2 },
  { line := 4626, fineLow := some 300, fineHigh := 500, term := 2 },
  { line := 4644, fineLow := some 100, fineHigh := 300, term := 0 },
  { line := 4650, fineLow := some 100, fineHigh := 300, term := 0 },
  { line := 4656, fineLow := some 300, fineHigh := 500, term := 0 },
  { line := 4677, fineLow := some 300, fineHigh := 400, term := 2 },
  { line := 4713, fineLow := some 200, fineHigh := 500, term := 3 },
  { line := 4719, fineLow := some 500, fineHigh := 1000, term := 5 },
  { line := 4740, fineLow := some 50, fineHigh := 100, term := 0 },
  { line := 4758, fineLow := some 50, fineHigh := 100, term := 0 },
  { line := 4797, fineLow := some 100, fineHigh := 200, term := 0 },
  { line := 4824, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 4836, fineLow := none, fineHigh := 50, term := 0 },
  { line := 4842, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 4881, fineLow := none, fineHigh := 50, term := 0 },
  { line := 4887, fineLow := none, fineHigh := 200, term := 0 },
  { line := 4893, fineLow := some 200, fineHigh := 500, term := 0 },
  { line := 4905, fineLow := some 2000, fineHigh := 3000, term := 0 },
  { line := 4911, fineLow := some 3000, fineHigh := 5000, term := 0 },
  { line := 4923, fineLow := none, fineHigh := 50, term := 0 },
  { line := 4929, fineLow := some 50, fineHigh := 100, term := 0 },
  { line := 4941, fineLow := none, fineHigh := 50, term := 0 },
  { line := 4953, fineLow := some 500, fineHigh := 1000, term := 0 },
  { line := 4959, fineLow := some 1000, fineHigh := 1500, term := 5 },
  { line := 4974, fineLow := some 300, fineHigh := 1000, term := 2 },
  { line := 4980, fineLow := some 1000, fineHigh := 2000, term := 5 },
  { line := 4986, fineLow := some 2000, fineHigh := 3000, term := 6 },
  { line := 5001, fineLow := some 200, fineHigh := 1000, term := 2 },
  { line := 5007, fineLow := some 1000, fineHigh := 2000, term := 5 },
  { line := 5013, fineLow := some 2000, fineHigh := 3000, term := 6 },
  { line := 5025, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 5037, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 5049, fineLow := some 1000, fineHigh := 3000, term := 2 },
  { line := 5055, fineLow := none, fineHigh := 5000, term := 3 },
  { line := 5082, fineLow := some 500, fineHigh := 1000, term := 0 },
  { line := 5106, fineLow := none, fineHigh := 1000, term := 0 },
  { line := 5112, fineLow := none, fineHigh := 1000, term := 3 },
  { line := 5124, fineLow := none, fineHigh := 100, term := 0 },
  { line := 5130, fineLow := none, fineHigh := 1000, term := 0 },
  { line := 5148, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 5196, fineLow := some 2000, fineHigh := 4000, term := 4 },
  { line := 5265, fineLow := some 100, fineHigh := 200, term := 0 },
  { line := 5316, fineLow := some 2000, fineHigh := 3000, term := 0 },
  { line := 5322, fineLow := some 3000, fineHigh := 4000, term := 3 },
  { line := 5328, fineLow := some 4000, fineHigh := 8000, term := 5 },
  { line := 5352, fineLow := some 2000, fineHigh := 5000, term := 4 },
  { line := 5388, fineLow := none, fineHigh := 50, term := 0 },
  { line := 5394, fineLow := some 50, fineHigh := 100, term := 0 },
  { line := 5409, fineLow := some 100, fineHigh := 150, term := 0 },
  { line := 5421, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 5439, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 5463, fineLow := none, fineHigh := 50, term := 0 },
  { line := 5487, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 5499, fineLow := some 200, fineHigh := 300, term := 0 },
  { line := 5511, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 5577, fineLow := some 3000, fineHigh := 7000, term := 4 },
  { line := 5583, fineLow := some 4000, fineHigh := 8000, term := 5 },
  { line := 5589, fineLow := some 5000, fineHigh := 10000, term := 6 },
  { line := 5607, fineLow := some 300, fineHigh := 1000, term := 0 },
  { line := 5613, fineLow := some 3000, fineHigh := 5000, term := 4 },
  { line := 5619, fineLow := some 5000, fineHigh := 10000, term := 6 },
  { line := 5691, fineLow := some 2, fineHigh := 3000, term := 0 },
  { line := 5727, fineLow := some 10000, fineHigh := 25000, term := 0 },
  { line := 5733, fineLow := some 50000, fineHigh := 75000, term := 10 },
  { line := 5754, fineLow := some 20000, fineHigh := 40000, term := 6 },
  { line := 5760, fineLow := some 75000, fineHigh := 120000, term := 11 },
  { line := 5787, fineLow := some 3000, fineHigh := 5000, term := 0 },
  { line := 5793, fineLow := some 5000, fineHigh := 10000, term := 0 },
  { line := 5808, fineLow := some 10000, fineHigh := 40000, term := 0 },
  { line := 5814, fineLow := some 40000, fineHigh := 50000, term := 0 },
  { line := 5826, fineLow := some 5000, fineHigh := 10000, term := 0 },
  { line := 5853, fineLow := some 5000, fineHigh := 8000, term := 5 },
  { line := 5859, fineLow := some 8000, fineHigh := 10000, term := 5 },
  { line := 5871, fineLow := some 10000, fineHigh := 15000, term := 0 },
  { line := 5877, fineLow := some 15000, fineHigh := 25000, term := 6 },
  { line := 5964, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 5970, fineLow := some 3000, fineHigh := 5000, term := 0 },
  { line := 5982, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6009, fineLow := some 1000, fineHigh := 4000, term := 4 },
  { line := 6027, fineLow := some 5000, fineHigh := 10000, term := 0 },
  { line := 6033, fineLow := some 10000, fineHigh := 15000, term := 0 },
  { line := 6039, fineLow := some 15000, fineHigh := 25000, term := 0 },
  { line := 6063, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6069, fineLow := some 3000, fineHigh := 5000, term := 0 },
  { line := 6075, fineLow := some 15000, fineHigh := 25000, term := 0 },
  { line := 6096, fineLow := some 1500, fineHigh := 2000, term := 0 },
  { line := 6102, fineLow := some 3000, fineHigh := 4000, term := 3 },
  { line := 6150, fineLow := some 2000, fineHigh := 4000, term := 0 },
  { line := 6168, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6174, fineLow := some 4000, fineHigh := 6000, term := 0 },
  { line := 6180, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6198, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6213, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6219, fineLow := some 3000, fineHigh := 10000, term := 0 },
  { line := 6231, fineLow := some 3000, fineHigh := 5000, term := 0 },
  { line := 6237, fineLow := some 5000, fineHigh := 10000, term := 0 },
  { line := 6258, fineLow := some 20000, fineHigh := 60000, term := 0 },
  { line := 6264, fineLow := some 60000, fineHigh := 80000, term := 0 },
  { line := 6291, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6309, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6315, fineLow := some 3000, fineHigh := 10000, term := 0 },
  { line := 6321, fineLow := some 10000, fineHigh := 15000, term := 0 },
  { line := 6345, fineLow := some 3000, fineHigh := 8000, term := 0 },
  { line := 6363, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6369, fineLow := some 3000, fineHigh := 10000, term := 0 },
  { line := 6375, fineLow := some 10000, fineHigh := 15000, term := 0 },
  { line := 6393, fineLow := some 3000, fineHigh := 8000, term := 0 },
  { line := 6408, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 6420, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6426, fineLow := some 3000, fineHigh := 5000, term := 0 },
  { line := 6432, fineLow := some 5000, fineHigh := 8000, term := 0 },
  { line := 6438, fineLow := some 8000, fineHigh := 10000, term := 0 },
  { line := 6459, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 6465, fineLow := some 3000, fineHigh := 6000, term := 0 },
  { line := 6480, fineLow := some 40000, fineHigh := 50000, term := 0 },
  { line := 6486, fineLow := some 55000, fineHigh := 65000, term := 0 },
  { line := 6492, fineLow := some 65000, fineHigh := 75000, term := 0 },
  { line := 6498, fineLow := some 60000, fineHigh := 70000, term := 0 },
  { line := 6510, fineLow := some 5000, fineHigh := 10000, term := 0 },
  { line := 6516, fineLow := some 25000, fineHigh := 35000, term := 0 },
  { line := 6567, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 6585, fineLow := some 1, fineHigh := 4000, term := 0 },
  { line := 6603, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 6630, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 6657, fineLow := some 500, fineHigh := 800, term := 2 },
  { line := 6663, fineLow := some 3000, fineHigh := 5000, term := 3 },
  { line := 6690, fineLow := some 3000, fineHigh := 10000, term := 3 },
  { line := 6717, fineLow := some 1800, fineHigh := 3600, term := 0 },
  { line := 6735, fineLow := some 1000, fineHigh := 5000, term := 0 },
  { line := 6753, fineLow := some 300, fineHigh := 800, term := 3 },
  { line := 6765, fineLow := some 1000, fineHigh := 5000, term := 3 },
  { line := 6777, fineLow := some 1000, fineHigh := 4000, term := 2 },
  { line := 6783, fineLow := some 2000, fineHigh := 5000, term := 0 },
  { line := 6795, fineLow := some 5400, fineHigh := 9000, term := 5 },
  { line := 6813, fineLow := some 1000, fineHigh := 1500, term := 3 },
  { line := 6825, fineLow := some 1500, fineHigh := 2000, term := 5 },
  { line := 6849, fineLow := none, fineHigh := 100, term := 0 },
  { line := 6861, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 6867, fineLow := some 200, fineHigh := 400, term := 5 },
  { line := 6882, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 6888, fineLow := some 3000, fineHigh := 5000, term := 3 },
  { line := 6900, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 6912, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 6924, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 6942, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 6960, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 6966, fineLow := some 7000, fineHigh := 10000, term := 3 },
  { line := 7455, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 7533, fineLow := some 300, fineHigh := 700, term := 5 },
  { line := 7572, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 7590, fineLow := some 50, fineHigh := 80, term := 3 },
  { line := 7596, fineLow := some 70, fineHigh := 85, term := 4 },
  { line := 7602, fineLow := some 75, fineHigh := 100, term := 5 },
  { line := 7620, fineLow := none, fineHigh := 100, term := 0 },
  { line := 7626, fineLow := some 50, fineHigh := 200, term := 3 },
  { line := 7638, fineLow := some 1000, fineHigh := 4000, term := 2 },
  { line := 7656, fineLow := some 1000, fineHigh := 4020, term := 3 },
  { line := 7677, fineLow := some 100, fineHigh := 250, term := 3 },
  { line := 7725, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 7743, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 7791, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 7851, fineLow := some 50, fineHigh := 250, term := 3 },
  { line := 7896, fineLow := some 50, fineHigh := 150, term := 0 },
  { line := 7920, fineLow := none, fineHigh := 50, term := 0 },
  { line := 7944, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 7968, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 7992, fineLow := some 1000, fineHigh := 2000, term := 0 },
  { line := 8010, fineLow := none, fineHigh := 100, term := 0 },
  { line := 8022, fineLow := none, fineHigh := 50, term := 0 },
  { line := 8031, fineLow := some 3000, fineHigh := 5000, term := 0 },
  { line := 8088, fineLow := some 1000, fineHigh := 3000, term := 5 },
  { line := 8100, fineLow := some 2000, fineHigh := 3000, term := 5 },
  { line := 8151, fineLow := some 150, fineHigh := 250, term := 0 },
  { line := 8163, fineLow := some 2000, fineHigh := 5000, term := 5 },
  { line := 8175, fineLow := some 1000, fineHigh := 5000, term := 5 },
  { line := 8205, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 8235, fineLow := none, fineHigh := 50, term := 0 },
  { line := 8247, fineLow := some 1000, fineHigh := 2000, term := 0 },
  { line := 8277, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 8307, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 8313, fineLow := some 2000, fineHigh := 5000, term := 3 },
  { line := 8343, fineLow := some 50, fineHigh := 100, term := 0 },
  { line := 8397, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 8403, fineLow := some 2000, fineHigh := 4000, term := 0 },
  { line := 8421, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 8427, fineLow := some 2000, fineHigh := 5000, term := 5 },
  { line := 8526, fineLow := some 1000, fineHigh := 2000, term := 0 },
  { line := 8715, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 8721, fineLow := some 2000, fineHigh := 5000, term := 3 },
  { line := 8742, fineLow := some 100, fineHigh := 500, term := 0 },
  { line := 8760, fineLow := none, fineHigh := 50, term := 0 },
  { line := 8787, fineLow := none, fineHigh := 70, term := 3 },
  { line := 8811, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 8913, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 8931, fineLow := none, fineHigh := 70, term := 0 },
  { line := 8949, fineLow := none, fineHigh := 70, term := 3 },
  { line := 8955, fineLow := some 70, fineHigh := 120, term := 5 },
  { line := 8967, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 8973, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 9051, fineLow := some 70, fineHigh := 120, term := 3 },
  { line := 9063, fineLow := none, fineHigh := 50, term := 0 },
  { line := 9108, fineLow := some 1000, fineHigh := 3000, term := 3 },
  { line := 9126, fineLow := some 2000, fineHigh := 5000, term := 0 },
  { line := 9144, fineLow := some 2000, fineHigh := 5000, term := 0 },
  { line := 9291, fineLow := some 2000, fineHigh := 5000, term := 3 },
  { line := 9309, fineLow := some 200, fineHigh := 1000, term := 5 },
  { line := 9369, fineLow := some 300, fineHigh := 500, term := 0 },
  { line := 9375, fineLow := some 500, fineHigh := 700, term := 0 },
  { line := 9393, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 9399, fineLow := some 1000, fineHigh := 4000, term := 2 },
  { line := 9411, fineLow := none, fineHigh := 50, term := 0 },
  { line := 9450, fineLow := some 1000, fineHigh := 2000, term := 0 },
  { line := 9456, fineLow := some 1000, fineHigh := 4000, term := 2 },
  { line := 9474, fineLow := none, fineHigh := 100, term := 0 },
  { line := 9492, fineLow := some 200, fineHigh := 300, term := 2 },
  { line := 9498, fineLow := some 300, fineHigh := 500, term := 3 },
  { line := 9597, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 9615, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 9705, fineLow := some 1000, fineHigh := 2000, term := 0 },
  { line := 9711, fineLow := some 2000, fineHigh := 3000, term := 0 },
  { line := 9726, fineLow := some 100, fineHigh := 1000, term := 0 },
  { line := 9738, fineLow := some 100, fineHigh := 1000, term := 0 },
  { line := 9750, fineLow := some 50, fineHigh := 200, term := 4 },
  { line := 9768, fineLow := none, fineHigh := 100, term := 0 },
  { line := 9786, fineLow := some 100, fineHigh := 250, term := 2 },
  { line := 9792, fineLow := some 250, fineHigh := 500, term := 3 },
  { line := 9798, fineLow := some 250, fineHigh := 500, term := 2 },
  { line := 9804, fineLow := some 500, fineHigh := 750, term := 3 },
  { line := 9858, fineLow := none, fineHigh := 50, term := 0 },
  { line := 9870, fineLow := none, fineHigh := 50, term := 0 },
  { line := 9876, fineLow := none, fineHigh := 70, term := 3 },
  { line := 9882, fineLow := none, fineHigh := 50, term := 0 },
  { line := 9894, fineLow := none, fineHigh := 1000, term := 0 },
  { line := 9900, fineLow := none, fineHigh := 200, term := 0 },
  { line := 9912, fineLow := none, fineHigh := 50, term := 0 },
  { line := 9927, fineLow := some 200, fineHigh := 1000, term := 4 },
  { line := 9951, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 9957, fineLow := some 3000, fineHigh := 10000, term := 5 },
  { line := 9963, fineLow := some 15000, fineHigh := 25000, term := 8 },
  { line := 9990, fineLow := some 1000, fineHigh := 3000, term := 0 },
  { line := 9996, fineLow := some 3000, fineHigh := 7000, term := 5 },
  { line := 10002, fineLow := some 7000, fineHigh := 10000, term := 8 },
  { line := 10032, fineLow := some 2000, fineHigh := 4000, term := 3 },
  { line := 10050, fineLow := some 2000, fineHigh := 4000, term := 2 },
  { line := 10074, fineLow := some 2000, fineHigh := 4000, term := 0 },
  { line := 10101, fineLow := some 2000, fineHigh := 4000, term := 0 },
  { line := 10113, fineLow := some 2000, fineHigh := 4000, term := 0 },
  { line := 10173, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 10179, fineLow := some 4000, fineHigh := 6000, term := 6 },
  { line := 10194, fineLow := some 3000, fineHigh := 5000, term := 0 },
  { line := 10233, fineLow := some 2000, fineHigh := 4000, term := 3 },
  { line := 10269, fineLow := some 2000, fineHigh := 4000, term := 0 },
  { line := 10290, fineLow := some 4000, fineHigh := 6000, term := 0 },
  { line := 10296, fineLow := some 6000, fineHigh := 8000, term := 2 },
  { line := 10311, fineLow := some 2500, fineHigh := 3000, term := 1 },
  { line := 10323, fineLow := some 2000, fineHigh := 4000, term := 0 },
  { line := 10347, fineLow := some 1000, fineHigh := 4000, term := 4 },
  { line := 10401, fineLow := some 1000, fineHigh := 4000, term := 2 },
  { line := 10407, fineLow := some 2000, fineHigh := 5000, term := 4 },
  { line := 10413, fineLow := some 2000, fineHigh := 4000, term := 3 },
  { line := 10437, fineLow := some 1000, fineHigh := 4000, term := 2 },
  { line := 10443, fineLow := some 2000, fineHigh := 5000, term := 4 },
  { line := 10449, fineLow := some 2000, fineHigh := 4000, term := 5 },
  { line := 10497, fineLow := some 1000, fineHigh := 4000, term := 4 },
  { line := 10533, fineLow := some 1000, fineHigh := 4000, term := 2 },
  { line := 10539, fineLow := some 2000, fineHigh := 5500, term := 5 },
  { line := 10560, fineLow := some 200, fineHigh := 1000, term := 3 },
  { line := 10572, fineLow := some 2000, fineHigh := 4000, term := 5 },
  { line := 10668, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 10689, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 10716, fineLow := some 600, fineHigh := 1000, term := 3 },
  { line := 10800, fineLow := some 100, fineHigh := 300, term := 0 },
  { line := 10821, fineLow := some 500, fineHigh := 1000, term := 3 },
  { line := 10827, fineLow := some 750, fineHigh := 1000, term := 5 },
  { line := 10890, fineLow := some 50, fineHigh := 300, term := 0 },
  { line := 10905, fineLow := some 50, fineHigh := 300, term := 0 },
  { line := 10917, fineLow := some 50, fineHigh := 100, term := 0 },
  { line := 10923, fineLow := some 100, fineHigh := 300, term := 0 },
  { line := 10941, fineLow := some 1000, fineHigh := 4000, term := 0 },
  { line := 10947, fineLow := some 4000, fineHigh := 6000, term := 3 },
  { line := 11100, fineLow := some 50, fineHigh := 100, term := 0 },
  { line := 11127, fineLow := some 100, fineHigh := 200, term := 0 },
  { line := 11133, fineLow := some 300, fineHigh := 500, term := 0 },
  { line := 11169, fineLow := some 50, fineHigh := 100, term := 3 },
  { line := 11202, fineLow := none, fineHigh := 3000, term := 0 },
  { line := 11208, fineLow := none, fineHigh := 10000, term := 0 },
  { line := 11400, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 11550, fineLow := none, fineHigh := 50, term := 0 },
  { line := 11796, fineLow := some 285, fineHigh := 325, term := 3 },
  { line := 11832, fineLow := some 1000, fineHigh := 4000, term := 3 },
  { line := 12294, fineLow := none, fineHigh := 50, term := 0 },
]

theorem sanction_count : sanctions.length = 307 := rfl

/-- Community works. An unpaid sum `u` of a fine up to `smallFine` gives `u / perHour`
hours. For every sum above the limit of article 56 the hours pass that limit, and the
branch reaches sums more than twelve times the limit. The text names no cap. -/
theorem community_hours_pass_the_limit (u : Nat) (h : perHour * communityHigh < u) :
    communityHigh < u ∧ 12 * (perHour * communityHigh) < smallFine := by
  have h1 : 1 * 240 < u := h
  refine ⟨?_, by decide⟩
  show 240 < u
  omega

/-- The lowest fine of article 53 gives fewer hours than the lowest community works. -/
theorem lowest_fine_is_under_the_community_floor : fineLow < perHour * communityLow := by decide

/-- Correctional works. With twelve months in a year, the cap of two years is reached
exactly above this sum; every larger unpaid sum gives the same two years. -/
theorem correctional_cap_binds (u yearMonths : Nat) (hy : yearMonths = 12) :
    perMonth * (capYears * yearMonths) < u ↔ 480 < u := by
  subst hy
  show 20 * (2 * 12) < u ↔ 480 < u
  omega

/-- That sum is well inside the branch, and the lowest fine is under the floor of
correctional works. -/
theorem correctional_cap_and_floor :
    480 < smallFine ∧ fineLow < perMonth * correctionalLowMonths := by decide

/-- Article 57 part 3 against article 53 part 5: a month of correctional works costs
less minimums on the way back than it replaced. -/
theorem month_is_priced_differently : backPerMonth < perMonth := by decide

/-- Imprisonment, minor crime. Any fine above `smallFine`, wholly unpaid, reaches the
lower end of one year, whatever the length of the year. -/
theorem whole_fine_reaches_a_year (f yearDays : Nat) (hy : yearDays ≤ longYear)
    (hf : smallFine < f) : ¬ belowBand perDay (band .minor) yearDays f := by
  have h1 : yearDays ≤ 366 := hy
  have h2 : 3000 < f := hf
  show ¬ f < 8 * (1 * yearDays)
  omega

/-- Grave crime by its fine. Every fine in this gap, even wholly unpaid, gives fewer
days than the lower end of the band. The gap is not empty. -/
theorem grave_fine_can_miss_the_band (f yearDays : Nat) (hy : shortYear ≤ yearDays)
    (hf : f < 14600) : belowBand perDay (band .grave) yearDays f := by
  have h1 : 365 ≤ yearDays := hy
  show f < 8 * (5 * yearDays)
  omega

theorem grave_gap_is_not_empty : classes.fineMinor + 1 < 14600 := by decide

/-- Especially grave crime by its fine: the same below the band of ten years. -/
theorem especially_grave_fine_can_miss_the_band (f yearDays : Nat) (hy : shortYear ≤ yearDays)
    (hf : f < 29200) : belowBand perDay (band .especiallyGrave) yearDays f := by
  have h1 : 365 ≤ yearDays := hy
  show f < 8 * (10 * yearDays)
  omega

theorem especially_grave_gap_is_not_empty : classes.fineGrave + 1 < 29200 := by decide

/-- Above this sum every unpaid fine for an especially grave crime gives the same
twelve years. -/
theorem especially_grave_fine_is_capped (f yearDays : Nat) (hy : yearDays ≤ longYear)
    (hf : 35136 < f) : aboveBand perDay (band .especiallyGrave) yearDays f := by
  have h1 : yearDays ≤ 366 := hy
  show 8 * (12 * yearDays) < f
  omega

/-- The text replaces the unpaid sum. A remainder under this sum gives less than the
lower end of every band. -/
theorem small_remainder_is_below_every_band (u yearDays : Nat) (c : Crime)
    (hy : shortYear ≤ yearDays) (hu : u < 2920) : belowBand perDay (band c) yearDays u := by
  have h1 : 365 ≤ yearDays := hy
  cases c
  · show u < 8 * (1 * yearDays)
    omega
  · show u < 8 * (5 * yearDays)
    omega
  · show u < 8 * (10 * yearDays)
    omega

/-- Sanctions of crimes whose fine can pass `smallFine`, by class. -/
theorem large_fine_is_possible :
    (sanctions.filter (fun s => largeFor classes smallFine .minor s)).length = 128 ∧
      (sanctions.filter (fun s => largeFor classes smallFine .grave s)).length = 15 ∧
      (sanctions.filter (fun s => largeFor classes smallFine .especiallyGrave s)).length = 10 := by
  decide

/-- Of those, sanctions whose highest fine, wholly unpaid, still gives fewer days than
the lower end of the band of its class. -/
theorem whole_fine_is_below_the_band :
    (sanctions.filter (fun s => largeFor classes smallFine .minor s &&
        surelyBelow perDay (band .minor) s.fineHigh)).length = 0 ∧
      (sanctions.filter (fun s => largeFor classes smallFine .grave s &&
        surelyBelow perDay (band .grave) s.fineHigh)).length = 4 ∧
      (sanctions.filter (fun s => largeFor classes smallFine .especiallyGrave s &&
        surelyBelow perDay (band .especiallyGrave) s.fineHigh)).length = 0 := by
  decide

/-- And sanctions whose lowest fine, wholly unpaid, already passes the upper end. -/
theorem lowest_fine_is_above_the_band :
    (sanctions.filter (fun s => largeFor classes smallFine .minor s &&
        lowSurelyAbove perDay (band .minor) s)).length = 0 ∧
      (sanctions.filter (fun s => largeFor classes smallFine .grave s &&
        lowSurelyAbove perDay (band .grave) s)).length = 1 ∧
      (sanctions.filter (fun s => largeFor classes smallFine .especiallyGrave s &&
        lowSurelyAbove perDay (band .especiallyGrave) s)).length = 7 := by
  decide

end CriminalFineReplacement.Generated
