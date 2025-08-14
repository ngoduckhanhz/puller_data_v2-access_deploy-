// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "sim-idx-sol/Simidx.sol";
import "sim-idx-generated/Generated.sol";

contract UniswapV3Listener is UniswapV3Pool$OnSwapEvent {
    struct SwapEventData {
        uint64 chainId;
        string protocol;
        address poolAddress;
        bytes32 txnHash;
        uint64 blockNumber;
        uint64 blockTimestamp;
        address sender;
        address recipient;
        address token0;
        address token1;
        int256 amount0;
        int256 amount1;
        uint160 sqrtPriceX96;
        uint128 liquidity;
        int24 tick;
    }

    /// @custom:index swap_v3_pool_idx BTREE (poolAddress, blockNumber);
    /// @custom:index swap_v3_sender_idx BTREE (sender, blockTimestamp);
    /// @custom:index swap_v3_time_idx BTREE (blockTimestamp);
    event UniswapV3Swap(SwapEventData);

    function onSwapEvent(
        EventContext memory ctx,
        UniswapV3Pool$SwapEventParams memory params
    ) external override {
        address poolAddress = ctx.txn.call.callee();

        SwapEventData memory swapData = SwapEventData({
            chainId: uint64(block.chainid),
            protocol: "UniswapV3",
            poolAddress: poolAddress,
            txnHash: ctx.txn.hash(),
            blockNumber: uint64(block.number),
            blockTimestamp: uint64(block.timestamp),
            sender: params.sender,
            recipient: params.recipient,
            token0: getToken0(poolAddress),
            token1: getToken1(poolAddress),
            amount0: params.amount0,
            amount1: params.amount1,
            sqrtPriceX96: params.sqrtPriceX96,
            liquidity: params.liquidity,
            tick: params.tick
        });

        emit UniswapV3Swap(swapData);
    }

    function getToken0(address pool) internal view returns (address) {
        (bool success, bytes memory data) = pool.staticcall(
            abi.encodeWithSignature("token0()")
        );
        require(success, "Failed to get token0");
        return abi.decode(data, (address));
    }

    function getToken1(address pool) internal view returns (address) {
        (bool success, bytes memory data) = pool.staticcall(
            abi.encodeWithSignature("token1()")
        );
        require(success, "Failed to get token1");
        return abi.decode(data, (address));
    }
}
