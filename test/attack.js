const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Reentrancy attack", function () {
  it("Взламывает контракт", async function () {
    const [owner, victim] = await ethers.getSigners();

    const Vulnerable = await ethers.getContractFactory("Vulnerable");
    const vulnerable = await Vulnerable.deploy();

    await vulnerable.connect(victim).deposit({
      value: ethers.parseEther("10"),
    });

    const Attacker = await ethers.getContractFactory("ReentrancyAttacker");
    const attacker = await Attacker.deploy(vulnerable.target);

    await attacker.attack({ value: ethers.parseEther("1") });

    const balance = await ethers.provider.getBalance(vulnerable.target);
    expect(balance).to.equal(0n);
  });
});
