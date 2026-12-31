import C19DeterministicRuntime.LocalResponse

namespace C19DeterministicRuntime
open LeanEinstein.Stage1.InfiniteDynamics
open LeanEinstein.V37Substrate
open Stage1Native Stage1Native.SharedAction

noncomputable def prepared (x y z : ℝ) : Field where
  psi := fun site j => if site = productSource ∧ j = 2 then (y : ℂ) else 0
  chi := fun site j =>
    (if j = 2 then (19 : ℂ) else 0) +
      (if site = productSource ∧ j = 0 then (x : ℂ) else 0) +
      (if site = secondReceiver ∧ j = 0 then (z : ℂ) else 0)

private theorem receiver_ne_source : secondReceiver ≠ productSource := by decide

theorem prepared_area (x y z : ℝ) (site : CubicSite) :
    W (prepared x y z) site 1 =
      if site = productSource then (x : ℂ) * (y : ℂ) else 0 := by
  by_cases hs : site = productSource
  · subst site
    simp [W, wedge, prepared, show productSource ≠ secondReceiver by decide]
  · simp [W, wedge, prepared, hs]

theorem prepared_chi2 (x y z : ℝ) (site : CubicSite) :
    (prepared x y z).chi site 2 = 19 := by
  simp [prepared]

theorem prepared_chi2_lap (x y z : ℝ) (site : CubicSite) :
    lap (prepared x y z).chi site 2 = 0 := by
  simp [lap, scalarC19Laplacian, prepared_chi2]

theorem prepared_area_lap (x y z : ℝ) (site : CubicSite)
    (hs : site ≠ productSource) :
    areaLap (prepared x y z) site 1 =
      -(sourceProfile site : ℂ) * (x : ℂ) * (y : ℂ) := by
  change scalarC19Laplacian infiniteGeometry
    (fun t => W (prepared x y z) t 1) site = _
  simp_rw [prepared_area]
  unfold scalarC19Laplacian
  simp_rw [geometry_neighbor_eq, v37_weight_eq]
  simp only [if_neg hs, zero_sub]
  unfold sourceProfile
  push_cast
  rw [← Finset.sum_neg_distrib]
  simp only [Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro d _
  split_ifs <;> ring

theorem halo_ne_source (d : LeanDirac.C19Neighbor) :
    LeanDirac.infiniteC19Neighbor secondReceiver d ≠ productSource := by
  fin_cases d <;> decide

theorem halo_ne_receiver (d : LeanDirac.C19Neighbor) :
    LeanDirac.infiniteC19Neighbor secondReceiver d ≠ secondReceiver := by
  fin_cases d <;> decide

theorem prepared_first_halo_area (h x y z : ℝ)
    (d : LeanDirac.C19Neighbor) :
    W (next h (prepared x y z) (prepared x y z))
      (LeanDirac.infiniteC19Neighbor secondReceiver d) 1 =
      firstAreaProfile h x y
        (LeanDirac.infiniteC19Neighbor secondReceiver d) := by
  let site := LeanDirac.infiniteC19Neighbor secondReceiver d
  have hs : site ≠ productSource := halo_ne_source d
  have hr : site ≠ secondReceiver := halo_ne_receiver d
  have hp : (prepared x y z).psi site = fun _ => 0 := by
    funext j
    simp [prepared, hs]
  have hc0 : (prepared x y z).chi site 0 = 0 := by
    simp [prepared, hs, hr]
  have hc1 : (prepared x y z).chi site 1 = 0 := by
    simp [prepared]
  have ha := prepared_area_lap x y z site hs
  have ha' : areaLap (prepared x y z) site 1 =
      -((sourceProfile site : ℂ) * (x : ℂ) * (y : ℂ)) := by
    rw [ha]
    ring
  have hlocal := first_area_from_local h (prepared x y z) site
    ((sourceProfile site : ℂ) * (x : ℂ) * (y : ℂ))
    hp hc0 hc1 (prepared_chi2 x y z site)
    (prepared_chi2_lap x y z site) ha'
  change W (next h (prepared x y z) (prepared x y z)) site 1 =
    firstAreaProfile h x y site
  rw [hlocal]
  unfold firstAreaProfile
  ring

theorem prepared_first_center_area (h x y z : ℝ) :
    W (next h (prepared x y z) (prepared x y z)) secondReceiver 1 = 0 := by
  let q := prepared x y z
  have hp : q.psi secondReceiver = fun _ => 0 := by
    funext j
    simp [q, prepared, receiver_ne_source]
  have hc1 : q.chi secondReceiver 1 = 0 := by
    simp [q, prepared]
  have ha : areaLap q secondReceiver 1 = 0 := by
    rw [prepared_area_lap x y z secondReceiver receiver_ne_source]
    simp [sourceProfile_receiver]
  have hp0 : (next h q q).psi secondReceiver 0 = 0 := by
    simp only [next, advance, gradP, matterGradient,
      c3Add, c3ScaleReal, adj]
    rw [hp, hc1, ha]
    simp
  have hp2 : (next h q q).psi secondReceiver 2 = 0 := by
    simp only [next, advance, gradP, matterGradient,
      c3Add, c3ScaleReal, adj]
    rw [hp, hc1, ha]
    simp
  change W (next h q q) secondReceiver 1 = 0
  simp [W, wedge, hp0, hp2]

theorem prepared_first_transport (h x y z : ℝ) :
    areaLap (next h (prepared x y z) (prepared x y z))
      secondReceiver 1 =
      -16 * (h : ℂ)^2 * (x : ℂ) * (y : ℂ) := by
  change scalarC19Laplacian infiniteGeometry
    (fun site => W (next h (prepared x y z) (prepared x y z)) site 1)
      secondReceiver = _
  rw [← profile_transport h x y]
  unfold scalarC19Laplacian
  apply Finset.sum_congr rfl
  intro d _
  dsimp only
  rw [prepared_first_center_area]
  rw [show infiniteGeometry.neighbor secondReceiver d =
    LeanDirac.infiniteC19Neighbor secondReceiver d from geometry_neighbor_eq _ _]
  rw [prepared_first_halo_area]
  simp [firstAreaProfile, sourceProfile_receiver]

#print axioms prepared_area_lap
#print axioms prepared_first_halo_area
#print axioms prepared_first_transport

end C19DeterministicRuntime
