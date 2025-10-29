// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

/**
 * @title A sample Raffle Contract
 * @author Stefan Stefanov
 * @notice This contract is for creating a sample raffle
 * @dev Implements Chainlink VRFv2
 */

contract Raffle {
    error Raffle_NotEnoughEthSent();

    address payable[] private s_player;
    uint256 private immutable i_entranceFee;
    // @dev Duration of the lottery in seconds.
    uint256 private immutable i_interval;
    uint256 private s_lastTimeStamp;

    event EnteredRaffle(address indexed player);

    constructor(uint256 entranceFee, uint256 interval) {
        i_entranceFee = entranceFee;
        i_interval = interval;
    }

    function enterRaffle() external payable {
        if (msg.value < i_entranceFee) {
            revert Raffle_NotEnoughEthSent();
        }

        s_player.push(payable(msg.sender));
        emit EnteredRaffle(msg.sender);
    }

    function pickWinner() external {
        if ((block.timestamp - s_lastTimeStamp) <= i_interval) {
            revert();
        }
    }

    // Getter

    function getEntranceFee() public view returns (uint256) {
        return i_entranceFee;
    }
}
