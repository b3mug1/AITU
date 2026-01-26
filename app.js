let provider;
let signer;
let userAddress;

const ERC20_ADDRESS = "0x5FbDB2315678afecb367f032d93F642f64180aa3";
const ERC721_ADDRESS = "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512";

const ERC20_ABI = [
  "function name() view returns (string)",
  "function symbol() view returns (string)",
  "function balanceOf(address) view returns (uint256)",
  "function transfer(address,uint256) returns (bool)"
];

const ERC721_ABI = [
  "function balanceOf(address) view returns (uint256)",
  "function ownerOf(uint256) view returns (address)",
  "function tokenURI(uint256) view returns (string)"
];

async function connectWallet() {
  console.log("connectWallet called");

  if (!window.ethereum) {
    console.error("MetaMask not detected");
    return;
  }

  await window.ethereum.request({ method: "eth_requestAccounts" });

  provider = new ethers.providers.Web3Provider(window.ethereum);
  signer = provider.getSigner();
  userAddress = await signer.getAddress();

  document.getElementById("walletAddress").innerText = userAddress;

  await loadERC20();
}

async function loadERC20() {
  const token = new ethers.Contract(ERC20_ADDRESS, ERC20_ABI, provider);

  document.getElementById("tokenName").innerText = await token.name();
  document.getElementById("tokenSymbol").innerText = await token.symbol();

  const balance = await token.balanceOf(userAddress);
  document.getElementById("tokenBalance").innerText =
    ethers.utils.formatUnits(balance, 18);
}

async function transferERC20() {
  const to = document.getElementById("erc20To").value;
  const amount = document.getElementById("erc20Amount").value;

  const token = new ethers.Contract(ERC20_ADDRESS, ERC20_ABI, signer);

  const tx = await token.transfer(
    to,
    ethers.utils.parseUnits(amount, 18)
  );

  document.getElementById("erc20Tx").innerText = tx.hash;
  await tx.wait();

  loadERC20();
}

async function loadNFTs() {
  const nft = new ethers.Contract(ERC721_ADDRESS, ERC721_ABI, provider);
  const list = document.getElementById("nftList");
  list.innerHTML = "";

  for (let tokenId = 0; tokenId < 20; tokenId++) {
    try {
      const owner = await nft.ownerOf(tokenId);
      if (owner.toLowerCase() === userAddress.toLowerCase()) {
        const uri = await nft.tokenURI(tokenId);
        const li = document.createElement("li");
        li.innerText = `Token ID: ${tokenId} | URI: ${uri}`;
        list.appendChild(li);
      }
    } catch (e) {

    }
  }
}

window.connectWallet = connectWallet;
window.transferERC20 = transferERC20;
window.loadNFTs = loadNFTs;
