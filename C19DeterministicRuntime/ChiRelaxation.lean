import C19DeterministicRuntime.Prepared

namespace C19DeterministicRuntime
open LeanEinstein.Stage1.InfiniteDynamics
open LeanEinstein.V37Substrate
open Stage1Native Stage1Native.SharedAction

theorem native_weight_sum :
    (∑ d : LeanDirac.C19Neighbor,
      LeanEinstein.V37Substrate.c19Weight d) = 24 := by
  norm_num [LeanEinstein.V37Substrate.c19Weight, Fin.sum_univ_succ]

theorem prepared_receiver_chi_lap (x y z : ℝ) :
    lap (prepared x y z).chi secondReceiver 0 = 24 * (z : ℂ) := by
  change scalarC19Laplacian infiniteGeometry
    (fun site => (prepared x y z).chi site 0) secondReceiver = _
  unfold scalarC19Laplacian
  simp_rw [geometry_neighbor_eq]
  have hc : (prepared x y z).chi secondReceiver 0 = (z : ℂ) := by
    simp [prepared, show secondReceiver ≠ productSource by decide]
  have hn (d : LeanDirac.C19Neighbor) :
      (prepared x y z).chi
        (LeanDirac.infiniteC19Neighbor secondReceiver d) 0 = 0 := by
    simp [prepared, halo_ne_source d, halo_ne_receiver d]
  simp only [hc, hn, sub_zero]
  rw [← Finset.sum_mul]
  norm_cast
  rw [native_weight_sum]

theorem prepared_receiver_chi_density (x y z : ℝ) :
    density ((prepared x y z).chi secondReceiver) = z^2 + 19^2 := by
  simp [density, Fin.sum_univ_succ, prepared,
    show secondReceiver ≠ productSource by decide,
    Complex.normSq_ofReal]
  ring

theorem prepared_receiver_chi_gradient (x y z : ℝ) :
    gradC (prepared x y z) secondReceiver 0 =
      (z : ℂ) * (48 + 3 * z^10 / 19^8) := by
  have hp : (prepared x y z).psi secondReceiver = fun _ => 0 := by
    funext j
    simp [prepared, show secondReceiver ≠ productSource by decide]
  have hc : (prepared x y z).chi secondReceiver 0 = (z : ℂ) := by
    simp [prepared, show secondReceiver ≠ productSource by decide]
  simp only [gradC, regulatorGradient, c3Add, c3ScaleReal, adj]
  rw [hp, hc, prepared_receiver_chi_lap,
    prepared_receiver_chi_density]
  simp [density]
  ring

theorem prepared_first_live_chi (h x y z : ℝ) :
    (next h (prepared x y z) (prepared x y z)).chi secondReceiver 0 =
      (z : ℂ) * (1 - (h : ℂ)^2 * (48 + 3 * (z : ℂ)^10 / 19^8)) := by
  simp only [next, advance]
  rw [prepared_receiver_chi_gradient]
  simp [prepared, show secondReceiver ≠ productSource by decide]
  ring

#print axioms prepared_receiver_chi_lap
#print axioms prepared_first_live_chi

end C19DeterministicRuntime
