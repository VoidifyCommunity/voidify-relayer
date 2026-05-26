#!/bin/sh
set -eu

CONFIG_PATH="${RELAYER_CONFIG_PATH:-/var/lib/voidify/relayer.json}"
RELAYER_HOST="${RELAYER_HOST:-0.0.0.0}"
RELAYER_PORT="${RELAYER_PORT:-3002}"

mkdir -p "$(dirname "$CONFIG_PATH")"

if [ ! -f "$CONFIG_PATH" ]; then
  voidify config init --type relayer --path "$CONFIG_PATH"
fi

node --input-type=module <<'NODE'
import fs from "node:fs";

const configPath = process.env.RELAYER_CONFIG_PATH || "/var/lib/voidify/relayer.json";
const cfg = JSON.parse(fs.readFileSync(configPath, "utf8"));

function hasUsableKeypairFile(filePath) {
  if (!filePath || !fs.existsSync(filePath)) return false;
  try {
    const parsed = JSON.parse(fs.readFileSync(filePath, "utf8"));
    return Array.isArray(parsed) && parsed.length > 0;
  } catch {
    return false;
  }
}

function setString(envName, path) {
  const value = process.env[envName];
  if (!value) return;
  let target = cfg;
  for (const key of path.slice(0, -1)) {
    target[key] = target[key] ?? {};
    target = target[key];
  }
  target[path[path.length - 1]] = value;
}

setString("VOIDIFY_RPC_URL", ["rpcUrl"]);
setString("VOIDIFY_PROGRAM_ID", ["programId"]);
setString("VOIDIFY_STAKING_PROGRAM_ID", ["stakingProgramId"]);
setString("VOIDIFY_RELAYER_FEED_ID", ["relayerServer", "feedId"]);

cfg.relayerServer = cfg.relayerServer ?? {};
cfg.relayerServer.host = process.env.RELAYER_HOST || cfg.relayerServer.host || "0.0.0.0";
cfg.relayerServer.port = Number(process.env.RELAYER_PORT || cfg.relayerServer.port || 3002);

if (process.env.VOIDIFY_KEYPAIR_BASE58) {
  cfg.keypair = { type: "base58", key: process.env.VOIDIFY_KEYPAIR_BASE58 };
} else if (
  process.env.VOIDIFY_KEYPAIR_PATH &&
  hasUsableKeypairFile(process.env.VOIDIFY_KEYPAIR_PATH)
) {
  cfg.keypair = { type: "file", path: process.env.VOIDIFY_KEYPAIR_PATH };
} else {
  throw new Error(
    "Set either VOIDIFY_KEYPAIR_BASE58 or RELAYER_KEYPAIR_FILE in .env.",
  );
}

fs.writeFileSync(configPath, `${JSON.stringify(cfg, null, 2)}\n`);
NODE

exec voidify -c "$CONFIG_PATH" relayer start --host "$RELAYER_HOST" --port "$RELAYER_PORT"
