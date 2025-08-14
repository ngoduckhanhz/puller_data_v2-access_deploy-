import { desc, and, gte, lte, eq, SQL } from "drizzle-orm";
import { App, db, middlewares } from "@duneanalytics/sim-idx";
import {
  tornadoDeposit,
  tornadoWithdraw,
  uniswapV2Swap,
  uniswapV3Swap,
} from "./db/schema/Listener";

const app = App.create<{ DB_CONNECTION_STRING: string }>();

app.use("*", middlewares.authentication);

function buildWhereClause(
  table: any,
  addressField: string,
  fromDate?: string,
  toDate?: string,
  contractAddress?: string
): SQL | undefined {
  const conditions = [];
  //convert date to blockStamp
  if (fromDate) {
    const fromTimestamp = Math.floor(new Date(fromDate).getTime() / 1000);
    conditions.push(gte(table.blockTimestamp, fromTimestamp));
  }
  //convert date to blockStamp

  if (toDate) {
    const toTimestamp = Math.floor(new Date(toDate).getTime() / 1000);
    conditions.push(lte(table.blockTimestamp, toTimestamp));
  }

  if (contractAddress) {
    conditions.push(eq(table[addressField], contractAddress));
  }

  return conditions.length > 0 ? and(...conditions) : undefined;
}

async function getTransactionHashes(c: any, table: any, addressField: string) {
  const client = db.client(c);

  const limit = Math.min(parseInt(c.req.query("limit") ?? "50", 10), 500);
  const offset = parseInt(c.req.query("offset") ?? "0", 10);
  const fromDate = c.req.query("from_date");
  const toDate = c.req.query("to_date");
  const contractAddress = c.req.query("contract_address");

  const whereClause = buildWhereClause(
    table,
    addressField,
    fromDate,
    toDate,
    contractAddress
  );

  const query = client
    .select({ txnHash: table.txnHash })
    .from(table)
    .orderBy(desc(table.blockTimestamp))
    .limit(limit)
    .offset(offset);

  return whereClause ? await query.where(whereClause) : await query;
}

// Tornado Deposit API
app.get("/tornado/deposits/transactions", async (c) => {
  const res = await getTransactionHashes(c, tornadoDeposit, "contractAddress");
  return Response.json(res);
});

// Tornado Withdraw API
app.get("/tornado/withdrawals/transactions", async (c) => {
  const res = await getTransactionHashes(c, tornadoWithdraw, "contractAddress");
  return Response.json(res);
});

// Uniswap V2 Swaps API
app.get("/uniswap/v2/swaps/transactions", async (c) => {
  const res = await getTransactionHashes(c, uniswapV2Swap, "pairAddress");
  return Response.json(res);
});

// Uniswap V3 Swaps API
app.get("/uniswap/v3/swaps/transactions", async (c) => {
  const res = await getTransactionHashes(c, uniswapV3Swap, "poolAddress");
  return Response.json(res);
});

export default app;
