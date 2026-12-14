// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import "./CustomStableCoin.sol";
import "./AggregatorV3Interface.sol";

contract StablecoinEngineV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    uint256 public constant LIQUIDATION_THRESHOLD = 50;
    uint256 public constant MIN_HEALTH_FACTOR = 1e18;

    IERC20 public collateralToken;
    AggregatorV3Interface public priceFeed;
    CustomStableCoin public stablecoin;
    address public treasury;

    mapping(address => uint256) public collateralDeposited;
    mapping(address => uint256) public debtMinted;

    event CollateralDeposited(address indexed user, uint256 amount);
    event Minted(address indexed user, uint256 amount, uint256 fee);
    event Burned(address indexed user, uint256 amount);
    event CollateralRedeemed(address indexed user, uint256 amount);

    constructor() {
        _disableInitializers();
    }

    function initialize(
        address _collateralToken,
        address _priceFeed,
        address _stablecoin,
        address _treasury
    ) public initializer {
        __Ownable_init(msg.sender);
        collateralToken = IERC20(_collateralToken);
        priceFeed = AggregatorV3Interface(_priceFeed);
        stablecoin = CustomStableCoin(_stablecoin);
        treasury = _treasury;
    }

    function mintFee() public pure virtual returns (uint256) {
        return 0;
    }

    function version() public pure virtual returns (uint256) {
        return 1;
    }

    function depositCollateral(uint256 amount) public {
        require(amount > 0, "Amount must be greater than zero");
        collateralDeposited[msg.sender] += amount;
        require(
            collateralToken.transferFrom(msg.sender, address(this), amount),
            "Collateral transfer failed"
        );
        emit CollateralDeposited(msg.sender, amount);
    }

    function mint(uint256 amount) public {
        require(amount > 0, "Amount must be greater than zero");
        uint256 fee = mintFee();
        debtMinted[msg.sender] += amount + fee;
        _revertIfHealthFactorBroken(msg.sender);
        require(stablecoin.mint(msg.sender, amount), "Mint failed");
        if (fee > 0) {
            require(stablecoin.mint(treasury, fee), "Fee mint failed");
        }
        emit Minted(msg.sender, amount, fee);
    }

    function depositCollateralAndMint(uint256 collateralAmount, uint256 mintAmount) external {
        depositCollateral(collateralAmount);
        mint(mintAmount);
    }

    function burn(uint256 amount) public {
        require(amount > 0, "Amount must be greater than zero");
        debtMinted[msg.sender] -= amount;
        require(stablecoin.transferFrom(msg.sender, address(this), amount), "Transfer failed");
        stablecoin.burn(amount);
        emit Burned(msg.sender, amount);
    }

    function redeemCollateral(uint256 amount) public {
        require(amount > 0, "Amount must be greater than zero");
        collateralDeposited[msg.sender] -= amount;
        _revertIfHealthFactorBroken(msg.sender);
        require(collateralToken.transfer(msg.sender, amount), "Collateral transfer failed");
        emit CollateralRedeemed(msg.sender, amount);
    }

    function getUsdValue(uint256 amount) public view returns (uint256) {
        (, int256 price,,,) = priceFeed.latestRoundData();
        require(price > 0, "Invalid price");
        uint256 price18 = uint256(price) * 1e10;
        return (price18 * amount) / 1e18;
    }

    function getAccountInformation(address user)
        public
        view
        returns (uint256 totalDebt, uint256 collateralValueInUsd)
    {
        totalDebt = debtMinted[user];
        collateralValueInUsd = getUsdValue(collateralDeposited[user]);
    }

    function getHealthFactor(address user) public view returns (uint256) {
        (uint256 totalDebt, uint256 collateralValueInUsd) = getAccountInformation(user);
        if (totalDebt == 0) return type(uint256).max;
        uint256 collateralAdjusted = (collateralValueInUsd * LIQUIDATION_THRESHOLD) / 100;
        return (collateralAdjusted * 1e18) / totalDebt;
    }

    function _revertIfHealthFactorBroken(address user) internal view {
        require(getHealthFactor(user) >= MIN_HEALTH_FACTOR, "Health factor too low");
    }

    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}

    uint256[50] private __gap;
}
