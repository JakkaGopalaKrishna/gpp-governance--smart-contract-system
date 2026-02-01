const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("DAO Governance System", function () {
  let token, timelock, governor;
  let owner, voter1;

  beforeEach(async () => {
    [owner, voter1] = await ethers.getSigners();

    token = await ethers.deployContract(
      "GOVToken",
      [ethers.parseEther("1000000")]
    );

    timelock = await ethers.deployContract(
      "DAOTimelock",
      [3600, [], [], owner.address]
    );

    governor = await ethers.deployContract("DAOGovernor");
    await governor.initialize(token.target, timelock.target, owner.address);

    await timelock.grantRole(
      await timelock.PROPOSER_ROLE(),
      governor.target
    );
    await timelock.grantRole(
      await timelock.EXECUTOR_ROLE(),
      governor.target
    );

    await token.delegate(owner.address);
  });

  it("allows proposal creation", async () => {
    const tx = await governor.propose(
      [],
      [],
      [],
      "Test Proposal"
    );
    const receipt = await tx.wait();
    expect(receipt.logs.length).to.be.gt(0);
  });

  it("allows off-chain vote attestation", async () => {
    const proposalTx = await governor.propose([], [], [], "Offchain Proposal");
    const receipt = await proposalTx.wait();
    const proposalId = receipt.logs[0].args.proposalId;

    await expect(
      governor.submitOffchainVoteResult(proposalId, true)
    ).to.emit(governor, "OffchainVoteResultSubmitted");
  });

  it("prevents unauthorized attestation", async () => {
    await expect(
      governor.connect(voter1).submitOffchainVoteResult(1, true)
    ).to.be.revertedWith("Not authorized attester");
  });
});
