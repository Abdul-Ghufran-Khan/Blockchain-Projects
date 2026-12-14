// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@chainlink/contracts/src/v0.8/ccip/interfaces/IRouterClient.sol";
import "@chainlink/contracts/src/v0.8/ccip/libraries/Client.sol";
import "../../src/CCIPTokenReceiver.sol";

contract MockCCIPRouter is IRouterClient {
    uint256 public constant FEE = 1 ether;
    uint256 public nonce;

    function isChainSupported(uint64) external pure returns (bool) {
        return true;
    }

    function getSupportedTokens(uint64) external pure returns (address[] memory tokens) {
        return new address[](0);
    }

    function getFee(uint64, Client.EVM2AnyMessage memory) external pure returns (uint256) {
        return FEE;
    }

    function ccipSend(uint64 destinationChainSelector, Client.EVM2AnyMessage calldata message)
        external
        payable
        returns (bytes32)
    {
        address receiver = abi.decode(message.receiver, (address));
        require(IERC20(message.feeToken).transferFrom(msg.sender, address(this), FEE), "Fee transfer failed");

        Client.EVMTokenAmount[] memory destTokenAmounts = new Client.EVMTokenAmount[](message.tokenAmounts.length);
        for (uint256 i = 0; i < message.tokenAmounts.length; i++) {
            require(
                IERC20(message.tokenAmounts[i].token).transferFrom(
                    msg.sender, receiver, message.tokenAmounts[i].amount
                ),
                "Token transfer failed"
            );
            destTokenAmounts[i] = message.tokenAmounts[i];
        }

        nonce++;
        bytes32 messageId = keccak256(abi.encodePacked(nonce, msg.sender, receiver));
        Client.Any2EVMMessage memory incoming = Client.Any2EVMMessage({
            messageId: messageId,
            sourceChainSelector: destinationChainSelector,
            sender: abi.encode(msg.sender),
            data: message.data,
            destTokenAmounts: destTokenAmounts
        });
        CCIPTokenReceiver(receiver).ccipReceive(incoming);
        return messageId;
    }
}
