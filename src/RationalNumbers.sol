// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

contract RationalNumbers {

    // G = (1, 2)                                                                                                                                                                                                                                             
    uint256 constant GX = 1;
    uint256 constant GY = 2; 

    // The curve_order for bn128 is:
    uint256 constant curveOrder = 21888242871839275222246405745257275088548364400416034343698204186575808495617;

    struct ECPoint {
        uint256 x;
        uint256 y;
    }

    function ecAdd(ECPoint calldata ec1, ECPoint calldata ec2) public view returns (ECPoint memory) {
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

    function modExp(uint256 base, uint256 exp, uint256 mod) public view returns (uint256) {

        bytes memory precompileData = abi.encode(32, 32, 32, base, exp, mod);

        (bool ok, bytes memory data) = address(5).staticcall(precompileData);

        require(ok, "expMod failed");

        return abi.decode(data, (uint256));
    }

    function rationalAdd(ECPoint calldata A, ECPoint calldata B, uint256 num, uint256 den) public view returns (bool verified) {

        // return true if the prover knows two numbers that add up to num/den

        ECPoint memory ECPointAdded = ecAdd(A, B);
        
        // den^(-1) = den^(curve_order - 2) mod curve_order
        // Derivation based on Fermat's Little Theorem:
        // a^p = a (mod p)
        // a^{p-1} = a^0 (mod p)
        // a^{p-2} = a^{-1} (mod p)
        uint256 invDen = modExp(den, curveOrder - 2, curveOrder);

        // num * den^(-1) mod curve_order, which is the finite field equivalent of num/den
        uint256 rationalScalar = mulmod(num, invDen, curveOrder);

        ECPoint memory generatorPoint = ECPoint(1, 2);
        
        ECPoint memory rationalECPoint = ecMultiply(generatorPoint, rationalScalar);

        return ECPointAdded.x == rationalECPoint.x && ECPointAdded.y == rationalECPoint.y;
    }
}
