# PayPal Integration for Xano

Accept payments and process transactions through PayPal. Create checkout orders and capture funds once buyers approve payment.

## Functions

| Function | Description |
| --- | --- |
| `paypal_create_order` | Creates a new PayPal order for checkout. |
| `paypal_capture_order` | Captures payment for an approved PayPal order. |

## Install

### Option A — Ask Claude Code

With the [Xano MCP](https://github.com/xano-labs/mcp-server) enabled in Claude Code, paste this into Claude:

> Install the integration at https://github.com/xano-community/integration-paypal-payments into my Xano workspace.

Claude will clone the repo and push the functions to your workspace.

### Option B — Use the Xano CLI

1. Install and authenticate the [Xano CLI](https://docs.xano.com/cli):
   ```sh
   npm install -g @xano/cli
   xano auth
   ```

2. Clone and push this integration:
   ```sh
   git clone https://github.com/xano-community/integration-paypal-payments.git
   cd integration-paypal-payments
   xano workspace:push . -w <your-workspace-id>
   ```

   Replace `<your-workspace-id>` with the ID from `xano workspace:list`.

## Configure Credentials

1. Sign up or log in at https://developer.paypal.com.
2. Create a new app under Dashboard > My Apps & Credentials.
3. Copy the Client ID and Secret, then generate an access token using the OAuth2 token endpoint.
4. In your Xano workspace, go to Settings > Environment Variables and add PAYPAL_ACCESS_TOKEN with the generated token value.

Environment variables used by this integration:

- `PAYPAL_ACCESS_TOKEN`

See `.env.example` for a template.

## Usage

Call any function from another function, task, or API endpoint using `function.run`:

```xs
function.run "paypal_create_order" {
  input = {
    // See function signature for required parameters
  }
} as $result
```

## Function Reference

### `paypal_create_order`

Initiates a PayPal order with the specified amount, currency, and intent. Returns an order ID and approval URL that you redirect the buyer to for payment authorization. Use this as the first step in a PayPal checkout flow from your Xano backend.

### `paypal_capture_order`

Finalizes the transaction by capturing funds for an order that the buyer has already approved. Pass the order ID returned from the create step. Returns capture details including the payment status and transaction ID for your records.

## License

MIT — see [LICENSE](./LICENSE).
