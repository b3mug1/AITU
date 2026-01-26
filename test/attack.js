const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Reentrancy attack", function () {
  it("Взламывает контракт", async function () {
    const [owner, victim] = await ethers.getSigners();

    // Deploy vulnerable
    const Vulnerable = await ethers.getContractFactory("Vulnerable");
    const vulnerable = await Vulnerable.deploy();

    // Victim кладёт 10 ETH
    await vulnerable.connect(victim).deposit({
      value: ethers.parseEther("10"),
    });

    // Deploy attacker
    const Attacker = await ethers.getContractFactory("ReentrancyAttacker");
    const attacker = await Attacker.deploy(vulnerable.target);

    // Атака (кладём 1 ETH)
    await attacker.attack({ value: ethers.parseEther("1") });

    // Проверка — контракт пуст
    const balance = await ethers.provider.getBalance(vulnerable.target);
    expect(balance).to.equal(0n);
  });
});
