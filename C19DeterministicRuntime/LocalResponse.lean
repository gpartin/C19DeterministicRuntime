import C19DeterministicRuntime.BridgeGeometry

namespace C19DeterministicRuntime
open LeanEinstein.Stage1.InfiniteDynamics
open LeanEinstein.V37Substrate
open Stage1Native Stage1Native.SharedAction

/-- An initially empty background site converts an incoming native area
gradient into the exact first-step area signal. -/
theorem first_area_from_local
    (h : ℝ) (q : Field) (site : CubicSite) (u : ℂ)
    (hp : q.psi site = fun _ => 0)
    (hc0 : q.chi site 0 = 0)
    (hc1 : q.chi site 1 = 0)
    (hc2 : q.chi site 2 = 19)
    (hlap : lap q.chi site 2 = 0)
    (ha : areaLap q site 1 = -u) :
    W (next h q q) site 1 = 2 * (h : ℂ)^2 * u := by
  have hchi : q.chi site = fun j => if j = 2 then 19 else 0 := by
    funext j
    fin_cases j <;> simp [hc0, hc1, hc2]
  have hpsi0 : (next h q q).psi site 0 =
      -(2 / 19 : ℂ) * (h : ℂ)^2 * u := by
    simp only [next, advance, gradP, matterGradient,
      c3Add, c3ScaleReal, adj]
    rw [hp, hchi]
    simp [ha, starRingEnd_apply]
    norm_num
    ring
  have hpsi2 : (next h q q).psi site 2 = 0 := by
    simp only [next, advance, gradP, matterGradient,
      c3Add, c3ScaleReal, adj]
    rw [hp, hchi]
    simp
  have hchi2 : (next h q q).chi site 2 = 19 := by
    simp only [next, advance, gradC, regulatorGradient,
      c3Add, c3ScaleReal, adj]
    rw [hp, hchi, hlap]
    simp [density, Fin.sum_univ_succ]
    norm_num
  simp [W, wedge, hpsi0, hpsi2, hchi2]
  ring

#print axioms first_area_from_local

end C19DeterministicRuntime
