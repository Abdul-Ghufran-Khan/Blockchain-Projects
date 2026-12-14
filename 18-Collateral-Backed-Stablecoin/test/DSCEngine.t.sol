// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/DecentralizedStableCoin.sol";
import "../src/DSCEngine.sol";
import "./mocks/MockWETH.sol";
import "./mocks/MockV3Aggregator.sol";

contract DSCEngineTest is Test {
    DecentralizedStableCoin public dsc;
    DSCEngine public engine;
    MockWETH public weth;
    MockV3Aggregator public priceFeed;
    address public user = makeAddr("user");
    address public liquidator = makeAddr("liquidator");

    function setUp() public {
        weth = new MockWETH();
        priceFeed = new MockV3Aggregator(8, 2000e8);
        dsc = new DecentralizedStableCoin();
        engine = new DSCEngine(address(weth), address(priceFeed), address(dsc));
        dsc.transferOwnership(address(engine));
        weth.mint(user, 20 ether);
        weth.mint(liquidator, 100 ether);
    }

    function _depositAndMint(address who, uint256 collateral, uint256 mintAmount) internal {
        vm.startPrank(who);
        weth.approve(address(engine), collateral);
        engine.depositCollateralAndMintDsc(collateral, mintAmount);
        vm.stopPrank();
    }

    function testDepositAndMint() public {
        _depositAndMint(user, 10 ether, 100 ether);
        assertEq(dsc.balanceOf(user), 100 ether);
        (uint256 minted, uint256 collateralValue) = engine.getAccountInformation(user);
        assertEq(minted, 100 ether);
        assertEq(collateralValue, 20000 ether);
        assertEq(engine.getHealthFactor(user), 100 ether);
    }

    function testMintTooMuchReverts() public {
        vm.startPrank(user);
        weth.approve(address(engine), 10 ether);
        engine.depositCollateral(10 ether);
        vm.expectRevert("Health factor too low");
        engine.mintDsc(10001 ether);
        vm.stopPrank();
    }

    function testPriceDropLowersHealthFactor() public {
        _depositAndMint(user, 10 ether, 100 ether);
        priceFeed.updateAnswer(10e8);
        assertEq(engine.getHealthFactor(user), 0.5 ether);
    }

    function testLiquidationAfterPriceDrop() public {
        _depositAndMint(user, 10 ether, 100 ether);
        _depositAndMint(liquidator, 100 ether, 100 ether);
        priceFeed.updateAnswer(10e8);
        vm.startPrank(liquidator);
        dsc.approve(address(engine), 50 ether);
        engine.liquidate(user, 50 ether);
        vm.stopPrank();
        assertEq(engine.collateralDeposited(user), 4.5 ether);
        assertEq(engine.dscMinted(user), 50 ether);
        assertEq(weth.balanceOf(liquidator), 5.5 ether);
    }

    function testCannotLiquidateHealthyUser() public {
        _depositAndMint(user, 10 ether, 100 ether);
        _depositAndMint(liquidator, 100 ether, 100 ether);
        vm.startPrank(liquidator);
        dsc.approve(address(engine), 50 ether);
        vm.expectRevert("Health factor is fine");
        engine.liquidate(user, 50 ether);
        vm.stopPrank();
    }

    function testBurnAndRedeem() public {
        _depositAndMint(user, 10 ether, 100 ether);
        vm.startPrank(user);
        dsc.approve(address(engine), 100 ether);
        engine.burnDsc(100 ether);
        engine.redeemCollateral(10 ether);
        vm.stopPrank();
        assertEq(dsc.balanceOf(user), 0);
        assertEq(weth.balanceOf(user), 20 ether);
    }
}
