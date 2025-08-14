// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "sim-idx-sol/Simidx.sol";
import "sim-idx-generated/Generated.sol";
import "./UniswapV2Listener.sol";
import "./UniswapV3Listener.sol";
import "./TornadoListener.sol";

contract Triggers is BaseTriggers {
    function triggers() external virtual override {
        UniswapV2Listener uniswapV2Listener = new UniswapV2Listener();
        UniswapV3Listener uniswapV3Listener = new UniswapV3Listener();
        TornadoListener tornadoListener = new TornadoListener();

        // Uniswap triggers
        addTrigger(
            chainAbi(Chains.Ethereum, UniswapV2Pair$Abi()),
            uniswapV2Listener.triggerOnSwapEvent()
        );
        addTrigger(
            chainAbi(Chains.Ethereum, UniswapV3Pool$Abi()),
            uniswapV3Listener.triggerOnSwapEvent()
        );

        // Tornado Cash addresses array
        address[4] memory tornadoAddresses = [
            0x12D66f87A04A9E220743712cE6d9bB1B5616B8Fc, // 0.1 ETH
            0x47CE0C6eD5B0Ce3d3A51fdb1C52DC66a7c3c2936, // 1 ETH
            0x910Cbd523D972eb0a6f4cAe4618aD62622b39DbF, // 10 ETH
            0xA160cdAB225685dA1d56aa342Ad8841c3b53f291 // 100 ETH
        ];

        for (uint256 i = 0; i < tornadoAddresses.length; i++) {
            addTrigger(
                chainContract(Chains.Ethereum, tornadoAddresses[i]),
                tornadoListener.triggerOnDepositEvent()
            );
            addTrigger(
                chainContract(Chains.Ethereum, tornadoAddresses[i]),
                tornadoListener.triggerOnWithdrawalEvent()
            );
        }
    }
}
