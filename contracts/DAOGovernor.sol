// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/governance/GovernorUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/governance/extensions/GovernorSettingsUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/governance/extensions/GovernorCountingSimpleUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/governance/extensions/GovernorVotesUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/governance/extensions/GovernorVotesQuorumFractionUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/governance/extensions/GovernorTimelockControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

contract DAOGovernor is
    GovernorUpgradeable,
    GovernorSettingsUpgradeable,
    GovernorCountingSimpleUpgradeable,
    GovernorVotesUpgradeable,
    GovernorVotesQuorumFractionUpgradeable,
    GovernorTimelockControlUpgradeable,
    UUPSUpgradeable
{
    address public offchainAttester;

    event OffchainVoteResultSubmitted(uint256 indexed proposalId, bool passed);

    function initialize(
        IVotes token,
        TimelockControllerUpgradeable timelock,
        address attester
    ) public initializer {
        __Governor_init("DAO Governor");
        __GovernorSettings_init(
            1,        // voting delay (blocks)
            45818,    // voting period (~1 week)
            0         // proposal threshold
        );
        __GovernorVotes_init(token);
        __GovernorVotesQuorumFraction_init(4); // 4% quorum
        __GovernorTimelockControl_init(timelock);
        __UUPSUpgradeable_init();

        offchainAttester = attester;
    }

    modifier onlyAttester() {
        require(msg.sender == offchainAttester, "Not authorized attester");
        _;
    }

    /**
     * @dev Conceptual off-chain voting attestation (Snapshot-style)
     */
    function submitOffchainVoteResult(
        uint256 proposalId,
        bool passed
    ) external onlyAttester {
        require(
            state(proposalId) == ProposalState.Pending,
            "Proposal not pending"
        );

        emit OffchainVoteResultSubmitted(proposalId, passed);
    }

    function _authorizeUpgrade(address)
        internal
        override
        onlyGovernance
    {}

    // ---- Required overrides ----

    function votingDelay()
        public
        view
        override(GovernorUpgradeable, GovernorSettingsUpgradeable)
        returns (uint256)
    {
        return super.votingDelay();
    }

    function votingPeriod()
        public
        view
        override(GovernorUpgradeable, GovernorSettingsUpgradeable)
        returns (uint256)
    {
        return super.votingPeriod();
    }

    function quorum(uint256 blockNumber)
        public
        view
        override(GovernorVotesQuorumFractionUpgradeable)
        returns (uint256)
    {
        return super.quorum(blockNumber);
    }

    function state(uint256 proposalId)
        public
        view
        override(GovernorUpgradeable, GovernorTimelockControlUpgradeable)
        returns (ProposalState)
    {
        return super.state(proposalId);
    }
}
