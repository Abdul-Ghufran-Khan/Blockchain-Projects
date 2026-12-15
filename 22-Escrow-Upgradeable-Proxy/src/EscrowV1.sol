// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

contract EscrowV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    enum State {
        Created,
        Funded,
        Accepted,
        Released,
        Disputed,
        Refunded
    }

    struct Escrow {
        address buyer;
        address seller;
        address arbitrator;
        uint256 amount;
        State state;
    }

    uint256 public escrowCount;
    mapping(uint256 => Escrow) public escrows;

    event EscrowCreated(uint256 indexed id, address indexed buyer, address indexed seller, address arbitrator, uint256 amount);
    event FundsDeposited(uint256 indexed id, uint256 amount);
    event EscrowAccepted(uint256 indexed id);
    event FundsReleased(uint256 indexed id, address indexed seller, uint256 amount);
    event DisputeRaised(uint256 indexed id, address indexed raisedBy);
    event DisputeResolved(uint256 indexed id, bool releasedToSeller);
    event BuyerRefunded(uint256 indexed id, uint256 amount);

    constructor() {
        _disableInitializers();
    }

    function initialize() public initializer {
        __Ownable_init(msg.sender);
    }

    function version() public pure virtual returns (uint256) {
        return 1;
    }

    function createEscrow(address seller, address arbitrator, uint256 amount) external returns (uint256 id) {
        require(seller != address(0), "Seller cannot be zero");
        require(arbitrator != address(0), "Arbitrator cannot be zero");
        require(seller != msg.sender, "Seller cannot be buyer");
        require(amount > 0, "Amount must be greater than zero");
        escrowCount++;
        id = escrowCount;
        escrows[id] = Escrow({
            buyer: msg.sender,
            seller: seller,
            arbitrator: arbitrator,
            amount: amount,
            state: State.Created
        });
        emit EscrowCreated(id, msg.sender, seller, arbitrator, amount);
    }

    function depositFunds(uint256 id) external payable {
        Escrow storage escrow = escrows[id];
        require(msg.sender == escrow.buyer, "Only buyer can deposit");
        require(escrow.state == State.Created, "Escrow not in Created state");
        require(msg.value == escrow.amount, "Deposit must equal escrow amount");
        escrow.state = State.Funded;
        emit FundsDeposited(id, msg.value);
    }

    function acceptEscrow(uint256 id) external {
        Escrow storage escrow = escrows[id];
        require(msg.sender == escrow.seller, "Only seller can accept");
        require(escrow.state == State.Funded, "Escrow not funded");
        escrow.state = State.Accepted;
        emit EscrowAccepted(id);
    }

    function releaseFunds(uint256 id) external {
        Escrow storage escrow = escrows[id];
        require(msg.sender == escrow.buyer, "Only buyer can release");
        require(escrow.state == State.Accepted, "Escrow not accepted");
        escrow.state = State.Released;
        (bool ok,) = escrow.seller.call{value: escrow.amount}("");
        require(ok, "Transfer to seller failed");
        emit FundsReleased(id, escrow.seller, escrow.amount);
    }

    function raiseDispute(uint256 id) external {
        Escrow storage escrow = escrows[id];
        require(msg.sender == escrow.buyer || msg.sender == escrow.seller, "Only buyer or seller");
        require(escrow.state == State.Funded || escrow.state == State.Accepted, "Cannot dispute now");
        escrow.state = State.Disputed;
        emit DisputeRaised(id, msg.sender);
    }

    function resolveDispute(uint256 id, bool releaseToSeller) external {
        Escrow storage escrow = escrows[id];
        require(msg.sender == escrow.arbitrator, "Only arbitrator can resolve");
        require(escrow.state == State.Disputed, "Escrow not disputed");
        if (releaseToSeller) {
            escrow.state = State.Released;
            (bool ok,) = escrow.seller.call{value: escrow.amount}("");
            require(ok, "Transfer to seller failed");
            emit FundsReleased(id, escrow.seller, escrow.amount);
        } else {
            escrow.state = State.Refunded;
            (bool ok,) = escrow.buyer.call{value: escrow.amount}("");
            require(ok, "Refund failed");
            emit BuyerRefunded(id, escrow.amount);
        }
        emit DisputeResolved(id, releaseToSeller);
    }

    function refundBuyer(uint256 id) external {
        Escrow storage escrow = escrows[id];
        require(msg.sender == escrow.buyer, "Only buyer can refund");
        require(escrow.state == State.Funded, "Refund only before acceptance");
        escrow.state = State.Refunded;
        (bool ok,) = escrow.buyer.call{value: escrow.amount}("");
        require(ok, "Refund failed");
        emit BuyerRefunded(id, escrow.amount);
    }

    function getEscrow(uint256 id) external view returns (Escrow memory) {
        return escrows[id];
    }

    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}

    uint256[50] private __gap;
}
