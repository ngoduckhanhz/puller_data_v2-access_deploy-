// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "sim-idx-sol/Simidx.sol";
import "sim-idx-generated/Generated.sol";

contract UniswapV2Listener is UniswapV2Pair$OnSwapEvent {
    struct SwapEventData {
        uint64 chainId;
        string protocol;
        address pairAddress;
        bytes32 txnHash;
        uint64 blockNumber;
        uint64 blockTimestamp;
        address sender;
        address to;
        address token0;
        address token1;
        uint256 amount0In;
        uint256 amount1In;
        uint256 amount0Out;
        uint256 amount1Out;
    }

    /// @custom:index swap_v2_pair_idx BTREE (pairAddress, blockNumber);
    /// @custom:index swap_v2_sender_idx BTREE (sender, blockTimestamp);
    /// @custom:index swap_v2_time_idx BTREE (blockTimestamp);
    event UniswapV2Swap(SwapEventData);

    function onSwapEvent(
        EventContext memory ctx,
        UniswapV2Pair$SwapEventParams memory params
    ) external override {
        address pairAddress = ctx.txn.call.callee();

        SwapEventData memory swapData = SwapEventData({
            chainId: uint64(block.chainid),
            protocol: "UniswapV2",
            pairAddress: pairAddress,
            txnHash: ctx.txn.hash(),
            blockNumber: uint64(block.number),
            blockTimestamp: uint64(block.timestamp),
            sender: params.sender,
            to: params.to,
            token0: getToken0(pairAddress),
            token1: getToken1(pairAddress),
            amount0In: params.amount0In,
            amount1In: params.amount1In,
            amount0Out: params.amount0Out,
            amount1Out: params.amount1Out
        });

        emit UniswapV2Swap(swapData);
    }

    function getToken0(address pair) internal view returns (address) {
        (bool success, bytes memory data) = pair.staticcall(
            abi.encodeWithSignature("token0()")
        );
        require(success, "Failed to get token0");
        return abi.decode(data, (address));
    }

    function getToken1(address pair) internal view returns (address) {
        (bool success, bytes memory data) = pair.staticcall(
            abi.encodeWithSignature("token1()")
        );
        require(success, "Failed to get token1");
        return abi.decode(data, (address));
    }
}
