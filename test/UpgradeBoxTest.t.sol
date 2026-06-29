//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {BoxV1} from "../src/BoxV1.sol";
import {BoxV2} from "../src/BoxV2.sol";
import {DeployBox} from "../script/DepolyBox.s.sol";
import {UpgradeBox} from "../script/UpgradeBox.s.sol";

contract BoxTest is Test {
    DeployBox public deployer;
    UpgradeBox public upgrader;
    address public proxy;
    address public owner;

    function setUp() public {
        deployer = new DeployBox();
        upgrader = new UpgradeBox();
        owner = makeAddr("owner");

        vm.prank(owner);
        proxy = deployer.deploybox();
    }

    function testProxyStartAsV1() public view {
        uint256 expectedVersion = 1;
        assertEq(BoxV1(proxy).version(), expectedVersion);
    }

    function testUpgrades() public {
        BoxV2 newBox = new BoxV2();

        // Upgrade directly without going through the script
        vm.prank(owner);
        BoxV1(proxy).upgradeToAndCall(address(newBox), "");

        uint256 expectedVersion = 2;
        assertEq(BoxV2(proxy).version(), expectedVersion);
    }

    function testUpgradePreservesStorage() public {
        BoxV1(proxy).setNumber(42);
        assertEq(BoxV1(proxy).getNumber(), 42);

        BoxV2 newBox = new BoxV2();

        vm.prank(owner);
        BoxV1(proxy).upgradeToAndCall(address(newBox), "");

        assertEq(BoxV2(proxy).getNumber(), 42);
    }
}
