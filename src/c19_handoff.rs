//! Exact integer-input control for the first native multiplication handoff.
//! This follows C19Core's directed 18-neighbor stencil and the prepared
//! source/receiver of LeanLanglandDerivation.Stage20NativeWaveProduct.
//! It is not a general field simulator or a logic gate.

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum Error {
    Overflow,
    ZeroDenominator,
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct Ratio {
    pub numerator: i128,
    pub denominator: i128,
}

impl Ratio {
    pub fn new(mut numerator: i128, mut denominator: i128) -> Result<Self, Error> {
        if denominator == 0 {
            return Err(Error::ZeroDenominator);
        }
        if denominator < 0 {
            numerator = numerator.checked_neg().ok_or(Error::Overflow)?;
            denominator = denominator.checked_neg().ok_or(Error::Overflow)?;
        }
        let mut a = numerator.checked_abs().ok_or(Error::Overflow)?;
        let mut b = denominator;
        while b != 0 {
            let remainder = a % b;
            a = b;
            b = remainder;
        }
        Ok(Self {
            numerator: numerator / a,
            denominator: denominator / a,
        })
    }
}

type Site = [i32; 3];
const SOURCE: Site = [0, 0, 0];
const RECEIVER: Site = [1, 0, 0];

// Exact C19Core Geometry.lean order: six faces (weight 2), twelve edges (weight 1).
const NEIGHBORS: [(Site, i128); 18] = [
    ([1, 0, 0], 2),
    ([-1, 0, 0], 2),
    ([0, 1, 0], 2),
    ([0, -1, 0], 2),
    ([0, 0, 1], 2),
    ([0, 0, -1], 2),
    ([-1, -1, 0], 1),
    ([-1, 1, 0], 1),
    ([1, -1, 0], 1),
    ([1, 1, 0], 1),
    ([-1, 0, -1], 1),
    ([-1, 0, 1], 1),
    ([1, 0, -1], 1),
    ([1, 0, 1], 1),
    ([0, -1, -1], 1),
    ([0, -1, 1], 1),
    ([0, 1, -1], 1),
    ([0, 1, 1], 1),
];

fn sparse_laplacian_at_receiver(source_value: i128) -> Result<i128, Error> {
    let mut total = 0_i128;
    for (offset, weight) in NEIGHBORS {
        let neighbor = [
            RECEIVER[0] + offset[0],
            RECEIVER[1] + offset[1],
            RECEIVER[2] + offset[2],
        ];
        let value = if neighbor == SOURCE { source_value } else { 0 };
        total = total
            .checked_sub(weight.checked_mul(value).ok_or(Error::Overflow)?)
            .ok_or(Error::Overflow)?;
    }
    Ok(total)
}

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct FirstHandoff {
    pub area_laplacian_middle: i128,
    pub chi_next_0: Ratio,
    pub psi_next_0: Ratio,
}

/// Equal Cauchy layers; background chi_2 = 19; source chi_0=x, psi_2=y.
/// `h`, `x`, and `y` are exact integers. The receiver starts empty in
/// chi_0 and psi_0. All arithmetic is checked before producing a result.
pub fn first_handoff(h: i128, x: i128, y: i128) -> Result<FirstHandoff, Error> {
    let area_source_middle = x.checked_mul(y).ok_or(Error::Overflow)?;
    let area_lap = sparse_laplacian_at_receiver(area_source_middle)?;
    let chi_lap = sparse_laplacian_at_receiver(x)?;
    let h2 = h.checked_mul(h).ok_or(Error::Overflow)?;

    // C19Core's adjoint at receiver: adj(chi, areaLap)_0 = -chi_2 * areaLap_1.
    let adj0 = (-19_i128).checked_mul(area_lap).ok_or(Error::Overflow)?;
    let psi_numerator = h2
        .checked_mul(-2)
        .and_then(|v| v.checked_mul(adj0))
        .ok_or(Error::Overflow)?;
    let chi_numerator = h2
        .checked_mul(-2)
        .and_then(|v| v.checked_mul(chi_lap))
        .ok_or(Error::Overflow)?;
    Ok(FirstHandoff {
        area_laplacian_middle: area_lap,
        psi_next_0: Ratio::new(psi_numerator, 19 * 19)?,
        chi_next_0: Ratio::new(chi_numerator, 1)?,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn stencil_has_exact_native_weights() {
        assert_eq!(NEIGHBORS.len(), 18);
        assert_eq!(NEIGHBORS.iter().map(|(_, w)| w).sum::<i128>(), 24);
        assert_eq!(sparse_laplacian_at_receiver(1), Ok(-2));
    }

    #[test]
    fn native_handoff_matches_stage20() {
        let result = first_handoff(2, 3, 5).unwrap();
        assert_eq!(result.area_laplacian_middle, -30);
        assert_eq!(result.chi_next_0, Ratio::new(48, 1).unwrap());
        assert_eq!(result.psi_next_0, Ratio::new(-240, 19).unwrap());
    }

    #[test]
    fn zero_and_sign_cases() {
        assert_eq!(
            first_handoff(0, 3, 5).unwrap().psi_next_0,
            Ratio::new(0, 1).unwrap()
        );
        assert_eq!(
            first_handoff(1, -2, 3).unwrap().psi_next_0,
            Ratio::new(24, 19).unwrap()
        );
    }

    #[test]
    fn overflow_is_a_deterministic_error() {
        assert_eq!(first_handoff(i128::MAX, 1, 1), Err(Error::Overflow));
    }
}
