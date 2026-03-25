// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.6.0 <0.9.0;

//import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
contract FundMe {

    // to keep track of those who sent us funding
    mapping(address => uint256) public addressToAmountFunded;
    address[] public funders;
    address public owner;

    constructor() {
       owner = msg.sender;
    }
    
    function fund() public payable {
       // USD threshold
       uint256 minUSD = 50 * 10 ** 18;

       require(getConversionRate(msg.value) >= minUSD, "You need to spend more ETH");

       //require(getConversionRate(msg.value >= minUSD));
       addressToAmountFunded[msg.sender] += msg.value; 
       funders.push(msg.sender);   
    }

    function getVersion() public view returns(uint256) {
        //AggregatorV3Interface priceFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        //return priceFeed.version();
    }
    
    function getPrice() public view returns(uint256) {
        // AggregatorV3Interface priceFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        // (,int256 answer,,,) = priceFeed.latestRoundData();
        // return uint256(answer * 10000000000);
    }

    function getConversionRate(uint256 ethAmount) public view returns(uint256) {
        uint256 ethPrice = getPrice();
        uint256 ethAmountInUSD = (ethPrice * ethAmount) / 1000000000000000000;
        return ethAmountInUSD;
    }

    modifier onlyOwner {
        require(msg.sender == owner, "Only Owner can make withdrawals.");
        _;
    }

    // withdraw function
    function withdraw() public onlyOwner {
        uint256 amount = address(this).balance;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed!"); 
        for (uint256 funderIndex=0; funderIndex < funders.length; funderIndex ++) {
              address funder = funders[funderIndex];
              addressToAmountFunded[funder] = 0; 
        }

        funders = new address[](0);
    }
}