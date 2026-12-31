import C19DeterministicRuntime.SecondStep

/-! The exact finite-support area profile and its native transport to the
second receiver. Connecting this profile to the first nonlinear native
update remains a separate theorem. -/

namespace C19DeterministicRuntime
open LeanEinstein.Stage1.InfiniteDynamics
open Stage1Native Stage1Native.SharedAction

/-- Total native bond weight by which a site sees the source. -/
def sourceProfile (site : LeanDirac.InfiniteCubicSite) : ℤ :=
  ∑ d : LeanDirac.C19Neighbor,
    if LeanDirac.infiniteC19Neighbor site d = productSource
    then LeanDirac.c19IntegerWeight d else 0

theorem sourceProfile_receiver : sourceProfile secondReceiver = 0 := by decide

theorem sourceProfile_weighted_sum :
    (∑ d : LeanDirac.C19Neighbor,
      LeanDirac.c19IntegerWeight d *
        sourceProfile (LeanDirac.infiniteC19Neighbor secondReceiver d)) = 8 := by
  decide

theorem geometry_neighbor_eq (site : LeanDirac.InfiniteCubicSite)
    (d : LeanDirac.C19Neighbor) :
    infiniteGeometry.neighbor site d = LeanDirac.infiniteC19Neighbor site d := by
  rfl

theorem v37_weight_eq (d : LeanDirac.C19Neighbor) :
    LeanEinstein.V37Substrate.c19Weight d =
      (LeanDirac.c19IntegerWeight d : ℝ) := by
  simp [LeanEinstein.V37Substrate.c19Weight,
    LeanDirac.c19IntegerWeight]

/-- Area carried by one native weighted bond from the prepared source. -/
noncomputable def firstAreaProfile (h x y : ℝ)
    (site : LeanDirac.InfiniteCubicSite) : ℂ :=
  2 * (h : ℂ) ^ 2 * (x : ℂ) * (y : ℂ) * (sourceProfile site : ℂ)

/-- The native C19 Laplacian of this profile at the second receiver is
exactly the transport value required by the conditional second-step theorem. -/
theorem profile_transport (h x y : ℝ) :
    scalarC19Laplacian infiniteGeometry (firstAreaProfile h x y)
      secondReceiver = -16 * (h : ℂ)^2 * (x : ℂ) * (y : ℂ) := by
  unfold scalarC19Laplacian
  simp_rw [geometry_neighbor_eq]
  change (∑ d : LeanDirac.C19Neighbor,
    (LeanEinstein.V37Substrate.c19Weight d : ℂ) *
      (firstAreaProfile h x y secondReceiver -
       firstAreaProfile h x y
        (LeanDirac.infiniteC19Neighbor secondReceiver d))) = _
  simp only [firstAreaProfile, sourceProfile_receiver, Int.cast_zero,
    mul_zero, zero_sub]
  simp_rw [v37_weight_eq]
  push_cast
  calc
    _ = -(2 * (h : ℂ)^2 * (x : ℂ) * (y : ℂ)) *
        (∑ d : LeanDirac.C19Neighbor,
          (LeanDirac.c19IntegerWeight d : ℂ) *
            (sourceProfile
              (LeanDirac.infiniteC19Neighbor secondReceiver d) : ℂ)) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro d _
      ring
    _ = -16 * (h : ℂ)^2 * (x : ℂ) * (y : ℂ) := by
      have hs : (∑ d : LeanDirac.C19Neighbor,
          (LeanDirac.c19IntegerWeight d : ℂ) *
            (sourceProfile
              (LeanDirac.infiniteC19Neighbor secondReceiver d) : ℂ)) = 8 := by
        exact_mod_cast sourceProfile_weighted_sum
      rw [hs]
      ring

#print axioms sourceProfile_weighted_sum
#print axioms profile_transport

end C19DeterministicRuntime
