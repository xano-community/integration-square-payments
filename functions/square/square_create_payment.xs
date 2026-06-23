function "square_create_payment" {
  description = "Process a payment with Square"
  input {
    text source_id { description = "Payment source (card nonce, card ID, or ACH token)" }
    int amount { description = "Payment amount in smallest currency unit (e.g. cents)" }
    text currency?="USD" { description = "ISO 4217 currency code" }
    text idempotency_key { description = "Unique key to prevent duplicate payments" }
    text location_id? { description = "Square location ID" }
    text customer_id? { description = "Square customer ID to associate payment" }
    text reference_id? { description = "Optional reference ID for your records" }
    text note? { description = "Optional note for the payment" }
    bool autocomplete?=true { description = "Auto-complete payment (false for delayed capture)" }
  }
  stack {
    var $params {
      value = {
        source_id: $input.source_id,
        idempotency_key: $input.idempotency_key,
        amount_money: {
          amount: $input.amount,
          currency: $input.currency
        },
        autocomplete: $input.autocomplete
      }
    }
    var.update $params { value = $params|set_ifnotnull:"location_id":$input.location_id }
    var.update $params { value = $params|set_ifnotnull:"customer_id":$input.customer_id }
    var.update $params { value = $params|set_ifnotnull:"reference_id":$input.reference_id }
    var.update $params { value = $params|set_ifnotnull:"note":$input.note }

    api.request {
      url = "https://connect.squareup.com/v2/payments"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.SQUARE_ACCESS_TOKEN, "Content-Type: application/json"]
      params = $params
      mock = {
        "creates payment successfully": { response: { status: 200, result: { payment: { id: "GQTFp1ZlXdpoW4o6eGiZhbjosiDFf", status: "COMPLETED", amount_money: { amount: 1000, currency: "USD" }, source_type: "CARD", card_details: { status: "CAPTURED" } } } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Square API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "creates payment successfully" {
    input = { source_id: "cnon:card-nonce-ok", amount: 1000, idempotency_key: "unique-key-123" }
    expect.to_not_be_null ($response.payment.id)
    expect.to_equal ($response.payment.status) { value = "COMPLETED" }
  }
}