// SPDX-License-Identifier: MIT
pragma solidity 0.8.19;

contract SimpleLottery {
    address public manager;
    address[] public players;
    uint256 public entranceFee = 0.01 ether;
    address public recentWinner;

    constructor() {
        manager = msg.sender;
    }

    function enter() external payable {
        require(msg.value >= entranceFee, "Send more");
        players.push(msg.sender);
    }

    function pickWinner() external {
        require(msg.sender == manager, "Only manager");
        require(players.length > 0, "No players");
        uint256 index = uint256(keccak256(abi.encodePacked(block.prevrandao, block.timestamp, players))) % players.length;
        recentWinner = players[index];
        (bool success, ) = recentWinner.call{value: address(this).balance}("");
        require(success, "Transfer failed");
        players = new address[](0);
    }

    function getPlayers() external view returns (address[] memory) {
        return players;
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
