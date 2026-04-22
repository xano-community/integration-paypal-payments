function "paypal_create_order" {
  description = "Create a PayPal order for checkout"
  input {
    text intent?="CAPTURE" { description = "Order intent: CAPTURE or AUTHORIZE" }
    text currency_code?="USD" { description = "ISO 4217 currency code" }
    text amount { description = "Order total amount as decimal string (e.g. '100.00')" }
    text description? { description = "Purchase description" }
    text return_url? { description = "URL to redirect after approval" }
    text cancel_url? { description = "URL to redirect on cancellation" }
    json items? { description = "Array of item objects [{name, quantity, unit_amount: {currency_code, value}}]" }
  }
  stack {
    var $purchase_unit {
      value = {
        amount: {
          currency_code: $input.currency_code,
          value: $input.amount
        }
      }
    }
    var.update $purchase_unit { value = $purchase_unit|set_ifnotnull:"description":$input.description }
    var.update $purchase_unit { value = $purchase_unit|set_ifnotnull:"items":$input.items }

    var $params {
      value = {
        intent: $input.intent,
        purchase_units: [$purchase_unit]
      }
    }

    conditional {
      if ($input.return_url != null) {
        var.update $params {
          value = $params|set:"application_context":{
            return_url: $input.return_url,
            cancel_url: $input.cancel_url
          }
        }
      }
    }

    api.request {
      url = "https://api-m.paypal.com/v2/checkout/orders"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.PAYPAL_ACCESS_TOKEN, "Content-Type: application/json"]
      params = $params
      mock = {
        "creates order successfully": { response: { status: 201, result: { id: "5O190127TN364715T", status: "CREATED", links: [{ href: "https://api-m.paypal.com/v2/checkout/orders/5O190127TN364715T", rel: "self" }, { href: "https://www.paypal.com/checkoutnow?token=5O190127TN364715T", rel: "approve" }] } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 201) {
      error_type = "standard"
      error = "PayPal API error: " ~ $api_result.response.result
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "creates order successfully" {
    input = { amount: "100.00", currency_code: "USD" }
    expect.to_not_be_null ($response.id)
    expect.to_equal ($response.status) { value = "CREATED" }
  }
}