const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("MyToken Contract", function () {
  let Token;
  let token;
  let owner;
  let addr1;
  let addr2;

  const INITIAL_SUPPLY = ethers.parseEther("1000");

  beforeEach(async function () {
    Token = await ethers.getContractFactory("MyToken");
    [owner, addr1, addr2] = await ethers.getSigners();
    token = await Token.deploy(INITIAL_SUPPLY);
    await token.waitForDeployment();
  });

//basic balance checks
  describe("Basic balance checks", function () {
    it("Should assign initial supply to the owner", async function () {
      expect(await token.balanceOf(owner.address)).to.equal(INITIAL_SUPPLY);
    });

    it("Should return zero balance for new address", async function () {
      expect(await token.balanceOf(addr1.address)).to.equal(0);
    });
  });

//transfer tests
  describe("Transfers", function () {
    it("Should transfer tokens between accounts", async function () {
      await token.transfer(addr1.address, ethers.parseEther("100"));
      expect(await token.balanceOf(addr1.address))
        .to.equal(ethers.parseEther("100"));
    });

    it("Should update balances correctly after transfer", async function () {
      await token.transfer(addr1.address, ethers.parseEther("50"));
      expect(await token.balanceOf(owner.address))
        .to.equal(ethers.parseEther("950"));
    });
  });

//failure scenarios
  describe("Failing transfers", function () {
    it("Should revert if sender has insufficient balance", async function () {
      await expect(
        token.connect(addr1).transfer(owner.address, 1)
      ).to.be.revertedWith("Insufficient balance");
    });

    it("Should revert when transferring to zero address", async function () {
      await expect(
        token.transfer(ethers.ZeroAddress, 100)
      ).to.be.revertedWith("Zero address");
    });
  });

//edge case tests
  describe("Edge cases", function () {
    it("Should allow transferring tokens to yourself without changing balance", async function () {
      const before = await token.balanceOf(owner.address);
      await token.transfer(owner.address, ethers.parseEther("10"));
      const after = await token.balanceOf(owner.address);
      expect(after).to.equal(before);
    });
  });

//gas usage tests
  describe("Gas usage", function () {
    it("Should estimate gas for transfer", async function () {
      const gas = await token.transfer.estimateGas(
        addr1.address,
        ethers.parseEther("1")
      );
      expect(gas).to.be.a("bigint");
    });
  });

//emission of events
  describe("Events", function () {
    it("Should emit Transfer event on transfer", async function () {
      await expect(
        token.transfer(addr1.address, ethers.parseEther("25"))
      )
        .to.emit(token, "Transfer")
        .withArgs(owner.address, addr1.address, ethers.parseEther("25"));
    });
  });

//storage verification
  describe("Storage verification", function () {
    it("Should correctly update balances in storage", async function () {
      await token.transfer(addr1.address, ethers.parseEther("40"));
      expect(await token.balanceOf(addr1.address))
        .to.equal(ethers.parseEther("40"));
    });
  });

  //negative tests
  describe("Negative tests", function () {
    it("Should allow zero-value transfers (ERC20 compliant)", async function () {
      await expect(
        token.transfer(addr1.address, 0)
      ).to.not.be.reverted;
    });

    it("Should revert when transferring more than total supply", async function () {
      await expect(
        token.transfer(addr1.address, ethers.parseEther("1000000"))
      ).to.be.revertedWith("Insufficient balance");
    });
  });
});
