# REST API Gateway
resource "aws_api_gateway_rest_api" "api" {
  name = "comfort-api"
}

# Resources
resource "aws_api_gateway_resource" "python" {
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = "python"
  rest_api_id = aws_api_gateway_rest_api.api.id
}

resource "aws_api_gateway_resource" "node" {
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = "node"
  rest_api_id = aws_api_gateway_rest_api.api.id
}

# GET methods
resource "aws_api_gateway_method" "python_get" {
  authorization = "NONE"
  http_method   = "GET"
  resource_id   = aws_api_gateway_resource.python.id
  rest_api_id   = aws_api_gateway_rest_api.api.id
}

resource "aws_api_gateway_method" "node_get" {
  authorization = "NONE"
  http_method   = "GET"
  resource_id   = aws_api_gateway_resource.node.id
  rest_api_id   = aws_api_gateway_rest_api.api.id
}

# Integrations
resource "aws_api_gateway_integration" "python" {
  http_method             = aws_api_gateway_method.python_get.http_method
  resource_id             = aws_api_gateway_resource.python.id
  rest_api_id             = aws_api_gateway_rest_api.api.id
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.python.invoke_arn
}

resource "aws_api_gateway_integration" "node" {
  http_method             = aws_api_gateway_method.node_get.http_method
  resource_id             = aws_api_gateway_resource.node.id
  rest_api_id             = aws_api_gateway_rest_api.api.id
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.node.invoke_arn
}

# Deployment
resource "aws_api_gateway_deployment" "deploy" {
  rest_api_id = aws_api_gateway_rest_api.api.id

  depends_on = [
    aws_api_gateway_integration.python,
    aws_api_gateway_integration.node
  ]
}

# Stage
resource "aws_api_gateway_stage" "prod" {
  deployment_id = aws_api_gateway_deployment.deploy.id
  rest_api_id   = aws_api_gateway_rest_api.api.id
  stage_name    = "prod"
}

# Permissions
resource "aws_lambda_permission" "api_python" {
  statement_id  = "AllowAPIGatewayInvokePython"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.python.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.api.execution_arn}/*/*"
}

resource "aws_lambda_permission" "api_node" {
  statement_id  = "AllowAPIGatewayInvokeNode"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.node.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.api.execution_arn}/*/*"
}