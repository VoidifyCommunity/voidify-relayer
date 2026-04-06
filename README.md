# Voidify Relayer

Relayer service for the Voidify privacy protocol on Solana. Submits withdrawal transactions on behalf of users to preserve on-chain privacy.

## Setup

```bash
cp .env.example .env
```

Edit `.env` and fill in `RELAYER_PRIVATE_KEY` with your Base58-encoded Solana private key.

## Run

```bash
# Start in a screen session so it keeps running after you disconnect
screen -S relayer
./voidify-relayer

# Detach from screen: press Ctrl+A then D
# Re-attach later:
screen -r relayer
```
