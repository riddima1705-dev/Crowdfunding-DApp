
const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Crowdfunding", function () {
  it("Should allow creating and funding a campaign", async function () {
    const [owner, user] = await ethers.getSigners();
    const Crowdfunding = await ethers.getContractFactory("Crowdfunding");
    const crowdfunding = await Crowdfunding.deploy();
    await crowdfunding.waitForDeployment();

    await crowdfunding.createCampaign(ethers.parseEther("1"), 1);
    await crowdfunding.connect(user).contribute(1, { value: ethers.parseEther("0.5") });

    const campaign = await crowdfunding.campaigns(1);
    expect(campaign.fundsRaised).to.equal(ethers.parseEther("0.5"));
  });
});
