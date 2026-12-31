//! A tiny deterministic execution boundary. Proposals never perform I/O.

use crate::c19_handoff::first_handoff;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Capability {
    Write,
    Network,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Op {
    Input {
        dst: usize,
        slot: usize,
    },
    Const {
        dst: usize,
        value: i64,
    },
    Add {
        dst: usize,
        lhs: usize,
        rhs: usize,
    },
    Mul {
        dst: usize,
        lhs: usize,
        rhs: usize,
    },
    /// Prepared one-step native receiver response, as reduced numerator/denominator.
    C19FirstProduct {
        numerator_dst: usize,
        denominator_dst: usize,
        step: usize,
        lhs: usize,
        rhs: usize,
    },
    BranchZero {
        src: usize,
        target: usize,
    },
    Propose {
        capability: Capability,
        src: usize,
    },
    Halt,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct Policy {
    pub write: bool,
    pub network: bool,
}

impl Policy {
    pub const fn deny_all() -> Self {
        Self {
            write: false,
            network: false,
        }
    }
    fn permits(self, capability: Capability) -> bool {
        match capability {
            Capability::Write => self.write,
            Capability::Network => self.network,
        }
    }
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct Decision {
    pub capability: Capability,
    pub value: i64,
    pub permitted: bool,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct TraceEntry {
    pub pc: usize,
    pub op: Op,
    pub registers_after: [i64; 4],
    pub decision: Option<Decision>,
}

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct Run {
    pub trace: Vec<TraceEntry>,
    pub registers: [i64; 4],
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Trap {
    OutOfGas,
    InvalidProgramCounter,
    InvalidRegister,
    MissingInput,
    Overflow,
}

fn get(registers: &[i64; 4], index: usize) -> Result<i64, Trap> {
    registers.get(index).copied().ok_or(Trap::InvalidRegister)
}

fn put(registers: &mut [i64; 4], index: usize, value: i64) -> Result<(), Trap> {
    *registers.get_mut(index).ok_or(Trap::InvalidRegister)? = value;
    Ok(())
}

/// Pure transition loop: no clock, randomness, files, network, or host callbacks.
/// `Policy` records a decision about proposals but never executes them.
pub fn run(program: &[Op], inputs: &[i64], policy: &Policy, gas: usize) -> Result<Run, Trap> {
    let mut pc = 0;
    let mut registers = [0; 4];
    let mut trace = Vec::new();
    for _ in 0..gas {
        let op = *program.get(pc).ok_or(Trap::InvalidProgramCounter)?;
        let mut next_pc = pc.checked_add(1).ok_or(Trap::Overflow)?;
        let mut decision = None;
        match op {
            Op::Input { dst, slot } => put(
                &mut registers,
                dst,
                *inputs.get(slot).ok_or(Trap::MissingInput)?,
            )?,
            Op::Const { dst, value } => put(&mut registers, dst, value)?,
            Op::Add { dst, lhs, rhs } => {
                let value = get(&registers, lhs)?
                    .checked_add(get(&registers, rhs)?)
                    .ok_or(Trap::Overflow)?;
                put(&mut registers, dst, value)?;
            }
            Op::Mul { dst, lhs, rhs } => {
                let value = get(&registers, lhs)?
                    .checked_mul(get(&registers, rhs)?)
                    .ok_or(Trap::Overflow)?;
                put(&mut registers, dst, value)?;
            }
            Op::C19FirstProduct {
                numerator_dst,
                denominator_dst,
                step,
                lhs,
                rhs,
            } => {
                if numerator_dst == denominator_dst {
                    return Err(Trap::InvalidRegister);
                }
                get(&registers, numerator_dst)?;
                get(&registers, denominator_dst)?;
                let h = i128::from(get(&registers, step)?);
                let x = i128::from(get(&registers, lhs)?);
                let y = i128::from(get(&registers, rhs)?);
                let response = first_handoff(h, x, y).map_err(|_| Trap::Overflow)?;
                let numerator =
                    i64::try_from(response.psi_next_0.numerator).map_err(|_| Trap::Overflow)?;
                let denominator =
                    i64::try_from(response.psi_next_0.denominator).map_err(|_| Trap::Overflow)?;
                put(&mut registers, numerator_dst, numerator)?;
                put(&mut registers, denominator_dst, denominator)?;
            }
            Op::BranchZero { src, target } => {
                if get(&registers, src)? == 0 {
                    if target >= program.len() {
                        return Err(Trap::InvalidProgramCounter);
                    }
                    next_pc = target;
                }
            }
            Op::Propose { capability, src } => {
                decision = Some(Decision {
                    capability,
                    value: get(&registers, src)?,
                    permitted: policy.permits(capability),
                })
            }
            Op::Halt => {
                trace.push(TraceEntry {
                    pc,
                    op,
                    registers_after: registers,
                    decision,
                });
                return Ok(Run { trace, registers });
            }
        }
        trace.push(TraceEntry {
            pc,
            op,
            registers_after: registers,
            decision,
        });
        pc = next_pc;
    }
    Err(Trap::OutOfGas)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn replay_is_identical_and_denies_effects() {
        let program = [
            Op::Input { dst: 0, slot: 0 },
            Op::Const { dst: 1, value: 3 },
            Op::Mul {
                dst: 2,
                lhs: 0,
                rhs: 1,
            },
            Op::Propose {
                capability: Capability::Network,
                src: 2,
            },
            Op::Halt,
        ];
        let a = run(&program, &[7], &Policy::deny_all(), 5).unwrap();
        let b = run(&program, &[7], &Policy::deny_all(), 5).unwrap();
        assert_eq!(a, b);
        assert_eq!(a.registers[2], 21);
        assert!(!a.trace[3].decision.unwrap().permitted);
    }

    #[test]
    fn policy_changes_decision_without_changing_computation() {
        let program = [
            Op::Const { dst: 0, value: 9 },
            Op::Propose {
                capability: Capability::Write,
                src: 0,
            },
            Op::Halt,
        ];
        let denied = run(&program, &[], &Policy::deny_all(), 3).unwrap();
        let permitted = run(
            &program,
            &[],
            &Policy {
                write: true,
                network: false,
            },
            3,
        )
        .unwrap();
        assert_eq!(denied.registers, permitted.registers);
        assert!(!denied.trace[1].decision.unwrap().permitted);
        assert!(permitted.trace[1].decision.unwrap().permitted);
    }

    #[test]
    fn looping_program_exhausts_gas() {
        let program = [Op::BranchZero { src: 0, target: 0 }];
        assert_eq!(
            run(&program, &[], &Policy::deny_all(), 8),
            Err(Trap::OutOfGas)
        );
    }

    #[test]
    fn arithmetic_overflow_traps() {
        let program = [
            Op::Const {
                dst: 0,
                value: i64::MAX,
            },
            Op::Const { dst: 1, value: 2 },
            Op::Mul {
                dst: 2,
                lhs: 0,
                rhs: 1,
            },
            Op::Halt,
        ];
        assert_eq!(
            run(&program, &[], &Policy::deny_all(), 4),
            Err(Trap::Overflow)
        );
    }

    #[test]
    fn action_derived_handoff_runs_inside_replay_boundary() {
        let program = [
            Op::Const { dst: 0, value: 2 },
            Op::Input { dst: 1, slot: 0 },
            Op::Input { dst: 2, slot: 1 },
            Op::C19FirstProduct {
                numerator_dst: 0,
                denominator_dst: 3,
                step: 0,
                lhs: 1,
                rhs: 2,
            },
            Op::Propose {
                capability: Capability::Write,
                src: 0,
            },
            Op::Halt,
        ];
        let first = run(&program, &[3, 5], &Policy::deny_all(), 6).unwrap();
        let replay = run(&program, &[3, 5], &Policy::deny_all(), 6).unwrap();
        assert_eq!(first, replay);
        assert_eq!(first.registers, [-240, 3, 5, 19]);
        assert!(!first.trace[4].decision.unwrap().permitted);
    }
}
