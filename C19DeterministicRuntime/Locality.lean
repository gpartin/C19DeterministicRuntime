import C19DeterministicRuntime.TwoStep

/-! The exact one-step causal neighborhood of the pinned native update. -/

namespace C19DeterministicRuntime
open LeanEinstein.Stage1.InfiniteDynamics
open LeanEinstein.V37Substrate
open Stage1Native Stage1Native.SharedAction

/-- Compact data sufficient for one exact native update at one site.
The area and spring terms still have to be computed from neighboring fields. -/
structure NativePort where
  oldPsi : C3
  oldChi : C3
  nowPsi : C3
  nowChi : C3
  area : C3
  spring : C3

noncomputable def readPort (old now : Field) (site : CubicSite) : NativePort where
  oldPsi := old.psi site
  oldChi := old.chi site
  nowPsi := now.psi site
  nowChi := now.chi site
  area := areaLap now site
  spring := lap now.chi site

noncomputable def stepPort (h : ℝ) (port : NativePort) : C3 × C3 :=
  (advance h port.oldPsi port.nowPsi
    (matterGradient port.nowPsi port.nowChi port.area),
   advance h port.oldChi port.nowChi
    (regulatorGradient port.nowPsi port.nowChi port.area port.spring))

theorem stepPort_correct (h : ℝ) (old now : Field) (site : CubicSite) :
    stepPort h (readPort old now site) =
      ((next h old now).psi site, (next h old now).chi site) := by
  rfl

theorem wedge_site_congr (q q' : Field) (site : CubicSite)
    (hp : q.psi site = q'.psi site) (hc : q.chi site = q'.chi site) :
    W q site = W q' site := by
  simp only [W, hp, hc]

theorem lap_site_congr (f g : CubicSite → C3) (site : CubicSite)
    (hc : f site = g site)
    (hn : ∀ d : C19Neighbor,
      f (infiniteGeometry.neighbor site d) =
        g (infiniteGeometry.neighbor site d)) :
    lap f site = lap g site := by
  funext j
  change scalarC19Laplacian infiniteGeometry (fun t => f t j) site =
    scalarC19Laplacian infiniteGeometry (fun t => g t j) site
  unfold scalarC19Laplacian
  apply Finset.sum_congr rfl
  intro d _
  dsimp only
  rw [congrFun hc j, congrFun (hn d) j]

/-- Equality at the previous target site and throughout the current closed
19-point target neighborhood forces equality of both next field vectors. -/
theorem next_locality
    (h : ℝ) (old now old' now' : Field) (site : CubicSite)
    (holdpsi : old.psi site = old'.psi site)
    (holdchi : old.chi site = old'.chi site)
    (hnowpsi : now.psi site = now'.psi site)
    (hnowchi : now.chi site = now'.chi site)
    (hneipsi : ∀ d : C19Neighbor,
      now.psi (infiniteGeometry.neighbor site d) =
        now'.psi (infiniteGeometry.neighbor site d))
    (hneichi : ∀ d : C19Neighbor,
      now.chi (infiniteGeometry.neighbor site d) =
        now'.chi (infiniteGeometry.neighbor site d)) :
    (next h old now).psi site = (next h old' now').psi site ∧
    (next h old now).chi site = (next h old' now').chi site := by
  have hWcenter := wedge_site_congr now now' site hnowpsi hnowchi
  have hWneighbor (d : C19Neighbor) :
      W now (infiniteGeometry.neighbor site d) =
        W now' (infiniteGeometry.neighbor site d) :=
    wedge_site_congr now now' _ (hneipsi d) (hneichi d)
  have harea : areaLap now site = areaLap now' site :=
    lap_site_congr (W now) (W now') site hWcenter hWneighbor
  have hlapchi : lap now.chi site = lap now'.chi site :=
    lap_site_congr now.chi now'.chi site hnowchi hneichi
  have hgP : gradP now site = gradP now' site := by
    simp only [gradP, hnowpsi, hnowchi, harea]
  have hgC : gradC now site = gradC now' site := by
    simp only [gradC, hnowpsi, hnowchi, harea, hlapchi]
  constructor
  · change advance h (old.psi site) (now.psi site) (gradP now site) =
      advance h (old'.psi site) (now'.psi site) (gradP now' site)
    rw [holdpsi, hnowpsi, hgP]
  · change advance h (old.chi site) (now.chi site) (gradC now site) =
      advance h (old'.chi site) (now'.chi site) (gradC now' site)
    rw [holdchi, hnowchi, hgC]

#print axioms next_locality
#print axioms stepPort_correct

end C19DeterministicRuntime
