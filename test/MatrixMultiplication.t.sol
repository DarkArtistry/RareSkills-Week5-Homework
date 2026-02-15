// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MatrixMultiplication.sol";

contract MatrixMultiplicationTest is Test {
    MatrixMultiplication public mm;

    uint256 constant CURVE_ORDER = 21888242871839275222246405745257275088548364400416034343698204186575808495617;

    function setUp() public {
        mm = new MatrixMultiplication();
    }

    // Helper: multiply generator G=(1,2) by scalar using ecMul precompile
    function ecMulG(uint256 scalar) internal view returns (uint256, uint256) {
        (bool ok, bytes memory data) = address(7).staticcall(abi.encode(uint256(1), uint256(2), scalar));
        require(ok, "ecMul failed");
        return abi.decode(data, (uint256, uint256));
    }

    // Helper: build ECPoint array from scalars (s[i] = scalar[i] * G)
    function buildECPoints(uint256[] memory scalars) internal view returns (MatrixMultiplication.ECPoint[] memory) {
        MatrixMultiplication.ECPoint[] memory points = new MatrixMultiplication.ECPoint[](scalars.length);
        for (uint256 i = 0; i < scalars.length; i++) {
            (uint256 x, uint256 y) = ecMulG(scalars[i]);
            points[i] = MatrixMultiplication.ECPoint(x, y);
        }
        return points;
    }

    // Test: 3x3 identity matrix * [2, 3, 5] = [2, 3, 5]
    function test_IdentityMatrix3x3() public view {
        uint256[] memory matrix = new uint256[](9);
        // Identity matrix: [[1,0,0],[0,1,0],[0,0,1]]
        matrix[0] = 1; matrix[1] = 0; matrix[2] = 0;
        matrix[3] = 0; matrix[4] = 1; matrix[5] = 0;
        matrix[6] = 0; matrix[7] = 0; matrix[8] = 1;

        uint256[] memory scalars = new uint256[](3);
        scalars[0] = 2; scalars[1] = 3; scalars[2] = 5;
        MatrixMultiplication.ECPoint[] memory s = buildECPoints(scalars);

        uint256[] memory o = new uint256[](3);
        o[0] = 2; o[1] = 3; o[2] = 5;

        bool result = mm.matmul(matrix, 3, s, o);
        assertTrue(result, "Identity * [2,3,5] should equal [2,3,5]");
    }

    // Test: homework example [[1,2,3],[4,5,6],[7,8,9]] * [P,Q,R]
    // Using scalars [1,1,1] so P=Q=R=G
    // Row 0: 1*1 + 2*1 + 3*1 = 6
    // Row 1: 4*1 + 5*1 + 6*1 = 15
    // Row 2: 7*1 + 8*1 + 9*1 = 24
    function test_HomeworkExample_AllOnes() public view {
        uint256[] memory matrix = new uint256[](9);
        matrix[0] = 1; matrix[1] = 2; matrix[2] = 3;
        matrix[3] = 4; matrix[4] = 5; matrix[5] = 6;
        matrix[6] = 7; matrix[7] = 8; matrix[8] = 9;

        uint256[] memory scalars = new uint256[](3);
        scalars[0] = 1; scalars[1] = 1; scalars[2] = 1;
        MatrixMultiplication.ECPoint[] memory s = buildECPoints(scalars);

        uint256[] memory o = new uint256[](3);
        o[0] = 6; o[1] = 15; o[2] = 24;

        bool result = mm.matmul(matrix, 3, s, o);
        assertTrue(result, "[[1,2,3],[4,5,6],[7,8,9]] * [1,1,1] should equal [6,15,24]");
    }

    // Test: [[1,2,3],[4,5,6],[7,8,9]] * [2,3,4]
    // Row 0: 1*2 + 2*3 + 3*4 = 2+6+12 = 20
    // Row 1: 4*2 + 5*3 + 6*4 = 8+15+24 = 47
    // Row 2: 7*2 + 8*3 + 9*4 = 14+24+36 = 74
    function test_HomeworkExample_234() public view {
        uint256[] memory matrix = new uint256[](9);
        matrix[0] = 1; matrix[1] = 2; matrix[2] = 3;
        matrix[3] = 4; matrix[4] = 5; matrix[5] = 6;
        matrix[6] = 7; matrix[7] = 8; matrix[8] = 9;

        uint256[] memory scalars = new uint256[](3);
        scalars[0] = 2; scalars[1] = 3; scalars[2] = 4;
        MatrixMultiplication.ECPoint[] memory s = buildECPoints(scalars);

        uint256[] memory o = new uint256[](3);
        o[0] = 20; o[1] = 47; o[2] = 74;

        bool result = mm.matmul(matrix, 3, s, o);
        assertTrue(result, "[[1,2,3],[4,5,6],[7,8,9]] * [2,3,4] should equal [20,47,74]");
    }

    // Test: wrong output should return false
    function test_WrongOutputReturnsFalse() public view {
        uint256[] memory matrix = new uint256[](9);
        matrix[0] = 1; matrix[1] = 0; matrix[2] = 0;
        matrix[3] = 0; matrix[4] = 1; matrix[5] = 0;
        matrix[6] = 0; matrix[7] = 0; matrix[8] = 1;

        uint256[] memory scalars = new uint256[](3);
        scalars[0] = 2; scalars[1] = 3; scalars[2] = 5;
        MatrixMultiplication.ECPoint[] memory s = buildECPoints(scalars);

        uint256[] memory o = new uint256[](3);
        o[0] = 99; o[1] = 3; o[2] = 5; // wrong first element

        bool result = mm.matmul(matrix, 3, s, o);
        assertFalse(result, "Wrong output should return false");
    }

    // Test: 2x2 matrix [[3,1],[2,4]] * [5,7] = [3*5+1*7, 2*5+4*7] = [22, 38]
    function test_2x2Matrix() public view {
        uint256[] memory matrix = new uint256[](4);
        matrix[0] = 3; matrix[1] = 1;
        matrix[2] = 2; matrix[3] = 4;

        uint256[] memory scalars = new uint256[](2);
        scalars[0] = 5; scalars[1] = 7;
        MatrixMultiplication.ECPoint[] memory s = buildECPoints(scalars);

        uint256[] memory o = new uint256[](2);
        o[0] = 22; o[1] = 38;

        bool result = mm.matmul(matrix, 2, s, o);
        assertTrue(result, "[[3,1],[2,4]] * [5,7] should equal [22,38]");
    }

    // Test: 1x1 matrix [6] * [3] = [18]
    function test_1x1Matrix() public view {
        uint256[] memory matrix = new uint256[](1);
        matrix[0] = 6;

        uint256[] memory scalars = new uint256[](1);
        scalars[0] = 3;
        MatrixMultiplication.ECPoint[] memory s = buildECPoints(scalars);

        uint256[] memory o = new uint256[](1);
        o[0] = 18;

        bool result = mm.matmul(matrix, 1, s, o);
        assertTrue(result, "[6] * [3] should equal [18]");
    }

    // Test: empty matrix should revert
    function test_RevertOnEmptyMatrix() public {
        uint256[] memory matrix = new uint256[](0);
        MatrixMultiplication.ECPoint[] memory s = new MatrixMultiplication.ECPoint[](0);
        uint256[] memory o = new uint256[](0);

        vm.expectRevert("Length Error");
        mm.matmul(matrix, 0, s, o);
    }

    // Test: mismatched dimensions should revert
    function test_RevertOnDimensionMismatch() public {
        uint256[] memory matrix = new uint256[](4); // 2x2
        MatrixMultiplication.ECPoint[] memory s = new MatrixMultiplication.ECPoint[](3); // 3 elements - mismatch
        uint256[] memory o = new uint256[](2);

        vm.expectRevert("Length Not N Error");
        mm.matmul(matrix, 2, s, o);
    }

    // Fuzz test: 30x30 matrix with random values, seeded from a single fuzzed uint256
    function testFuzz_30x30Matrix(uint256 seed) public view {
        uint256 n = 30;

        // Generate random matrix values and scalars from the seed
        uint256[] memory matrix = new uint256[](n * n);
        uint256[] memory scalars = new uint256[](n);

        for (uint256 i = 0; i < n * n; i++) {
            seed = uint256(keccak256(abi.encode(seed, i)));
            matrix[i] = (seed % 100) + 1; // values 1-100
        }

        for (uint256 i = 0; i < n; i++) {
            seed = uint256(keccak256(abi.encode(seed, n * n + i)));
            scalars[i] = (seed % 100) + 1; // values 1-100
        }

        // Build EC points: s[i] = scalars[i] * G
        MatrixMultiplication.ECPoint[] memory s = buildECPoints(scalars);

        // Compute expected output: o[i] = sum(matrix[i*n+j] * scalars[j]) mod curveOrder
        uint256[] memory o = new uint256[](n);
        for (uint256 i = 0; i < n; i++) {
            uint256 rowSum = 0;
            for (uint256 j = 0; j < n; j++) {
                rowSum = addmod(rowSum, mulmod(matrix[i * n + j], scalars[j], CURVE_ORDER), CURVE_ORDER);
            }
            o[i] = rowSum;
        }

        bool result = mm.matmul(matrix, n, s, o);
        assertTrue(result, "Fuzz 30x30 matmul should verify");
    }

    // Fuzz test: 40x40 matrix
    function testFuzz_40x40Matrix(uint256 seed) public view {
        uint256 n = 40;

        uint256[] memory matrix = new uint256[](n * n);
        uint256[] memory scalars = new uint256[](n);

        for (uint256 i = 0; i < n * n; i++) {
            seed = uint256(keccak256(abi.encode(seed, i)));
            matrix[i] = (seed % 100) + 1;
        }

        for (uint256 i = 0; i < n; i++) {
            seed = uint256(keccak256(abi.encode(seed, n * n + i)));
            scalars[i] = (seed % 100) + 1;
        }

        MatrixMultiplication.ECPoint[] memory s = buildECPoints(scalars);

        uint256[] memory o = new uint256[](n);
        for (uint256 i = 0; i < n; i++) {
            uint256 rowSum = 0;
            for (uint256 j = 0; j < n; j++) {
                rowSum = addmod(rowSum, mulmod(matrix[i * n + j], scalars[j], CURVE_ORDER), CURVE_ORDER);
            }
            o[i] = rowSum;
        }

        bool result = mm.matmul(matrix, n, s, o);
        assertTrue(result, "Fuzz 40x40 matmul should verify");
    }

    // Fuzz test: 50x50 matrix
    function testFuzz_50x50Matrix(uint256 seed) public view {
        uint256 n = 50;

        uint256[] memory matrix = new uint256[](n * n);
        uint256[] memory scalars = new uint256[](n);

        for (uint256 i = 0; i < n * n; i++) {
            seed = uint256(keccak256(abi.encode(seed, i)));
            matrix[i] = (seed % 100) + 1;
        }

        for (uint256 i = 0; i < n; i++) {
            seed = uint256(keccak256(abi.encode(seed, n * n + i)));
            scalars[i] = (seed % 100) + 1;
        }

        MatrixMultiplication.ECPoint[] memory s = buildECPoints(scalars);

        uint256[] memory o = new uint256[](n);
        for (uint256 i = 0; i < n; i++) {
            uint256 rowSum = 0;
            for (uint256 j = 0; j < n; j++) {
                rowSum = addmod(rowSum, mulmod(matrix[i * n + j], scalars[j], CURVE_ORDER), CURVE_ORDER);
            }
            o[i] = rowSum;
        }

        bool result = mm.matmul(matrix, n, s, o);
        assertTrue(result, "Fuzz 50x50 matmul should verify");
    }
}
