function "paypal_capture_order" {
  description = "Capture payment for an approved PayPal order"
  input {
    text order_id { description = "PayPal order ID to capture" }
  }
  stack {
    api.request {
      url = "https://api-m.paypal.com/v2/checkout/orders/" ~ $input.order_id ~ "/capture"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.PAYPAL_ACCESS_TOKEN, "Content-Type: application/json"]
      params = {}
      mock = {
        "captures order successfully": { response: { status: 201, result: { id: "5O190127TN364715T", status: "COMPLETED", purchase_units: [{ payments: { captures: [{ id: "3C679366HH908993F", status: "COMPLETED", amount: { currency_code: "USD", value: "100.00" } }] } }] } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 201) {
      error_type = "standard"
      error = "PayPal API error: " ~ $api_result.response.result
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "captures order successfully" {
    input = { order_id: "5O190127TN364715T" }
    expect.to_equal ($response.status) { value = "COMPLETED" }
    expect.to_not_be_null ($response.purchase_units)
  }
}