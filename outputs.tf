output "python_url" {
  value = "${aws_api_gateway_stage.prod.invoke_url}/python?name=Millions"
}

output "node_url" {
  value = "${aws_api_gateway_stage.prod.invoke_url}/node?name=Vacations"
}