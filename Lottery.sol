// SPDX-License-Identifier:GPL-3.0

pragma solidity >=0.5.0<0.9.0;

contract Lottery
{
    address public manager;
    address payable[] public participents;

    constructor()
    {
        manager=msg.sender;  // Gloable variable
    }

    receive() external payable 
    {
        require(msg.value==0.01 ether);
        participents.push(payable(msg.sender));
    }

    function getBalance() public view returns (uint)
    {
        require(msg.sender==manager);
        return address(this).balance;
    }
    
    function random() public view returns (uint)
    {
        return uint(keccak256(abi.encodePacked(block.prevrandao,block.timestamp,participents.length)));
    }

    function selectWinner() public 
    {
        require(msg.sender==manager);
        require(participents.length>=3);
        uint r=random();
        address payable winner;
        uint index = r % participents.length;
        winner = participents[index];
        (bool success, ) = winner.call{value: getBalance()}("");
        require(success, "Transfer failed");
        participents=new address payable[](0);
    }   
}
