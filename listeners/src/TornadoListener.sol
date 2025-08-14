// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "sim-idx-sol/Simidx.sol";
import "sim-idx-generated/Generated.sol";

contract TornadoListener is
    TornadoCash$OnDepositEvent,
    TornadoCash$OnWithdrawalEvent
{
    struct TornadoDepositData {
        uint64 chainId;
        string protocol;
        address contractAddress;
        bytes32 txnHash;
        uint64 blockNumber;
        uint64 blockTimestamp;
        bytes32 commitment;
        uint32 leafIndex;
        address depositor;
        uint256 amount;
    }

    struct TornadoWithdrawData {
        uint64 chainId;
        string protocol;
        address contractAddress;
        bytes32 txnHash;
        uint64 blockNumber;
        uint64 blockTimestamp;
        address recipient;
        bytes32 nullifierHash;
        address relayer;
        uint256 fee;
        uint256 amount;
    }

    /// @custom:index tornado_deposit_time_idx BTREE (blockTimestamp, contractAddress);
    /// @custom:index tornado_deposit_commitment_idx HASH (commitment);
    event TornadoDeposit(TornadoDepositData);

    /// @custom:index tornado_withdraw_time_idx BTREE (blockTimestamp, contractAddress);
    /// @custom:index tornado_withdraw_nullifier_idx HASH (nullifierHash);
    /// @custom:index tornado_withdraw_recipient_idx BTREE (recipient, blockTimestamp);
    event TornadoWithdraw(TornadoWithdrawData);

    function onDepositEvent(
        EventContext memory ctx,
        TornadoCash$DepositEventParams memory inputs
    ) external override {
        TornadoDepositData memory depositData = TornadoDepositData({
            chainId: uint64(block.chainid),
            protocol: "TornadoCash",
            contractAddress: ctx.txn.call.callee(),
            txnHash: ctx.txn.hash(),
            blockNumber: uint64(block.number),
            blockTimestamp: uint64(block.timestamp),
            commitment: inputs.commitment,
            leafIndex: inputs.leafIndex,
            depositor: ctx.txn.call.caller(),
            amount: getTornadoAmount(ctx.txn.call.callee())
        });

        emit TornadoDeposit(depositData);
    }

    function onWithdrawalEvent(
        EventContext memory ctx,
        TornadoCash$WithdrawalEventParams memory inputs
    ) external override {
        TornadoWithdrawData memory withdrawData = TornadoWithdrawData({
            chainId: uint64(block.chainid),
            protocol: "TornadoCash",
            contractAddress: address(this),
            txnHash: ctx.txn.hash(),
            blockNumber: uint64(block.number),
            blockTimestamp: uint64(block.timestamp),
            recipient: inputs.to,
            nullifierHash: inputs.nullifierHash,
            relayer: inputs.relayer,
            fee: inputs.fee,
            amount: getTornadoAmount(ctx.txn.call.callee())
        });

        emit TornadoWithdraw(withdrawData);
    }

    function getTornadoAmount(
        address contractAddress
    ) internal pure returns (uint256) {
        if (contractAddress == 0x12D66f87A04A9E220743712cE6d9bB1B5616B8Fc)
            return 0.1 ether;
        if (contractAddress == 0x47CE0C6eD5B0Ce3d3A51fdb1C52DC66a7c3c2936)
            return 1 ether;
        if (contractAddress == 0x910Cbd523D972eb0a6f4cAe4618aD62622b39DbF)
            return 10 ether;
        if (contractAddress == 0xA160cdAB225685dA1d56aa342Ad8841c3b53f291)
            return 100 ether;
        return 0;
    }
}
