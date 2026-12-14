// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@chainlink/contracts/src/v0.8/ccip/interfaces/IRouterClient.sol";
import "@chainlink/contracts/src/v0.8/ccip/libraries/Client.sol";

contract CCIPTokenSender is Ownable {
    using SafeERC20 for IERC20;

    IRouterClient public router;
    IERC20 public linkToken;
    mapping(uint64 => bool) public allowedDestinations;

    event MessageSent(bytes32 indexed messageId, uint64 indexed destinationChainSelector, address receiver, address token, uint256 amount, uint256 fee);
    event DestinationAllowed(uint64 indexed chainSelector, bool allowed);

    constructor(address _router, address _linkToken) Ownable(msg.sender) {
        router = IRouterClient(_router);
        linkToken = IERC20(_linkToken);
    }

    function setAllowedDestination(uint64 chainSelector, bool allowed) external onlyOwner {
        allowedDestinations[chainSelector] = allowed;
        emit DestinationAllowed(chainSelector, allowed);
    }

    function sendToken(uint64 destinationChainSelector, address receiver, address token, uint256 amount)
        external
        returns (bytes32 messageId)
    {
        require(allowedDestinations[destinationChainSelector], "Destination not allowed");
        require(receiver != address(0), "Receiver cannot be zero");
        require(amount > 0, "Amount must be greater than zero");

        Client.EVMTokenAmount[] memory tokenAmounts = new Client.EVMTokenAmount[](1);
        tokenAmounts[0] = Client.EVMTokenAmount({token: token, amount: amount});

        Client.EVM2AnyMessage memory message = Client.EVM2AnyMessage({
            receiver: abi.encode(receiver),
            data: "",
            tokenAmounts: tokenAmounts,
            extraArgs: Client._argsToBytes(Client.EVMExtraArgsV1({gasLimit: 200_000})),
            feeToken: address(linkToken)
        });

        uint256 fee = router.getFee(destinationChainSelector, message);
        linkToken.safeTransferFrom(msg.sender, address(this), fee);
        linkToken.forceApprove(address(router), fee);

        IERC20(token).safeTransferFrom(msg.sender, address(this), amount);
        IERC20(token).forceApprove(address(router), amount);

        messageId = router.ccipSend(destinationChainSelector, message);
        emit MessageSent(messageId, destinationChainSelector, receiver, token, amount, fee);
    }
}
