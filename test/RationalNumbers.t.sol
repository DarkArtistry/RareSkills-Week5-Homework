// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/RationalNumbers.sol";

contract RationalNumbersTest is Test {
    RationalNumbers public rn;

    uint256 constant CURVE_ORDER = 21888242871839275222246405745257275088548364400416034343698204186575808495617;

    function setUp() public {
        rn = new RationalNumbers();
    }

    // Helper: multiply generator G=(1,2) by scalar using ecMul precompile
    function ecMulG(uint256 scalar) internal view returns (uint256, uint256) {
        (bool ok, bytes memory data) = address(7).staticcall(abi.encode(uint256(1), uint256(2), scalar));
        require(ok, "ecMul failed");
        return abi.decode(data, (uint256, uint256));
    }

    // Test: 1/4 + 3/4 = 1/1
    function test_OneQuarterPlusThreeQuarters() public view {
        // a = 1/4 in the field = 1 * inverse(4)
        uint256 inv4 = modExp(4, CURVE_ORDER - 2, CURVE_ORDER);
        uint256 a = mulmod(1, inv4, CURVE_ORDER);
        uint256 b = mulmod(3, inv4, CURVE_ORDER);

        (uint256 ax, uint256 ay) = ecMulG(a);
        (uint256 bx, uint256 by) = ecMulG(b);

        RationalNumbers.ECPoint memory A = RationalNumbers.ECPoint(ax, ay);
        RationalNumbers.ECPoint memory B = RationalNumbers.ECPoint(bx, by);

        // a + b = 1/4 + 3/4 = 4/4 = 1/1
        bool result = rn.rationalAdd(A, B, 1, 1);
        assertTrue(result, "1/4 + 3/4 should equal 1/1");
    }

    // Test: 1/3 + 1/6 = 1/2
    function test_OneThirdPlusOneSixth() public view {
        uint256 inv3 = modExp(3, CURVE_ORDER - 2, CURVE_ORDER);
        uint256 inv6 = modExp(6, CURVE_ORDER - 2, CURVE_ORDER);
        uint256 a = mulmod(1, inv3, CURVE_ORDER);
        uint256 b = mulmod(1, inv6, CURVE_ORDER);

        (uint256 ax, uint256 ay) = ecMulG(a);
        (uint256 bx, uint256 by) = ecMulG(b);

        RationalNumbers.ECPoint memory A = RationalNumbers.ECPoint(ax, ay);
        RationalNumbers.ECPoint memory B = RationalNumbers.ECPoint(bx, by);

        bool result = rn.rationalAdd(A, B, 1, 2);
        assertTrue(result, "1/3 + 1/6 should equal 1/2");
    }

    // Test: 2/7 + 3/7 = 5/7
    function test_TwoSeventhsPlusThreeSevenths() public view {
        uint256 inv7 = modExp(7, CURVE_ORDER - 2, CURVE_ORDER);
        uint256 a = mulmod(2, inv7, CURVE_ORDER);
        uint256 b = mulmod(3, inv7, CURVE_ORDER);

        (uint256 ax, uint256 ay) = ecMulG(a);
        (uint256 bx, uint256 by) = ecMulG(b);

        RationalNumbers.ECPoint memory A = RationalNumbers.ECPoint(ax, ay);
        RationalNumbers.ECPoint memory B = RationalNumbers.ECPoint(bx, by);

        bool result = rn.rationalAdd(A, B, 5, 7);
        assertTrue(result, "2/7 + 3/7 should equal 5/7");
    }

    // Test: wrong answer should return false
    function test_WrongAnswerReturnsFalse() public view {
        uint256 inv4 = modExp(4, CURVE_ORDER - 2, CURVE_ORDER);
        uint256 a = mulmod(1, inv4, CURVE_ORDER);
        uint256 b = mulmod(3, inv4, CURVE_ORDER);

        (uint256 ax, uint256 ay) = ecMulG(a);
        (uint256 bx, uint256 by) = ecMulG(b);

        RationalNumbers.ECPoint memory A = RationalNumbers.ECPoint(ax, ay);
        RationalNumbers.ECPoint memory B = RationalNumbers.ECPoint(bx, by);

        // 1/4 + 3/4 != 1/2
        bool result = rn.rationalAdd(A, B, 1, 2);
        assertFalse(result, "1/4 + 3/4 should not equal 1/2");
    }

    // Test: simple integers 3 + 5 = 8/1
    function test_IntegerAddition() public view {
        uint256 a = 3;
        uint256 b = 5;

        (uint256 ax, uint256 ay) = ecMulG(a);
        (uint256 bx, uint256 by) = ecMulG(b);

        RationalNumbers.ECPoint memory A = RationalNumbers.ECPoint(ax, ay);
        RationalNumbers.ECPoint memory B = RationalNumbers.ECPoint(bx, by);

        bool result = rn.rationalAdd(A, B, 8, 1);
        assertTrue(result, "3 + 5 should equal 8/1");
    }

    // Test: G + G should equal 2 * G
    function test_ecAddGPlusG() public view {
        RationalNumbers.ECPoint memory G1 = RationalNumbers.ECPoint(1, 2);
        RationalNumbers.ECPoint memory G2 = RationalNumbers.ECPoint(1, 2);

        RationalNumbers.ECPoint memory result = rn.ecAdd(G1, G2);

        // Independently compute 2 * G
        (uint256 expectedX, uint256 expectedY) = ecMulG(2);

        assertEq(result.x, expectedX, "ecAdd G+G x mismatch");
        assertEq(result.y, expectedY, "ecAdd G+G y mismatch");
    }

    // Test: 2 * G via ecMultiply should match G + G
    function test_ecMultiplyGBy2() public view {
        RationalNumbers.ECPoint memory G = RationalNumbers.ECPoint(1, 2);

        RationalNumbers.ECPoint memory result = rn.ecMultiply(G, 2);

        // Independently compute 2 * G
        (uint256 expectedX, uint256 expectedY) = ecMulG(2);

        assertEq(result.x, expectedX, "ecMultiply 2*G x mismatch");
        assertEq(result.y, expectedY, "ecMultiply 2*G y mismatch");
    }

    // Helper: modular exponentiation via precompile
    function modExp(uint256 base, uint256 exp, uint256 mod) internal view returns (uint256) {
        bytes memory precompileData = abi.encode(uint256(32), uint256(32), uint256(32), base, exp, mod);
        (bool ok, bytes memory data) = address(5).staticcall(precompileData);
        require(ok, "modExp failed");
        return abi.decode(data, (uint256));
    }
}
