# C19 Deterministic Runtime

Research question: can computation derived from the unchanged C19 two-field
action be placed inside a replayable runtime whose external effects remain
under explicit human control?

This is a **runtime experiment**, not an operating system, an intelligent
agent, or evidence that the C19 action is the source code of the universe.
Determinism makes a run reproducible from recorded inputs. It does not by
itself make decisions safe.

## Why Rust and Lean?

The first executable is Rust rather than C or C++. It gives the small control
boundary checked arithmetic, explicit state, and memory safety without a
garbage collector. Lean is the source of mathematical claims about the native
action. C/C++ may later be used for a separately tested numerical backend;
it is not needed to establish the first control boundary.

## What runs today

- `src/runtime.rs` is a four-register deterministic instruction machine.
  Programs have explicit inputs, bounded instruction fuel, checked integer
  arithmetic, and a complete trace. A program can **propose** a write or
  network action, but cannot perform I/O. A separately supplied policy records
  whether each proposal would be permitted. No external effect executor exists.
- `src/c19_handoff.rs` computes one prepared, exact, first-step C19 wave
  product using the six face and twelve edge weights. It reproduces the
  pinned-action result `psi_next(receiver,0) = -4 h² x y / 19` and
  `chi_next(receiver,0) = 4 h² x` for integer `h,x,y` when intermediate
  arithmetic fits. The runtime exposes this as `C19FirstProduct`, returning
  the reduced rational numerator and denominator. This is **one prepared
  handoff**, not a NAND gate or universal computer.

```text
cargo test
cargo run
```

The demo uses `h=2`, `x=3`, `y=5`, obtains `-240/19`, and records a denied
write proposal. The chosen integers are a software example, not a calibrated
physical time step.

## Evidence ladder

1. **Current:** Lean proves the exact positive-receiver response after two
   native updates of an explicit prepared state. It derives the weighted
   transport, the receiver's relaxing chi value, and
   `psi₂ = (32/361) h⁴ x y z_live`, where
   `z_live = z[1-h²(48+3z¹⁰/19⁸)]`. The earlier first-step Rust handoff
   remains independently tested. Exact-fraction replay gives an ideal
   external AND readout for four prepared Boolean cases, with severe
   attenuation and no substrate output restoration. See
   [EXPERIMENT_01.md](EXPERIMENT_01.md) and [LEAN_STATUS.md](LEAN_STATUS.md).
   Arbitrary-history Rust/Lean equivalence is not established.
2. **Direct chaining control:** exact-fraction evolution through a third
   step shows a third-site wave without new writes, but the proposed middle
   `psi₂` output does not determine that wave. With middle `psi₂=0`, the
   third site can still have nonzero `psi₀`. See
   [EXPERIMENT_02.md](EXPERIMENT_02.md). Find a native local-state encoding
   with output isolation, restoration, fan-out, and a composable truth table.
   A six-site, two-layer snapshot reproduces the next Ψ vector for the
   tested preparation but gives the wrong χ. The full target neighborhood
   reproduces both; see [EXPERIMENT_03.md](EXPERIMENT_03.md). Natural
   recurrence of a complete port remains open. A longer untouched trace
   finds a fading leading pulse and no early full-state shape recurrence
   for the tested preparation; see [EXPERIMENT_04.md](EXPERIMENT_04.md).
3. Derive retained memory, branching, and a finite program interpreter on
   one evolving substrate. Record where externally prepared inputs enter.
4. Run an adaptive task through the controlled runtime. Specify its input,
   state, objective, and permitted effects before calling it intelligent.
5. Verify the effect boundary independently. Real devices, humans, and
   hardware require additional controls beyond deterministic execution.

The older `computational_universe` calculator uses scalar-chi equations
different from this pinned two-vector action. Its results are leads and
controls, not imports. See [PROVENANCE.md](PROVENANCE.md).

## Reproducibility and limits

The runtime has no system clock, random source, file access, or network
access. Its trace is identical for equal program, inputs, policy, and fuel
in the tested execution model. Integer overflow and exhausted fuel trap.
It does not isolate hostile native code, prove a compiler or CPU correct,
replay unrecorded external inputs, or enforce policy outside this process.
The policy decision is simulated; no side effects are authorized by this
prototype.

No LeanPool submission or intelligence safety claim is made here.

The Lean package is pinned to the same C19Core commit as the runtime source.
Build it with `lake build C19DeterministicRuntime` in the shared C19Workspace
Lean environment; CI also builds the pinned package.
