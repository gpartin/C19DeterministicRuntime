import C19DeterministicRuntime.ChiRelaxation

namespace C19DeterministicRuntime
open LeanEinstein.Stage1.InfiniteDynamics
open LeanEinstein.V37Substrate
open Stage1Native Stage1Native.SharedAction

noncomputable def liveZ (h z : ℝ) : ℝ :=
  z * (1 - h^2 * (48 + 3 * z^10 / 19^8))

theorem prepared_first_live_chi_real (h x y z : ℝ) :
    (next h (prepared x y z) (prepared x y z)).chi secondReceiver 0 =
      (liveZ h z : ℂ) := by
  rw [prepared_first_live_chi]
  simp only [liveZ]
  push_cast
  ring

theorem prepared_receiver_psi2 (h x y z : ℝ) :
    (next h (prepared x y z) (prepared x y z)).psi secondReceiver 2 = 0 := by
  have hp : (prepared x y z).psi secondReceiver = fun _ => 0 := by
    funext j
    simp [prepared, show secondReceiver ≠ productSource by decide]
  have hc1 : (prepared x y z).chi secondReceiver 1 = 0 := by
    simp [prepared]
  have ha : areaLap (prepared x y z) secondReceiver 1 = 0 := by
    rw [prepared_area_lap x y z secondReceiver
      (show secondReceiver ≠ productSource by decide)]
    simp [sourceProfile_receiver]
  simp only [next, advance, gradP, matterGradient,
    c3Add, c3ScaleReal, adj]
  rw [hp, hc1, ha]
  simp

theorem prepared_chi1_lap (x y z : ℝ) (site : CubicSite) :
    lap (prepared x y z).chi site 1 = 0 := by
  simp [lap, scalarC19Laplacian, prepared]

theorem prepared_receiver_chi1 (h x y z : ℝ) :
    (next h (prepared x y z) (prepared x y z)).chi secondReceiver 1 = 0 := by
  have hp : (prepared x y z).psi secondReceiver = fun _ => 0 := by
    funext j
    simp [prepared, show secondReceiver ≠ productSource by decide]
  simp only [next, advance, gradC, regulatorGradient,
    c3Add, c3ScaleReal, adj]
  rw [hp, prepared_chi1_lap]
  simp [prepared]

/-- Exact positive-receiver response after two native updates of the
explicitly prepared Cauchy layers, with the live relaxing chi value. -/
theorem prepared_two_step_response (h x y z : ℝ) :
    (next h (prepared x y z)
      (next h (prepared x y z) (prepared x y z))).psi secondReceiver 2 =
      (32 / 361 : ℂ) * (h : ℂ)^4 * (x : ℂ) * (y : ℂ) *
        (liveZ h z : ℂ) := by
  let q := prepared x y z
  let first := next h q q
  have hqpsi : q.psi secondReceiver 2 = 0 := by
    simp [q, prepared, show secondReceiver ≠ productSource by decide]
  have hfpsi : first.psi secondReceiver 2 = 0 :=
    prepared_receiver_psi2 h x y z
  have hfchi : first.chi secondReceiver 0 = (liveZ h z : ℂ) :=
    prepared_first_live_chi_real h x y z
  have hfchi1 : first.chi secondReceiver 1 = 0 :=
    prepared_receiver_chi1 h x y z
  have hftransport : areaLap first secondReceiver 1 =
      -16 * (h : ℂ)^2 * (x : ℂ) * (y : ℂ) :=
    prepared_first_transport h x y z
  exact native_second_receiver_transport_gate h x y (liveZ h z) q first
    hqpsi hfpsi hfchi hfchi1 hftransport

/-- With no initial chi displacement at the positive receiver, its
second-step psi₂ output is zero for every source amplitude and time step. -/
theorem zero_receiver_two_step_output (h x y : ℝ) :
    (next h (prepared x y 0)
      (next h (prepared x y 0) (prepared x y 0))).psi secondReceiver 2 = 0 := by
  rw [prepared_two_step_response]
  simp [liveZ]

#print axioms prepared_two_step_response
#print axioms zero_receiver_two_step_output

end C19DeterministicRuntime
