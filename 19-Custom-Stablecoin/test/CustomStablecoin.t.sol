// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import "../src/CustomStableCoin.sol";
import "../src/StablecoinEngineV1.sol";
import "../src/StablecoinEngineV2.sol";
import "./mocks/MockWETH.sol";
import "./mocks/MockV3Aggregator.sol";

contract CustomStablecoinTest is Test {
    CustomStableCoin public stablecoin;
    MockWETH public weth;
    MockV3Aggregator public priceFeed;
    ERC1967Proxy public proxy;
    StablecoinEngineV1 public engine;
    address public user = makeAddr("user");
    address public treasury = makeAddr("treasury");

    function setUp() public {
        weth = new MockWETH();
        priceFeed = new MockV3Aggregator(8, 2000e8);
        stablecoin = new CustomStableCoin();
        StablecoinEngineV1 v1 = new StablecoinEngineV1();
        bytes memory data = abi.encodeWithSignature(
            "initialize(address,address,address,address)",
            address(weth),
            address(priceFeed),
            address(stablecoin),
            treasury
        );
        proxy = new ERC1967Proxy(address(v1), data);
        engine = StablecoinEngineV1(address(proxy));
        stablecoin.transferOwnership(address(proxy));
        weth.mint(user, 20 ether);
    }

    function _openPosition() internal {
        vm.startPrank(user);
        weth.approve(address(proxy), 10 ether);
        engine.depositCollateralAndMint(10 ether, 100 ether);
        vm.stopPrank();
    }

    function testV1MintHasNoFee() public {
        _openPosition();
        assertEq(engine.version(), 1);
        assertEq(engine.mintFee(), 0);
        assertEq(stablecoin.balanceOf(user), 100 ether);
        assertEq(stablecoin.balanceOf(treasury), 0);
        assertEq(engine.debtMinted(user), 100 ether);
        assertEq(engine.collateralDeposited(user), 10 ether);
    }

    function testUpgradeKeepsProxyCollateralAndDebt() public {
        _openPosition();
        address proxyAddress = address(proxy);
        StablecoinEngineV2 v2 = new StablecoinEngineV2();
        engine.upgradeToAndCall(address(v2), "");
        StablecoinEngineV2 engineV2 = StablecoinEngineV2(address(proxy));
        assertEq(address(proxy), proxyAddress);
        assertEq(engineV2.version(), 2);
        assertEq(engineV2.collateralDeposited(user), 10 ether);
        assertEq(engineV2.debtMinted(user), 100 ether);
        assertEq(stablecoin.balanceOf(user), 100 ether);
    }

    function testV2MintChargesOneDollarFeeToTreasury() public {
        _openPosition();
        StablecoinEngineV2 v2 = new StablecoinEngineV2();
        engine.upgradeToAndCall(address(v2), "");
        StablecoinEngineV2 engineV2 = StablecoinEngineV2(address(proxy));
        vm.prank(user);
        engineV2.mint(50 ether);
        assertEq(engineV2.mintFee(), 1 ether);
        assertEq(stablecoin.balanceOf(user), 150 ether);
        assertEq(stablecoin.balanceOf(treasury), 1 ether);
        assertEq(engineV2.debtMinted(user), 151 ether);
    }

    function testNonOwnerCannotUpgrade() public {
        StablecoinEngineV2 v2 = new StablecoinEngineV2();
        vm.prank(user);
        vm.expectRevert();
        engine.upgradeToAndCall(address(v2), "");
    }

    function testMintTooMuchReverts() public {
        vm.startPrank(user);
        weth.approve(address(proxy), 10 ether);
        engine.depositCollateral(10 ether);
        vm.expectRevert("Health factor too low");
        engine.mint(10001 ether);
        vm.stopPrank();
    }
}
