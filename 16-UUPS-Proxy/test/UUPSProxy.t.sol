// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Test} from "forge-std/Test.sol";
import {BoxV1} from "../src/BoxV1.sol";
import {BoxV2} from "../src/BoxV2.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract UUPSProxyTest is Test {
    BoxV1 public boxV1;
    ERC1967Proxy public proxy;
    address public outsider = makeAddr("outsider");

    function setUp() public {
        boxV1 = new BoxV1();
        bytes memory data = abi.encodeWithSignature("initialize(uint256)", 42);
        proxy = new ERC1967Proxy(address(boxV1), data);
    }

    function testSetValueThroughProxy() public {
        assertEq(BoxV1(address(proxy)).number(), 42);
        BoxV1(address(proxy)).setNumber(100);
        assertEq(BoxV1(address(proxy)).number(), 100);
    }

    function testUpgradeToV2KeepsProxyAddressAndValue() public {
        BoxV1(address(proxy)).setNumber(100);
        address proxyAddress = address(proxy);
        BoxV2 boxV2 = new BoxV2();
        BoxV1(address(proxy)).upgradeTo(address(boxV2));
        assertEq(address(proxy), proxyAddress);
        assertEq(BoxV2(address(proxy)).number(), 100);
    }

    function testNewIncrementFunctionAfterUpgrade() public {
        BoxV1(address(proxy)).setNumber(100);
        BoxV2 boxV2 = new BoxV2();
        BoxV1(address(proxy)).upgradeTo(address(boxV2));
        BoxV2(address(proxy)).increment();
        assertEq(BoxV2(address(proxy)).number(), 101);
    }

    function testIncrementNotAvailableInV1() public {
        (bool success,) = address(proxy).call(abi.encodeWithSignature("increment()"));
        assertFalse(success);
    }

    function testNonOwnerCannotUpgrade() public {
        BoxV2 boxV2 = new BoxV2();
        vm.prank(outsider);
        vm.expectRevert("Ownable: caller is not the owner");
        BoxV1(address(proxy)).upgradeTo(address(boxV2));
    }
}
