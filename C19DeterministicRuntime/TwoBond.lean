import C19Core.Extensions.Stencil

/-! Exact combinatorial control for the first two native transport bonds.
The full nonlinear second-step matter response remains a separate gate. -/

namespace C19DeterministicRuntime
open LeanDirac

def productSource : InfiniteCubicSite := fun _ => 0
def secondReceiver : InfiniteCubicSite :=
  fun axis => if axis = 0 then 2 else 0

def twoBondWeight : ℤ :=
  ∑ first : C19Neighbor, ∑ second : C19Neighbor,
    if infiniteC19Neighbor
        (infiniteC19Neighbor productSource first) second = secondReceiver
    then c19IntegerWeight first * c19IntegerWeight second else 0

def twoBondPathCount : ℕ :=
  ∑ first : C19Neighbor, ∑ second : C19Neighbor,
    if infiniteC19Neighbor
        (infiniteC19Neighbor productSource first) second = secondReceiver
    then 1 else 0

theorem five_two_bond_paths : twoBondPathCount = 5 := by decide

theorem two_bond_weight_eight : twoBondWeight = 8 := by decide

#print axioms five_two_bond_paths
#print axioms two_bond_weight_eight

end C19DeterministicRuntime
