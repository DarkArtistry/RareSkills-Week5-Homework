// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

contract MatrixMultiplication {

    // G = (1, 2)                                                                                                                                                                                                                                             
    uint256 constant GX = 1;
    uint256 constant GY = 2; 

    // The curve_order for bn128 is:
    uint256 constant curveOrder = 21888242871839275222246405745257275088548364400416034343698204186575808495617;

    struct ECPoint {
        uint256 x;
        uint256 y;
    }

    function ecAdd(ECPoint memory ec1, ECPoint memory ec2) public view returns (ECPoint memory) {
        bytes memory payload = abi.encode(ec1.x, ec1.y, ec2.x, ec2.y);

        (bool ok, bytes memory answer) = address(6).staticcall(payload);

        require(ok, "Something went wrong adding");

        (uint256 x, uint256 y) = abi.decode(answer, (uint256, uint256));

        return ECPoint(x, y);
    }

    function ecMultiply(ECPoint memory ec, uint256 scalar) public view returns (ECPoint memory) {
        bytes memory payload = abi.encode(ec.x, ec.y, scalar);

        (bool ok, bytes memory answer) = address(7).staticcall(payload);

        require(ok, "Something went wrong multiplying");

        (uint256 x, uint256 y) = abi.decode(answer, (uint, uint));

        return ECPoint(x, y);
    }

    function matmul(uint256[] calldata matrix,
        uint256 n, // n x n for the matrix
        ECPoint[] calldata s, // n elements
        uint256[] calldata o // n elements
       ) public view returns (bool verified) {

        // revert if dimensions don't make sense or the matrices are empty
        bool nonZero = (matrix.length == 0 || s.length == 0 || o.length == 0 || n == 0);
        require(!nonZero, "Length Error");

        bool lengthNotN = (matrix.length != n * n || s.length != n || o.length != n);
        require(!lengthNotN, "Length Not N Error");

        // return true if Ms == o elementwise. You need to do n equality checks. If you're lazy, you can hardcode n to 3, but it is suggested that you do this with a for loop

        for (uint256 i = 0; i < n; i++) {
            // start with the first element of the row
            ECPoint memory sum = ecMultiply(s[0], matrix[i * n + 0]);
      
            // add remaining elements
            for (uint256 j = 1; j < n; j++) {
                ECPoint memory term = ecMultiply(s[j], matrix[i * n + j]);
                sum = ecAdd(sum, term);
            }
      
            // compare with o[i] * G
            ECPoint memory expected = ecMultiply(ECPoint(1, 2), o[i]);
      
            if (sum.x != expected.x || sum.y != expected.y) {
                return false;
            }
        }

        return true;
    }

    function modExp(uint256 base, uint256 exp, uint256 mod) public view returns (uint256) {

        bytes memory precompileData = abi.encode(32, 32, 32, base, exp, mod);

        (bool ok, bytes memory data) = address(5).staticcall(precompileData);

        require(ok, "expMod failed");

        return abi.decode(data, (uint256));
    }
}
