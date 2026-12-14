// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "./DecentralizedStableCoin.sol";
import "./AggregatorV3Interface.sol";

contract DSCEngine is ReentrancyGuard {
    uint256 public constant LIQUIDATION_THRESHOLD = 50;
    uint256 public constant LIQUIDATION_BONUS = 10;
    uint256 public constant MIN_HEALTH_FACTOR = 1e18;

    DecentralizedStableCoin public immutable dsc;
    IERC20 public immutable collateralToken;
    AggregatorV3Interface public immutable priceFeed;

    mapping(address => uint256) public collateralDeposited;
    mapping(address => uint256) public dscMinted;

    event CollateralDeposited(address indexed user, uint256 amount);
    event CollateralRedeemed(address indexed user, uint256 amount);
    event DscMinted(address indexed user, uint256 amount);
    event DscBurned(address indexed user, uint256 amount);
    event Liquidated(address indexed user, address indexed liquidator, uint256 debtCovered);

    constructor(address _collateralToken, address _priceFeed, address _dsc) {
        collateralToken = IERC20(_collateralToken);
        priceFeed = AggregatorV3Interface(_priceFeed);
        dsc = DecentralizedStableCoin(_dsc);
    }

    function depositCollateral(uint256 amount) public nonReentrant {
        require(amount > 0, "Amount must be greater than zero");
        collateralDeposited[msg.sender] += amount;
        require(
            collateralToken.transferFrom(msg.sender, address(this), amount),
            "Collateral transfer failed"
        );
        emit CollateralDeposited(msg.sender, amount);
    }

    function mintDsc(uint256 amount) public nonReentrant {
        require(amount > 0, "Amount must be greater than zero");
        dscMinted[msg.sender] += amount;
        _revertIfHealthFactorBroken(msg.sender);
        require(dsc.mint(msg.sender, amount), "Mint failed");
        emit DscMinted(msg.sender, amount);
    }

    function depositCollateralAndMintDsc(uint256 collateralAmount, uint256 dscAmount) external {
        depositCollateral(collateralAmount);
        mintDsc(dscAmount);
    }

    function burnDsc(uint256 amount) public nonReentrant {
        require(amount > 0, "Amount must be greater than zero");
        dscMinted[msg.sender] -= amount;
        require(dsc.transferFrom(msg.sender, address(this), amount), "DSC transfer failed");
        dsc.burn(amount);
        emit DscBurned(msg.sender, amount);
    }

    function redeemCollateral(uint256 amount) public nonReentrant {
        require(amount > 0, "Amount must be greater than zero");
        collateralDeposited[msg.sender] -= amount;
        _revertIfHealthFactorBroken(msg.sender);
        require(collateralToken.transfer(msg.sender, amount), "Collateral transfer failed");
        emit CollateralRedeemed(msg.sender, amount);
    }

    function liquidate(address user, uint256 debtToCover) external nonReentrant {
        require(debtToCover > 0, "Amount must be greater than zero");
        require(getHealthFactor(user) < MIN_HEALTH_FACTOR, "Health factor is fine");
        uint256 tokenAmountFromDebt = getTokenAmountFromUsd(debtToCover);
        uint256 bonus = (tokenAmountFromDebt * LIQUIDATION_BONUS) / 100;
        uint256 totalCollateralToRedeem = tokenAmountFromDebt + bonus;
        collateralDeposited[user] -= totalCollateralToRedeem;
        dscMinted[user] -= debtToCover;
        require(dsc.transferFrom(msg.sender, address(this), debtToCover), "DSC transfer failed");
        dsc.burn(debtToCover);
        require(
            collateralToken.transfer(msg.sender, totalCollateralToRedeem),
            "Collateral transfer failed"
        );
        emit Liquidated(user, msg.sender, debtToCover);
    }

    function getUsdValue(uint256 amount) public view returns (uint256) {
        (, int256 price,,,) = priceFeed.latestRoundData();
        require(price > 0, "Invalid price");
        uint256 price18 = uint256(price) * 1e10;
        return (price18 * amount) / 1e18;
    }

    function getTokenAmountFromUsd(uint256 usdAmount) public view returns (uint256) {
        (, int256 price,,,) = priceFeed.latestRoundData();
        require(price > 0, "Invalid price");
        uint256 price18 = uint256(price) * 1e10;
        return (usdAmount * 1e18) / price18;
    }

    function getAccountInformation(address user)
        public
        view
        returns (uint256 totalDscMinted, uint256 collateralValueInUsd)
    {
        totalDscMinted = dscMinted[user];
        collateralValueInUsd = getUsdValue(collateralDeposited[user]);
    }

    function getHealthFactor(address user) public view returns (uint256) {
        (uint256 totalDscMinted, uint256 collateralValueInUsd) = getAccountInformation(user);
        if (totalDscMinted == 0) return type(uint256).max;
        uint256 collateralAdjusted =
            (collateralValueInUsd * LIQUIDATION_THRESHOLD) / 100;
        return (collateralAdjusted * 1e18) / totalDscMinted;
    }

    function _revertIfHealthFactorBroken(address user) internal view {
        require(getHealthFactor(user) >= MIN_HEALTH_FACTOR, "Health factor too low");
    }
}
