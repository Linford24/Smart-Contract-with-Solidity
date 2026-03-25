from solcx import compile_standard
import json
from web3 import Web3
import os
from dotenv import load_dotenv

load_dotenv()


# Opening the solidity file defining the contract code
with open("./simplestorage.sol", "r")as f:
    simplestorage = f.read()

# Compile the solidity code
compiled_sol = compile_standard (
    {
        "language": "Solidity",
        "sources": {
            "simplestorage.sol": {
                "content": simplestorage
            }
        },
        "settings": {
            "outputSelection": {
                "*": {
                    "*": ["abi", "evm.bytecode", "evm.sourceMap"]
                }
            }
        }
    },
    solc_version = "0.8.33"
)

with open("compiled_sol.json", "w") as f:
    json.dump(compiled_sol, f)

# When the contract is deployed to a chain
# we would need both the bytecode and ABI

# to deploy this contract with python
# we would need to get the bytecode
bytecode = compiled_sol["contracts"]["simplestorage.sol"]["SimpleStorage"]["evm"]["bytecode"]["object"]

# get the abi
abi = compiled_sol["contracts"]["simplestorage.sol"]["SimpleStorage"]["abi"]

# Connecting to Ganache blockchain
w3 = Web3(Web3.HTTPProvider("https://sepolia.infura.io/v3/dbed1b45d0024db088d1c4f8b79b1041"))
chain_id = 11155111

# always set in .env
my_address = os.getenv("public_key")

# always set in .env
private_key = os.getenv("private_key")

# Create the contract in python
SimpleStorage = w3.eth.contract(
    abi=abi,
    bytecode=bytecode
)

# Get the latest transaction
nonce = w3.eth.get_transaction_count(my_address)

# 1.  Build the transaction
transaction = SimpleStorage.constructor().build_transaction(
    {"chainId": chain_id,
     "from": my_address,
     "nonce": nonce}
)

# 2. Sign a transaction
signed_txn = w3.eth.account.sign_transaction(transaction, private_key=private_key)

# 3. Send a signed transaction
tx_hash = w3.eth.send_raw_transaction(signed_txn.raw_transaction)

# wait for block confirmation
tx_receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

# Working with a contract, we will always need
# Contract Address
# Contract ABI
simple_storage = w3.eth.contract(
    address=tx_receipt.contractAddress,
    abi=abi
)

# Using call
print(simple_storage.functions.retrieve().call())

# Making a transaction to store a value in the contract
store_txn = simple_storage.functions.store(15).build_transaction(
    {
    "chainId": chain_id,
    "from": my_address,
    "nonce": nonce + 1
    }
) 

signed_store_txn = w3.eth.account.sign_transaction(store_txn, private_key=private_key)

store_txn = w3.eth.send_raw_transaction(signed_store_txn.raw_transaction)
txn_receipt = w3.eth.wait_for_transaction_receipt(store_txn)
print(simple_storage.functions.retrieve().call())