// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

import {VRFConsumerBaseV2Plus} from "@chainlink/contracts/src/v0.8/vrf/dev/VRFConsumerBaseV2Plus.sol";
import {VRFV2PlusClient} from "@chainlink/contracts/src/v0.8/vrf/dev/libraries/VRFV2PlusClient.sol";
import {AutomationCompatibleInterface} from "@chainlink/contracts/src/v0.8/automation/AutomationCompatible.sol";

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function decimals() external view returns (uint8);
}

contract USDCLottery is VRFConsumerBaseV2Plus, AutomationCompatibleInterface {
    error USDCLottery__UpkeepNotNeeded(uint256 currentBalance, uint256 numPlayers, uint256 raffleState);
    error USDCLottery__TransferFailed();
    error USDCLottery__SendMoreToEnterLottery();
    error USDCLottery__LotteryNotOpen();
    error USDCLottery__InsufficientAllowance();

    enum LotteryState {
        OPEN,
        CALCULATING
    }

    uint16 private constant REQUEST_CONFIRMATIONS = 3;
    uint32 private constant NUM_WORDS = 1;

    // USDC has 6 decimals: 10 USDC = 3 * 10**6 = 3_000_000
    uint256 public constant MINIMUM_USDC = 3 * 10 ** 6;
    uint256 private immutable i_subscriptionId;
    bytes32 private immutable i_gasLane;
    uint256 private immutable i_interval;
    uint32 private immutable i_callbackGasLimit;
    address private immutable i_usdc;

    address payable[] private s_players;
    uint256 private s_totalPot;
    uint256 private s_lastTimeStamp;
    address private s_recentWinner;
    LotteryState private s_lotteryState;

    event LotteryEnter(address indexed player, uint256 indexed amount);
    event RequestedLotteryWinner(uint256 indexed requestId);
    event WinnerPicked(address indexed winner, uint256 indexed amount);

    constructor(
        uint256 subscriptionId,
        bytes32 gasLane,
        uint256 interval,
        uint32 callbackGasLimit,
        address vrfCoordinatorV2,
        address usdc
    ) VRFConsumerBaseV2Plus(vrfCoordinatorV2) {
        i_subscriptionId = subscriptionId;
        i_gasLane = gasLane;
        i_interval = interval;
        i_callbackGasLimit = callbackGasLimit;
        i_usdc = usdc;
        s_lotteryState = LotteryState.OPEN;
        s_lastTimeStamp = block.timestamp;
    }

    function enterLottery(uint256 amount) external {
        if (s_lotteryState != LotteryState.OPEN) {
            revert USDCLottery__LotteryNotOpen();
        }
        if (amount <= MINIMUM_USDC) {
            revert USDCLottery__SendMoreToEnterLottery();
        }
        if (IERC20(i_usdc).allowance(msg.sender, address(this)) < amount) {
            revert USDCLottery__InsufficientAllowance();
        }
        bool success = IERC20(i_usdc).transferFrom(msg.sender, address(this), amount);
        if (!success) {
            revert USDCLottery__TransferFailed();
        }
        s_players.push(payable(msg.sender));
        s_totalPot += amount;
        emit LotteryEnter(msg.sender, amount);
    }

    function checkUpkeep(bytes memory /* checkData */)
        public
        view
        override
        returns (bool upkeepNeeded, bytes memory /* performData */)
    {
        bool isOpen = LotteryState.OPEN == s_lotteryState;
        bool timePassed = ((block.timestamp - s_lastTimeStamp) > i_interval);
        bool hasPlayers = s_players.length > 0;
        bool hasBalance = s_totalPot > 0;
        upkeepNeeded = (timePassed && isOpen && hasBalance && hasPlayers);
        return (upkeepNeeded, "0x0");
    }

    function performUpkeep(bytes calldata /* performData */) external override {
        (bool upkeepNeeded, ) = checkUpkeep("");
        if (!upkeepNeeded) {
            revert USDCLottery__UpkeepNotNeeded(s_totalPot, s_players.length, uint256(s_lotteryState));
        }
        s_lotteryState = LotteryState.CALCULATING;
        uint256 requestId = s_vrfCoordinator.requestRandomWords(
            VRFV2PlusClient.RandomWordsRequest({
                keyHash: i_gasLane,
                subId: i_subscriptionId,
                requestConfirmations: REQUEST_CONFIRMATIONS,
                callbackGasLimit: i_callbackGasLimit,
                numWords: NUM_WORDS,
                extraArgs: VRFV2PlusClient._argsToBytes(VRFV2PlusClient.ExtraArgsV1({nativePayment: false}))
            })
        );
        emit RequestedLotteryWinner(requestId);
    }

    function fulfillRandomWords(uint256, uint256[] calldata randomWords) internal override {
        uint256 indexOfWinner = randomWords[0] % s_players.length;
        address payable recentWinner = s_players[indexOfWinner];
        s_recentWinner = recentWinner;
        uint256 pot = s_totalPot;
        s_players = new address payable[](0);
        s_totalPot = 0;
        s_lotteryState = LotteryState.OPEN;
        s_lastTimeStamp = block.timestamp;
        emit WinnerPicked(recentWinner, pot);
        bool success = IERC20(i_usdc).transfer(recentWinner, pot);
        if (!success) {
            revert USDCLottery__TransferFailed();
        }
    }

    function getMinimumUSDC() external pure returns (uint256) {
        return MINIMUM_USDC;
    }

    function getUSDC() external view returns (address) {
        return i_usdc;
    }

    function getTotalPot() external view returns (uint256) {
        return s_totalPot;
    }

    function getLotteryState() external view returns (LotteryState) {
        return s_lotteryState;
    }

    function getNumWords() external pure returns (uint32) {
        return NUM_WORDS;
    }

    function getRequestConfirmations() external pure returns (uint256) {
        return REQUEST_CONFIRMATIONS;
    }

    function getRecentWinner() external view returns (address) {
        return s_recentWinner;
    }

    function getPlayer(uint256 index) external view returns (address) {
        return s_players[index];
    }

    function getLastTimeStamp() external view returns (uint256) {
        return s_lastTimeStamp;
    }

    function getInterval() external view returns (uint256) {
        return i_interval;
    }

    function getNumberOfPlayers() external view returns (uint256) {
        return s_players.length;
    }

    function getSubscriptionId() external view returns (uint256) {
        return i_subscriptionId;
    }
}
