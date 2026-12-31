use c19_deterministic_runtime::runtime::{Capability, Op, Policy, run};

fn main() {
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
    let result = run(&program, &[3, 5], &Policy::deny_all(), 16)
        .expect("the fixed example program must run");
    for entry in result.trace {
        println!("{entry:?}");
    }
}
