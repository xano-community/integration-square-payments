function "square_create_customer" {
  description = "Create a customer in the Square directory"
  input {
    text given_name? { description = "Customer first name" }
    text family_name? { description = "Customer last name" }
    email email_address? { description = "Customer email address" }
    text phone_number? { description = "Customer phone number" }
    text company_name? { description = "Customer company name" }
    text note? { description = "Custom note for the customer" }
    text reference_id? { description = "Your system's ID for cross-referencing" }
    text idempotency_key? { description = "Unique key to prevent duplicate customers" }
  }
  stack {
    var $params { value = {} }
    var.update $params { value = $params|set_ifnotnull:"given_name":$input.given_name }
    var.update $params { value = $params|set_ifnotnull:"family_name":$input.family_name }
    var.update $params { value = $params|set_ifnotnull:"email_address":$input.email_address }
    var.update $params { value = $params|set_ifnotnull:"phone_number":$input.phone_number }
    var.update $params { value = $params|set_ifnotnull:"company_name":$input.company_name }
    var.update $params { value = $params|set_ifnotnull:"note":$input.note }
    var.update $params { value = $params|set_ifnotnull:"reference_id":$input.reference_id }
    var.update $params { value = $params|set_ifnotnull:"idempotency_key":$input.idempotency_key }

    api.request {
      url = "https://connect.squareup.com/v2/customers"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.SQUARE_ACCESS_TOKEN, "Content-Type: application/json"]
      params = $params
      mock = {
        "creates customer successfully": { response: { status: 200, result: { customer: { id: "JDKYHBWT1D4F8MFH63DBMEN8Y4", given_name: "Jane", family_name: "Doe", email_address: "jane@example.com", created_at: "2024-01-15T10:30:00Z" } } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Square API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "creates customer successfully" {
    input = { given_name: "Jane", family_name: "Doe", email_address: "jane@example.com" }
    expect.to_not_be_null ($response.customer.id)
    expect.to_equal ($response.customer.given_name) { value = "Jane" }
  }
}