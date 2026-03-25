from solcx import compile_standard
import json
from web3 import Web3
import os
from dotenv import load_dotenv

load_dotenv()

# Opening solidity file containing the contract
with open("f_inv_c.sol", "r") as f:
    f_i_contract = f.read()

compiled_sol = compile_standard (
    {
        "language": "Solidity",
        "sources": {
            "f_inv_c.sol": {
                "content": f_i_contract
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
print(compiled_sol)
#with open("compiled_sol.json", "w") as f:
#    json.dump(compiled_sol, f)