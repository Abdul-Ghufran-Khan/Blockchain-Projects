// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {DeployUSDCLottery} from "../script/DeployUSDCLottery.s.sol";
import {USDCLottery} from "../src/USDCLottery.sol";
import {HelperConfig} from "../script/HelperConfig.s.sol";
import {MockUSDC} from "../src/MockUSDC.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

contract USDCLotteryTest is Test {
    USDCLottery public lottery;
    HelperConfig public helperConfig;
    MockUSDC public usdc;

    uint256 public subscriptionId;
    bytes32 public gasLane;
    uint256 public interval;
    uint32 public callbackGasLimit;
    address public vrfCoordinator;
    address public link;
    address public usdcAddress;

    address public PLAYER = makeAddr("player");
    uint256 public constant ENTRY_AMOUNT = 4 * 10 ** 6; // 4 USDC, minimum is more than 3 USDC
    uint256 public constant STARTING_USDC = 100 * 10 ** 6;

    event LotteryEnter(address indexed player, uint256 indexed amount);
    event WinnerPicked(address indexed winner, uint256 indexed amount);

    function setUp() public {
        DeployUSDCLottery deployer = new DeployUSDCLottery();
        (lottery, helperConfig) = deployer.run();
        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();
        subscriptionId = config.subscriptionId;
        gasLane = config.gasLane;
        interval = config.automationUpdateInterval;
        callbackGasLimit = config.callbackGasLimit;
        vrfCoordinator = config.vrfCoordinatorV2_5;
        link = config.link;
        usdcAddress = config.usdc;
        usdc = MockUSDC(usdcAddress);
        usdc.mint(PLAYER, STARTING_USDC);
        // Give the local VRF subscription plenty of test LINK so fulfill does not fail.
        VRFCoordinatorV2_5Mock(vrfCoordinator).fundSubscription(lottery.getSubscriptionId(), 100 ether);
    }

    function enterPlayer() public {
        vm.startPrank(PLAYER);
        usdc.approve(address(lottery), ENTRY_AMOUNT);
        lottery.enterLottery(ENTRY_AMOUNT);
        vm.stopPrank();
    }

    function testEnterRevertsIfAmountTooSmall() public {
        vm.startPrank(PLAYER);
        usdc.approve(address(lottery), 3 * 10 ** 6);
        vm.expectRevert(USDCLottery.USDCLottery__SendMoreToEnterLottery.selector);
        lottery.enterLottery(3 * 10 ** 6);
        vm.stopPrank();
    }

    function testEnterRecordsPlayerAndPot() public {
        enterPlayer();
        assertEq(lottery.getPlayer(0), PLAYER);
        assertEq(lottery.getTotalPot(), ENTRY_AMOUNT);
        assertEq(lottery.getNumberOfPlayers(), 1);
    }

    function testCheckUpkeepFalseWithoutPlayers() public {
        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);
        (bool upkeepNeeded,) = lottery.checkUpkeep("");
        assertFalse(upkeepNeeded);
    }

    function testCheckUpkeepTrueAfterIntervalWithPlayer() public {
        enterPlayer();
        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);
        (bool upkeepNeeded,) = lottery.checkUpkeep("");
        assertTrue(upkeepNeeded);
    }

    function testPerformUpkeepRevertsIfNotNeeded() public {
        vm.expectRevert();
        lottery.performUpkeep("");
    }

    function testPerformUpkeepSetsCalculatingAndEmitsRequestId() public {
        enterPlayer();
        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);
        vm.recordLogs();
        lottery.performUpkeep("");
        Vm.Log[] memory entries = vm.getRecordedLogs();
        bytes32 requestId = entries[1].topics[1];
        assertTrue(uint256(requestId) > 0);
        assertEq(uint256(lottery.getLotteryState()), 1); // CALCULATING
    }

    function testFulfillPicksWinnerPaysPotAndOpensNextRound() public {
        enterPlayer();
        uint256 playerBalanceBefore = usdc.balanceOf(PLAYER);
        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);
        vm.recordLogs();
        lottery.performUpkeep("");
        Vm.Log[] memory entries = vm.getRecordedLogs();
        bytes32 requestId = entries[1].topics[1];
        VRFCoordinatorV2_5Mock(vrfCoordinator).fulfillRandomWords(uint256(requestId), address(lottery));
        assertEq(lottery.getRecentWinner(), PLAYER);
        assertEq(usdc.balanceOf(PLAYER), playerBalanceBefore + ENTRY_AMOUNT);
        assertEq(uint256(lottery.getLotteryState()), 0); // OPEN, next round
        assertEq(lottery.getNumberOfPlayers(), 0);
        assertEq(lottery.getTotalPot(), 0);
    }
}
