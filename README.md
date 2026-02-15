# RareSkills Week 5 Homework

Zero-Knowledge Proof verification contracts using EVM precompiles on the alt_bn128 (bn128) elliptic curve.

## Problem 1: Rational Numbers

**Contract:** `src/RationalNumbers.sol`

Verifies the claim "I know two rational numbers that add up to `num/den`" using elliptic curve point commitments.

- Prover provides two EC points `A = a*G` and `B = b*G`
- Verifier checks `A + B == (num/den) * G`
- Modular inverse computed via Fermat's Little Theorem: `den^(-1) = den^(curveOrder - 2) mod curveOrder`

### Test Results (7 tests)

| Test | Description | Result |
|------|-------------|--------|
| `test_OneQuarterPlusThreeQuarters` | 1/4 + 3/4 = 1/1 | PASS |
| `test_OneThirdPlusOneSixth` | 1/3 + 1/6 = 1/2 | PASS |
| `test_TwoSeventhsPlusThreeSevenths` | 2/7 + 3/7 = 5/7 | PASS |
| `test_WrongAnswerReturnsFalse` | 1/4 + 3/4 != 1/2 | PASS |
| `test_IntegerAddition` | 3 + 5 = 8/1 | PASS |
| `test_ecAddGPlusG` | G + G == 2*G | PASS |
| `test_ecMultiplyGBy2` | 2*G via ecMultiply | PASS |

## Problem 2: Matrix Multiplication

**Contract:** `src/MatrixMultiplication.sol`

Verifies `M * s == o` where M is an n x n matrix of scalars, s is an n x 1 vector of EC points, and o is an n x 1 vector of expected scalar results.

- For each row i: computes `sum(matrix[i*n+j] * s[j])` using EC scalar multiplication and point addition
- Compares against `o[i] * G`
- Validates input dimensions and reverts on mismatch

### Test Results (10 tests)

| Test | Description | Result |
|------|-------------|--------|
| `test_IdentityMatrix3x3` | Identity * [2,3,5] = [2,3,5] | PASS |
| `test_HomeworkExample_AllOnes` | [[1,2,3],[4,5,6],[7,8,9]] * [1,1,1] = [6,15,24] | PASS |
| `test_HomeworkExample_234` | [[1,2,3],[4,5,6],[7,8,9]] * [2,3,4] = [20,47,74] | PASS |
| `test_WrongOutputReturnsFalse` | Wrong output returns false | PASS |
| `test_2x2Matrix` | 2x2 matrix multiplication | PASS |
| `test_1x1Matrix` | 1x1 matrix multiplication | PASS |
| `test_RevertOnEmptyMatrix` | Reverts on empty input | PASS |
| `test_RevertOnDimensionMismatch` | Reverts on dimension mismatch | PASS |
| `testFuzz_30x30Matrix` | 256 fuzz runs, random 30x30 | PASS |
| `testFuzz_40x40Matrix` | 256 fuzz runs, random 40x40 | PASS |
| `testFuzz_50x50Matrix` | 256 fuzz runs, random 50x50 | PASS |

### Gas Benchmarks (Fuzz Tests)

| Matrix Size | Avg Gas | On-chain Feasible (30M limit)? |
|-------------|---------|-------------------------------|
| 30 x 30 | ~15.8M | Yes |
| 40 x 40 | ~29.3M | Borderline |
| 50 x 50 | ~48.3M | No |

## EVM Precompiles Used

| Address | Precompile | Purpose |
|---------|-----------|---------|
| `0x05` | modExp | Modular exponentiation (for field inverse) |
| `0x06` | ecAdd | Elliptic curve point addition on alt_bn128 |
| `0x07` | ecMul | Elliptic curve scalar multiplication on alt_bn128 |

## How to Run

```shell
forge build
forge test -vv
```
