// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {DeployRaffle} from "../../script/DeployRaffle.s.sol";
import {Raffle} from "../../src/Raffle.sol";
import {HelperConfig} from "../../script/Interactions.s.sol";
import {Test, console} from "forge-std/Test.sol";
import {VRFCoordinatorV2_5Mock} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

contract DeployRaffleTest is Test {
    DeployRaffle deployer;
    Raffle raffle;
    HelperConfig helperConfig;

    function setUp() public {
        deployer = new DeployRaffle();
    }

    function testDeploymentReturnsRaffleAndHelperConfig() public {
        (Raffle deployedRaffle, HelperConfig deployedConfig) = deployer.run();

        assertTrue(address(deployedRaffle) != address(0));
        assertTrue(address(deployedConfig) != address(0));
    }

    function testRaffleInitializedWithCorrectParameters() public DeployRun {
        (
            uint256 entranceFee,
            uint256 interval,
            address vrfCoordinator,
            bytes32 gasLane,
            uint256 subscriptionId,
            uint32 callbackGasLimit,
            ,

        ) = helperConfig.activeNetworkConfig();

        uint256 actualSubscriptionId = raffle.getSubscriptionId();

        console.log(
            "Compare - ",
            raffle.getSubscriptionId(),
            "-",
            actualSubscriptionId
        );

        assertEq(raffle.getEntranceFee(), entranceFee);
        assertEq(raffle.getInterval(), interval);
        assertEq(raffle.getVrfCoordinator(), vrfCoordinator);
        assertEq(raffle.getGasLane(), gasLane);
        assertEq(raffle.getCallbackGasLimit(), callbackGasLimit);

        if (subscriptionId == 0) {
            assertTrue(
                actualSubscriptionId != 0,
                "New subscription should be created when config is 0"
            );
        } else {
            assertEq(
                actualSubscriptionId,
                subscriptionId,
                "Should use existing subscription from config"
            );
        }
    }

    function testSubscriptionCreation() public DeployRun {
        uint256 subId = raffle.getSubscriptionId();

        assertTrue(subId != 0);
    }

    function testSubscriptionFunding() public DeployRun {
        (, , address vrfCoordinator, , , , , ) = helperConfig
            .activeNetworkConfig();

        uint256 subscriptionId = raffle.getSubscriptionId();

        (uint96 balance, , , , ) = VRFCoordinatorV2_5Mock(vrfCoordinator)
            .getSubscription(subscriptionId);

        assertTrue(balance > 0);
    }

    modifier DeployRun() {
        (raffle, helperConfig) = deployer.run();
        _;
    }
}
