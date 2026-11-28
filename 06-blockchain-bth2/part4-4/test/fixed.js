const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Fixed contract", function () {
  it("Reentrancy атака больше не работает", async function () {
    const [, victim] = await ethers.getSigners();

    const Fixed = await ethers.getContractFactory("Fixed");
    const fixed = await Fixed.deploy();

    await fixed.connect(victim).deposit({
      value: ethers.parseEther("10"),
    });

    const Attacker = await ethers.getContractFactory("ReentrancyAttacker");
    const attacker = await Attacker.deploy(fixed.target);

    await expect(
      attacker.attack({ value: ethers.parseEther("1") })
    ).to.be.reverted;
  });
});
