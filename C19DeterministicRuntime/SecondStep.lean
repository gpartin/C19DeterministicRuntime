import C19DeterministicRuntime.TwoBond
import C19Core.Extensions.InfiniteDynamics

/-! Exact action-level second receiver identity. The incoming area
Laplacian is left explicit: proving it for the prepared first layer is
the remaining full two-step bridge. -/

namespace C19DeterministicRuntime
open LeanEinstein.Stage1.InfiniteDynamics
open LeanEinstein.V37Substrate
open Stage1Native Stage1Native.SharedAction

theorem native_second_receiver_from_area
    (h : ℝ) (old now : Field) (z : ℝ)
    (hold : old.psi secondReceiver 2 = 0)
    (hnow : now.psi secondReceiver 2 = 0)
    (hc0 : now.chi secondReceiver 0 = (z : ℂ))
    (hc1 : now.chi secondReceiver 1 = 0) :
    (next h old now).psi secondReceiver 2 =
      -(2 / 361 : ℂ) * (h : ℂ) ^ 2 * (z : ℂ) *
        areaLap now secondReceiver 1 := by
  simp only [next, advance, gradP, matterGradient,
    c3Add, c3ScaleReal, adj]
  rw [hold, hnow, hc0, hc1]
  simp only [map_zero, Complex.conj_ofReal]
  norm_num
  ring

/-- This implication isolates the one missing transport premise. Its
antecedent must be proved from the actual first native update; it is
not a theorem of path counting alone. -/
theorem native_second_receiver_transport_gate
    (h x y z : ℝ) (old now : Field)
    (hold : old.psi secondReceiver 2 = 0)
    (hnow : now.psi secondReceiver 2 = 0)
    (hc0 : now.chi secondReceiver 0 = (z : ℂ))
    (hc1 : now.chi secondReceiver 1 = 0)
    (htransport : areaLap now secondReceiver 1 =
      -16 * (h : ℂ) ^ 2 * (x : ℂ) * (y : ℂ)) :
    (next h old now).psi secondReceiver 2 =
      (32 / 361 : ℂ) * (h : ℂ) ^ 4 *
        (x : ℂ) * (y : ℂ) * (z : ℂ) := by
  rw [native_second_receiver_from_area h old now z hold hnow hc0 hc1,
    htransport]
  ring

#print axioms native_second_receiver_from_area
#print axioms native_second_receiver_transport_gate

end C19DeterministicRuntime
