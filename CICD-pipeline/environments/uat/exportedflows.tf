resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_CATe_Inbound_Flow" {
  name              = "[PROD] NAV CATe Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_CATe_Inbound_Flow-INBOUNDCALL-f4e83ec2-8f28-4466-9a18-65239aea9ee9.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_CATe_Inbound_Flow-INBOUNDCALL-f4e83ec2-8f28-4466-9a18-65239aea9ee9.yaml"
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_CATe_Main_Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_CATe_Main_Inbound_Flow-INBOUNDCALL-5bc20444-50b3-498d-ae95-875686eac8ce.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_CATe_Main_Inbound_Flow-INBOUNDCALL-5bc20444-50b3-498d-ae95-875686eac8ce.yaml"
  name              = "[PROD] NAV CATe Main Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_CATe_Inbound_Flow]
}