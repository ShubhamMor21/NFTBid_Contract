const hre = require("hardhat");

async function main() {
    const [deployer] = await hre.ethers.getSigners();

    console.log("Deploying contracts with the account:", deployer.address);

    const NFTBidCollection = await hre.ethers.getContractFactory("NFTBidCollection");
    const contract = await NFTBidCollection.deploy();

    await contract.waitForDeployment();

    console.log("NFTBidCollection deployed to:", await contract.getAddress());
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
