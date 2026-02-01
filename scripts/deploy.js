const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();

  console.log("Deploying with:", deployer.address);

  // 1. Deploy Token
  const GOVToken = await ethers.deployContract(
    "GOVToken",
    [ethers.parseEther("1000000")]
  );
  await GOVToken.waitForDeployment();

  // 2. Deploy Timelock
  const DAOTimelock = await ethers.deployContract(
    "DAOTimelock",
    [
      3600,        // 1 hour delay
      [],
      [],
      deployer.address
    ]
  );
  await DAOTimelock.waitForDeployment();

  // 3. Deploy Governor
  const DAOGovernor = await ethers.deployContract("DAOGovernor");
  await DAOGovernor.waitForDeployment();

  await DAOGovernor.initialize(
    GOVToken.target,
    DAOTimelock.target,
    deployer.address
  );

  // 4. Configure roles
  const proposerRole = await DAOTimelock.PROPOSER_ROLE();
  const executorRole = await DAOTimelock.EXECUTOR_ROLE();

  await DAOTimelock.grantRole(proposerRole, DAOGovernor.target);
  await DAOTimelock.grantRole(executorRole, DAOGovernor.target);

  console.log("Deployment complete");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
