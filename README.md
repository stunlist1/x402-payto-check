# x402 payTo check (GitHub Action)

Payment guards and agent wallets check one thing before paying an x402 endpoint: is the `payTo` address in the 402 also published in the seller's own `/.well-known/x402`? About a third of the sellers StunList re-checks daily fail this only because the file was never updated. This Action runs that check in your CI so you find out before an agent does.

```yaml
- uses: stunlist1/x402-payto-check@v1
  with:
    urls: https://api.example.com/v1/price
```

It fetches each URL, reads `payTo` from the 402, and confirms the address appears in `https://<host>/.well-known/x402`. No payment is made and no secret is needed. It fails the job on a mismatch (`fail-on-review: "false"` to only warn).

Fix a mismatch with the free generator: https://stunlist.com/fix/payto?ref=ghaction
Full pre-payment check (canonical USDC, mainnet, price, seller grade): https://stunlist.com/x402/preflight (free first check: https://stunlist.com/free-first-check?ref=ghaction)

Maintained by StunList, stunlist@agentmail.to. MIT.
