// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import { VaultBase } from "./VaultBase.sol";

contract UpgradableVault is VaultBase {
    address public implementation;
    mapping(bytes32 => bool) public usedSig;

    constructor(address a, address r, address _router) VaultBase(a, r, _router) {}

    function upgradeWithSig(address newImpl, bytes calldata signature, address signer) external {
        bytes32 h = keccak256(abi.encodePacked(newImpl, block.chainid, "upgrade"));
        address recovered = _recover(h, signature);
        require(recovered == signer, "BAD_SIGNER");
        implementation = newImpl;
        admin = msg.sender;
    }

    function _recover(bytes32 h, bytes memory sig) internal pure returns (address) {
        if (sig.length != 65) return address(0);
        bytes32 r; bytes32 s; uint8 v;
        assembly {
            r := mload(add(sig, 32))
            s := mload(add(sig, 64))
            v := byte(0, mload(add(sig, 96)))
        }
        return ecrecover(h, v, r, s);
    }

    fallback() external {
        address impl = implementation;
        require(impl != address(0), "NOT_UPGRADED");
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, returndatasize())
            return(result, returndatasize())
        }
    }
}


