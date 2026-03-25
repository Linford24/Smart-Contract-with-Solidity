// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.6.0 <0.9.0;


contract SimpleStorage {

    // will get initialized to 0
    uint256 favoriteNumber;
    bool favoriteBool;
    
    // Struct creation
    struct People {
        uint256 favoriteNumber;
        string name;
    }

    // Dynamic Array Creation
    People[] public people;

    // Map Creation
    mapping(string => uint256)public nameToFavoriteNumber;

    // Function creation
    function store(uint256 _favoriteNumber) public {
        favoriteNumber = _favoriteNumber;
    }
    
    // view functions are for reading data or state on blockchain
    // without running any transactions
    function retrieve() public view returns(uint256) {
        return favoriteNumber;
    }

    function addPerson(string memory _name, uint256 _favoriteNumber) public {
        people.push(People({
            favoriteNumber: _favoriteNumber,
            name: _name
        }));
        nameToFavoriteNumber[_name] = _favoriteNumber;
    }

    // pure functions do a particular maths but
    // do not store the state of the function anywhere
    // on the blockchain.
    // Just perfrom arithmetic on the current state values
    //function addition(uint256 favoritenumber) public pure {
    //    favoritenumber + favoritenumber;
    //}
    
}
