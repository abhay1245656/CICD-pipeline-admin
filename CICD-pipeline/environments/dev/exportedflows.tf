resource "genesyscloud_flow" "COMMONMODULE__PROD__AgentCheck" {
  filepath          = "${path.module}/architect_flows/[PROD]_AgentCheck-COMMONMODULE-3855d9a6-11cf-4bc9-8365-9222146e5918.yaml"
  name              = "[PROD] AgentCheck"
  type              = "COMMONMODULE"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_AgentCheck-COMMONMODULE-3855d9a6-11cf-4bc9-8365-9222146e5918.yaml")}"
}

resource "genesyscloud_flow" "COMMONMODULE__PROD__BlockedNum" {
  filepath          = "${path.module}/architect_flows/[PROD]_BlockedNum-COMMONMODULE-6fc6581b-0e46-42ff-85c2-db5709277017.yaml"
  name              = "[PROD] BlockedNum"
  type              = "COMMONMODULE"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_BlockedNum-COMMONMODULE-6fc6581b-0e46-42ff-85c2-db5709277017.yaml")}"
  depends_on = [genesyscloud_flow.COMMONMODULE__PROD__AgentCheck]
}

resource "genesyscloud_flow" "COMMONMODULE__PROD__CheckBusHrs" {
  type              = "COMMONMODULE"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_CheckBusHrs-COMMONMODULE-2a816e2d-5f33-44f1-9d8e-c169e87510b2.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_CheckBusHrs-COMMONMODULE-2a816e2d-5f33-44f1-9d8e-c169e87510b2.yaml"
  name              = "[PROD] CheckBusHrs"
  depends_on = [genesyscloud_flow.COMMONMODULE__PROD__BlockedNum]
}

resource "genesyscloud_flow" "COMMONMODULE__PROD__CreateCallback" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_CreateCallback-COMMONMODULE-285bb526-37dc-4bb7-9532-69d64c271597.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_CreateCallback-COMMONMODULE-285bb526-37dc-4bb7-9532-69d64c271597.yaml"
  name              = "[PROD] CreateCallback"
  type              = "COMMONMODULE"
  depends_on = [genesyscloud_flow.COMMONMODULE__PROD__Notification]
}

resource "genesyscloud_flow" "COMMONMODULE__PROD__EWT" {
  filepath          = "${path.module}/architect_flows/[PROD]_EWT-COMMONMODULE-217ed491-e3c7-4d90-bfa5-1a645f4d3e92.yaml"
  name              = "[PROD] EWT"
  type              = "COMMONMODULE"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_EWT-COMMONMODULE-217ed491-e3c7-4d90-bfa5-1a645f4d3e92.yaml")}"
  depends_on = [genesyscloud_flow.COMMONMODULE__PROD__CheckBusHrs]
}

resource "genesyscloud_flow" "COMMONMODULE__PROD__MMOHto" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_MMOHto-COMMONMODULE-b1fb1323-16ea-4d2c-b3b3-145ac910364a.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_MMOHto-COMMONMODULE-b1fb1323-16ea-4d2c-b3b3-145ac910364a.yaml"
  name              = "[PROD] MMOHto"
  type              = "COMMONMODULE"
  depends_on = [genesyscloud_flow.COMMONMODULE__PROD__EWT]
}

resource "genesyscloud_flow" "COMMONMODULE__PROD__Notification" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_Notification-COMMONMODULE-ac03c760-faf0-4998-aebe-4c5fb46171ab.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_Notification-COMMONMODULE-ac03c760-faf0-4998-aebe-4c5fb46171ab.yaml"
  name              = "[PROD] Notification"
  type              = "COMMONMODULE"
  depends_on = [genesyscloud_flow.COMMONMODULE__PROD__MMOHto]
}

resource "genesyscloud_flow" "COMMONMODULE__PROD__OfferVM" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_OfferVM-COMMONMODULE-cb150f15-1468-4311-a5ec-7744ce76306f.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_OfferVM-COMMONMODULE-cb150f15-1468-4311-a5ec-7744ce76306f.yaml"
  name              = "[PROD] OfferVM"
  type              = "COMMONMODULE"
  depends_on = [genesyscloud_flow.COMMONMODULE__PROD__CreateCallback]
}

resource "genesyscloud_flow" "INBOUNDCALL_Terraform_Flow_-_DEV" {
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/Terraform_Flow_-_DEV-INBOUNDCALL-b0694d79-f173-4b52-a70c-12e44b2d6224.yaml")}"
  filepath          = "${path.module}/architect_flows/Terraform_Flow_-_DEV-INBOUNDCALL-b0694d79-f173-4b52-a70c-12e44b2d6224.yaml"
  name              = "Terraform Flow - DEV"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__HCR_Provincial_Attachment_Coordinator_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__CPS_Main_Inbound_Flow" {
  filepath          = "${path.module}/architect_flows/[PROD]_CPS_Main_Inbound_Flow-INBOUNDCALL-9f53590d-00b6-4584-bbd9-2a0df5d12841.yaml"
  name              = "[PROD] CPS Main Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_CPS_Main_Inbound_Flow-INBOUNDCALL-9f53590d-00b6-4584-bbd9-2a0df5d12841.yaml")}"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__HCR_PAC_In-Queue_Main_Call_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__Clinical_Program_Support_Inbound_Flow" {
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_Clinical_Program_Support_Inbound_Flow-INBOUNDCALL-f634e474-d2dd-45d2-9778-cd326fb256bc.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_Clinical_Program_Support_Inbound_Flow-INBOUNDCALL-f634e474-d2dd-45d2-9778-cd326fb256bc.yaml"
  name              = "[PROD] Clinical Program Support Inbound Flow"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__HCR_PAC_Main_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__HCR_PAC_Main_Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_HCR_PAC_Main_Inbound_Flow-INBOUNDCALL-0795c77e-22ae-4df6-90ae-71427cbfffdc.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_HCR_PAC_Main_Inbound_Flow-INBOUNDCALL-0795c77e-22ae-4df6-90ae-71427cbfffdc.yaml"
  name              = "[PROD] HCR PAC Main Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_Yukon_Main_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__HCR_Provincial_Attachment_Coordinator_Inbound_Flow" {
  filepath          = "${path.module}/architect_flows/[PROD]_HCR_Provincial_Attachment_Coordinator_Inbound_Flow-INBOUNDCALL-b2f3cf1c-8ff8-4dbf-8873-e022e9cb5244.yaml"
  name              = "[PROD] HCR Provincial Attachment Coordinator Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_HCR_Provincial_Attachment_Coordinator_Inbound_Flow-INBOUNDCALL-b2f3cf1c-8ff8-4dbf-8873-e022e9cb5244.yaml")}"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_Yukon_Healthline_811_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_811_Default_Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_811_Default_Inbound_Flow-INBOUNDCALL-3e341fe8-943f-4bee-a0fd-b53ac18ffdf7.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_811_Default_Inbound_Flow-INBOUNDCALL-3e341fe8-943f-4bee-a0fd-b53ac18ffdf7.yaml"
  name              = "[PROD] NAV 811 Default Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__Clinical_Program_Support_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_811_Metro_Vancouver_Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_811_Metro_Vancouver_Inbound_Flow-INBOUNDCALL-626e65c0-04ac-422e-b4f8-b40a57360e09.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_811_Metro_Vancouver_Inbound_Flow-INBOUNDCALL-626e65c0-04ac-422e-b4f8-b40a57360e09.yaml"
  name              = "[PROD] NAV 811 Metro Vancouver Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_811_Default_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_811_Outside_Metro_Vancouver_Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_811_Outside_Metro_Vancouver_Inbound_Flow-INBOUNDCALL-ded08fc6-5d2e-4025-b9b7-e2696bc007e5.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_811_Outside_Metro_Vancouver_Inbound_Flow-INBOUNDCALL-ded08fc6-5d2e-4025-b9b7-e2696bc007e5.yaml"
  name              = "[PROD] NAV 811 Outside Metro Vancouver Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_811_Metro_Vancouver_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_After_Hours_Care_Program_Inbound_Flow" {
  name              = "[PROD] NAV After Hours Care Program Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_After_Hours_Care_Program_Inbound_Flow-INBOUNDCALL-3c66688c-c353-4850-988f-8d5b6cbc7779.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_After_Hours_Care_Program_Inbound_Flow-INBOUNDCALL-3c66688c-c353-4850-988f-8d5b6cbc7779.yaml"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_811_Outside_Metro_Vancouver_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_After_Hours_Care_Program_Main_Inbound_Flow" {
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_After_Hours_Care_Program_Main_Inbound_Flow-INBOUNDCALL-54f6e773-7f01-44d3-a9d9-faa376f5323a.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_After_Hours_Care_Program_Main_Inbound_Flow-INBOUNDCALL-54f6e773-7f01-44d3-a9d9-faa376f5323a.yaml"
  name              = "[PROD] NAV After Hours Care Program Main Inbound Flow"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__CPS_Main_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_CATe_Inbound_Flow" {
  name              = "[PROD] NAV CATe Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_CATe_Inbound_Flow-INBOUNDCALL-94d2db26-2940-4558-ba9a-738f14e2793e.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_CATe_Inbound_Flow-INBOUNDCALL-94d2db26-2940-4558-ba9a-738f14e2793e.yaml"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_After_Hours_Care_Program_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_CATe_Main_Inbound_Flow" {
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_CATe_Main_Inbound_Flow-INBOUNDCALL-f13851f2-392c-4276-98e0-364363b6f55a.yaml"
  name              = "[PROD] NAV CATe Main Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_CATe_Main_Inbound_Flow-INBOUNDCALL-f13851f2-392c-4276-98e0-364363b6f55a.yaml")}"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_After_Hours_Care_Program_Main_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_EHS_BC_Ambulance__Kamloops__Inbound_Flow" {
  name              = "[PROD] NAV EHS BC Ambulance (Kamloops) Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_EHS_BC_Ambulance_(Kamloops)_Inbound_Flow-INBOUNDCALL-70350405-446c-4cd5-8f72-e97196cdc63f.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_EHS_BC_Ambulance_(Kamloops)_Inbound_Flow-INBOUNDCALL-70350405-446c-4cd5-8f72-e97196cdc63f.yaml"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_CATe_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_EHS_BC_Ambulance__Vancouver__Inbound_Flow" {
  name              = "[PROD] NAV EHS BC Ambulance (Vancouver) Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_EHS_BC_Ambulance_(Vancouver)_Inbound_Flow-INBOUNDCALL-ceac1837-09ef-41ed-8287-851246e77668.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_EHS_BC_Ambulance_(Vancouver)_Inbound_Flow-INBOUNDCALL-ceac1837-09ef-41ed-8287-851246e77668.yaml"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_EHS_BC_Ambulance__Kamloops__Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_EHS_BC_Ambulance__Victoria__Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_EHS_BC_Ambulance_(Victoria)_Inbound_Flow-INBOUNDCALL-cb929ae4-449d-40f3-bd21-606cd0a56404.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_EHS_BC_Ambulance_(Victoria)_Inbound_Flow-INBOUNDCALL-cb929ae4-449d-40f3-bd21-606cd0a56404.yaml"
  name              = "[PROD] NAV EHS BC Ambulance (Victoria) Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_EHS_BC_Ambulance__Vancouver__Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_EHS_Main_Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_EHS_Main_Inbound_Flow-INBOUNDCALL-0a59f0b8-dda0-4c46-9179-4e206d4ae5be.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_EHS_Main_Inbound_Flow-INBOUNDCALL-0a59f0b8-dda0-4c46-9179-4e206d4ae5be.yaml"
  name              = "[PROD] NAV EHS Main Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_CATe_Main_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_Event_Main_Inbound_Flow" {
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Event_Main_Inbound_Flow-INBOUNDCALL-30b4f780-f851-46bb-9d97-3c4258a24aef.yaml"
  name              = "[PROD] NAV Event Main Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Event_Main_Inbound_Flow-INBOUNDCALL-30b4f780-f851-46bb-9d97-3c4258a24aef.yaml")}"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_EHS_Main_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_Main_Inbound_Flow" {
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Main_Inbound_Flow-INBOUNDCALL-419d9342-8342-4d47-aa99-8755b4aeb478.yaml"
  name              = "[PROD] NAV Main Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Main_Inbound_Flow-INBOUNDCALL-419d9342-8342-4d47-aa99-8755b4aeb478.yaml")}"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_Event_Main_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_Nursing_Services_Inbound_Flow" {
  name              = "[PROD] NAV Nursing Services Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Nursing_Services_Inbound_Flow-INBOUNDCALL-9489a081-876b-46d6-9858-8c87fc8cbd9f.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Nursing_Services_Inbound_Flow-INBOUNDCALL-9489a081-876b-46d6-9858-8c87fc8cbd9f.yaml"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_EHS_BC_Ambulance__Victoria__Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_Palliative_Care_Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Palliative_Care_Inbound_Flow-INBOUNDCALL-07103a54-4aa2-4c35-9765-46aecbb6a2ad.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Palliative_Care_Inbound_Flow-INBOUNDCALL-07103a54-4aa2-4c35-9765-46aecbb6a2ad.yaml"
  name              = "[PROD] NAV Palliative Care Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_Nursing_Services_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_Palliative_Main_Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Palliative_Main_Inbound_Flow-INBOUNDCALL-97f9376b-c4c2-4232-9f37-fe8ac02ef867.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Palliative_Main_Inbound_Flow-INBOUNDCALL-97f9376b-c4c2-4232-9f37-fe8ac02ef867.yaml"
  name              = "[PROD] NAV Palliative Main Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_Main_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_Service_BC_Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Service_BC_Inbound_Flow-INBOUNDCALL-f6cddb41-fcc2-4c3d-904f-83383cd16aab.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Service_BC_Inbound_Flow-INBOUNDCALL-f6cddb41-fcc2-4c3d-904f-83383cd16aab.yaml"
  name              = "[PROD] NAV Service BC Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_Palliative_Care_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_Telus_TTY_Relay__TTY__Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Telus_TTY_Relay_(TTY)_Inbound_Flow-INBOUNDCALL-0547a8a8-7366-42e9-a6a1-5bbab3fd5296.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Telus_TTY_Relay_(TTY)_Inbound_Flow-INBOUNDCALL-0547a8a8-7366-42e9-a6a1-5bbab3fd5296.yaml"
  name              = "[PROD] NAV Telus TTY Relay (TTY) Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_Service_BC_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_Video_Relay_Service__VRS__Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Video_Relay_Service_(VRS)_Inbound_Flow-INBOUNDCALL-c5a61602-f1e9-4eb4-9470-378d918e8379.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Video_Relay_Service_(VRS)_Inbound_Flow-INBOUNDCALL-c5a61602-f1e9-4eb4-9470-378d918e8379.yaml"
  name              = "[PROD] NAV Video Relay Service (VRS) Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_Telus_TTY_Relay__TTY__Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_Yukon_Healthline_811_Inbound_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Yukon_Healthline_811_Inbound_Flow-INBOUNDCALL-33981910-c3d4-4f70-936a-24417502fd50.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Yukon_Healthline_811_Inbound_Flow-INBOUNDCALL-33981910-c3d4-4f70-936a-24417502fd50.yaml"
  name              = "[PROD] NAV Yukon Healthline 811 Inbound Flow"
  type              = "INBOUNDCALL"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_Video_Relay_Service__VRS__Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__NAV_Yukon_Main_Inbound_Flow" {
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Yukon_Main_Inbound_Flow-INBOUNDCALL-de0516a4-6a06-4145-a2ea-499d63e93811.yaml"
  name              = "[PROD] NAV Yukon Main Inbound Flow"
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Yukon_Main_Inbound_Flow-INBOUNDCALL-de0516a4-6a06-4145-a2ea-499d63e93811.yaml")}"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__NAV_Palliative_Main_Inbound_Flow]
}

resource "genesyscloud_flow" "INBOUNDCALL__PROD__Route_To_Voicemail" {
  type              = "INBOUNDCALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_Route_To_Voicemail-INBOUNDCALL-bc69ce34-2b75-430f-a747-1d47e71ac150.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_Route_To_Voicemail-INBOUNDCALL-bc69ce34-2b75-430f-a747-1d47e71ac150.yaml"
  name              = "[PROD] Route To Voicemail"
  depends_on = [genesyscloud_flow.COMMONMODULE__PROD__OfferVM]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__CPS_811_VP_Direct_Transfer" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_CPS_811_VP_Direct_Transfer-INQUEUECALL-93cb1977-adc1-400e-ae4c-11815f81edcf.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_CPS_811_VP_Direct_Transfer-INQUEUECALL-93cb1977-adc1-400e-ae4c-11815f81edcf.yaml"
  name              = "[PROD] CPS_811_VP Direct Transfer"
  depends_on = [genesyscloud_flow.INBOUNDCALL__PROD__Route_To_Voicemail]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__CPS_811_VP_Priority_Direct_Transfer" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_CPS_811_VP_Priority_Direct_Transfer-INQUEUECALL-f2c08c92-aa6c-4389-937a-f5fb2b741364.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_CPS_811_VP_Priority_Direct_Transfer-INQUEUECALL-f2c08c92-aa6c-4389-937a-f5fb2b741364.yaml"
  name              = "[PROD] CPS_811_VP_Priority Direct Transfer"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__CPS_811_VP_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__CPS_AfterHours_Direct_Transfer" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_CPS_AfterHours_Direct_Transfer-INQUEUECALL-2db10f20-719c-40f8-9c49-22bb12d66d4d.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_CPS_AfterHours_Direct_Transfer-INQUEUECALL-2db10f20-719c-40f8-9c49-22bb12d66d4d.yaml"
  name              = "[PROD] CPS_AfterHours Direct Transfer"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__CPS_811_VP_Priority_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__CPS_AfterHours_Priority_Direct_Transfer" {
  name              = "[PROD] CPS_AfterHours_Priority Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_CPS_AfterHours_Priority_Direct_Transfer-INQUEUECALL-2e9bbef1-f485-4056-8bbd-4d6e65a1027c.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_CPS_AfterHours_Priority_Direct_Transfer-INQUEUECALL-2e9bbef1-f485-4056-8bbd-4d6e65a1027c.yaml"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__CPS_AfterHours_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__CPS_General_Direct_Transfer" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_CPS_General_Direct_Transfer-INQUEUECALL-8a2789e0-445d-4408-a207-f963d98c84ed.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_CPS_General_Direct_Transfer-INQUEUECALL-8a2789e0-445d-4408-a207-f963d98c84ed.yaml"
  name              = "[PROD] CPS_General Direct Transfer"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__CPS_AfterHours_Priority_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__CPS_In-Queue_Main_Call_Flow" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_CPS_In-Queue_Main_Call_Flow-INQUEUECALL-b20ba481-fd97-4cf3-bd63-bb0ecb35b0c8.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_CPS_In-Queue_Main_Call_Flow-INQUEUECALL-b20ba481-fd97-4cf3-bd63-bb0ecb35b0c8.yaml"
  name              = "[PROD] CPS In-Queue Main Call Flow"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_Yukon_Priority_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__DS_General_Direct_Transfer" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_DS_General_Direct_Transfer-INQUEUECALL-4a660b95-d2e4-4e80-ac65-f3cb9e1f4b43.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_DS_General_Direct_Transfer-INQUEUECALL-4a660b95-d2e4-4e80-ac65-f3cb9e1f4b43.yaml"
  name              = "[PROD] DS_General Direct Transfer"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__CPS_General_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__DS_Oncology_Direct_Transfer" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_DS_Oncology_Direct_Transfer-INQUEUECALL-0e979b88-5753-4222-966b-c9f382d1adfd.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_DS_Oncology_Direct_Transfer-INQUEUECALL-0e979b88-5753-4222-966b-c9f382d1adfd.yaml"
  name              = "[PROD] DS_Oncology Direct Transfer"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__DS_General_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__DS_Pediatric_Direct_Transfer" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_DS_Pediatric_Direct_Transfer-INQUEUECALL-b70f0099-3723-4869-b44d-0ff83a593e78.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_DS_Pediatric_Direct_Transfer-INQUEUECALL-b70f0099-3723-4869-b44d-0ff83a593e78.yaml"
  name              = "[PROD] DS_Pediatric Direct Transfer"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__DS_Oncology_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__HCR_PAC_Direct_Transfer" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_HCR_PAC_Direct_Transfer-INQUEUECALL-df645c4d-6579-432f-b3c9-244d2332905b.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_HCR_PAC_Direct_Transfer-INQUEUECALL-df645c4d-6579-432f-b3c9-244d2332905b.yaml"
  name              = "[PROD] HCR_PAC Direct Transfer"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_Yukon_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__HCR_PAC_In-Queue_Main_Call_Flow" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_HCR_PAC_In-Queue_Main_Call_Flow-INQUEUECALL-6e4ae67d-5e74-4dd8-98d9-3cd79cd02ad6.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_HCR_PAC_In-Queue_Main_Call_Flow-INQUEUECALL-6e4ae67d-5e74-4dd8-98d9-3cd79cd02ad6.yaml"
  name              = "[PROD] HCR PAC In-Queue Main Call Flow"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_Yukon_In-Queue_Main_Call_Flow]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__HCR_Support_Direct_Transfer" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_HCR_Support_Direct_Transfer-INQUEUECALL-c70cef96-6d3b-4752-9e50-cc473c621f0b.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_HCR_Support_Direct_Transfer-INQUEUECALL-c70cef96-6d3b-4752-9e50-cc473c621f0b.yaml"
  name              = "[PROD] HCR_Support Direct Transfer"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__HCR_PAC_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_AfterHours_Direct_Transfer" {
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_AfterHours_Direct_Transfer-INQUEUECALL-95c04b34-fb12-4d1d-8bc2-82045cc60d58.yaml"
  name              = "[PROD] NAV_AfterHours Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_AfterHours_Direct_Transfer-INQUEUECALL-95c04b34-fb12-4d1d-8bc2-82045cc60d58.yaml")}"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_General_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_After_Hours_In-Queue_Main_Call_Flow" {
  name              = "[PROD] NAV After Hours In-Queue Main Call Flow"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_After_Hours_In-Queue_Main_Call_Flow-INQUEUECALL-35c6c629-54a4-4490-b762-25b6490d53ed.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_After_Hours_In-Queue_Main_Call_Flow-INQUEUECALL-35c6c629-54a4-4490-b762-25b6490d53ed.yaml"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__CPS_In-Queue_Main_Call_Flow]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_CATe_Direct_Transfer" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_CATe_Direct_Transfer-INQUEUECALL-2820e542-1bbe-4239-a52d-e458b4ff1a18.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_CATe_Direct_Transfer-INQUEUECALL-2820e542-1bbe-4239-a52d-e458b4ff1a18.yaml"
  name              = "[PROD] NAV_CATe Direct Transfer"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_AfterHours_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_CATe_In-Queue_Main_Call_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_CATe_In-Queue_Main_Call_Flow-INQUEUECALL-062466d5-1259-4ffb-9089-29f377c87e8d.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_CATe_In-Queue_Main_Call_Flow-INQUEUECALL-062466d5-1259-4ffb-9089-29f377c87e8d.yaml"
  name              = "[PROD] NAV CATe In-Queue Main Call Flow"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_After_Hours_In-Queue_Main_Call_Flow]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_EHS_Direct_Transfer" {
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_EHS_Direct_Transfer-INQUEUECALL-8fa5a0cf-f931-4670-808a-2580923e3cb0.yaml"
  name              = "[PROD] NAV_EHS Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_EHS_Direct_Transfer-INQUEUECALL-8fa5a0cf-f931-4670-808a-2580923e3cb0.yaml")}"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_CATe_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_EHS_In-Queue_Main_Call_Flow" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_EHS_In-Queue_Main_Call_Flow-INQUEUECALL-b6629253-4877-4460-ac16-0cc7fcee2403.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_EHS_In-Queue_Main_Call_Flow-INQUEUECALL-b6629253-4877-4460-ac16-0cc7fcee2403.yaml"
  name              = "[PROD] NAV EHS In-Queue Main Call Flow"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_CATe_In-Queue_Main_Call_Flow]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_Event_Direct_Transfer" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Event_Direct_Transfer-INQUEUECALL-9f7925a1-a413-44fd-a191-caaf24b80385.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Event_Direct_Transfer-INQUEUECALL-9f7925a1-a413-44fd-a191-caaf24b80385.yaml"
  name              = "[PROD] NAV_Event Direct Transfer"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_EHS_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_Event_In-Queue_Main_Call_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Event_In-Queue_Main_Call_Flow-INQUEUECALL-f7e525ee-7636-4a07-a768-48498979d60d.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Event_In-Queue_Main_Call_Flow-INQUEUECALL-f7e525ee-7636-4a07-a768-48498979d60d.yaml"
  name              = "[PROD] NAV Event In-Queue Main Call Flow"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_EHS_In-Queue_Main_Call_Flow]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_General_Direct_Transfer" {
  name              = "[PROD] NAV_General Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_General_Direct_Transfer-INQUEUECALL-aec077c5-2257-4e30-9184-fac04d186b95.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_General_Direct_Transfer-INQUEUECALL-aec077c5-2257-4e30-9184-fac04d186b95.yaml"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__PAS_General_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_HCR_Direct_Transfer" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_HCR_Direct_Transfer-INQUEUECALL-92a1d0ce-685e-49ad-9062-0d59eda1d78e.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_HCR_Direct_Transfer-INQUEUECALL-92a1d0ce-685e-49ad-9062-0d59eda1d78e.yaml"
  name              = "[PROD] NAV_HCR Direct Transfer"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_Event_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_In-Queue_Main_Call_Flow" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_In-Queue_Main_Call_Flow-INQUEUECALL-ea0daa91-fbad-48d8-ae90-cf0539feb079.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_In-Queue_Main_Call_Flow-INQUEUECALL-ea0daa91-fbad-48d8-ae90-cf0539feb079.yaml"
  name              = "[PROD] NAV In-Queue Main Call Flow"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_Event_In-Queue_Main_Call_Flow]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_Palliative_Direct_Transfer" {
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Palliative_Direct_Transfer-INQUEUECALL-ccdbb639-e61c-466b-a06f-43805700b9c1.yaml"
  name              = "[PROD] NAV_Palliative Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Palliative_Direct_Transfer-INQUEUECALL-ccdbb639-e61c-466b-a06f-43805700b9c1.yaml")}"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_HCR_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_Palliative_In-Queue_Main_Call_Flow" {
  name              = "[PROD] NAV Palliative In-Queue Main Call Flow"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Palliative_In-Queue_Main_Call_Flow-INQUEUECALL-bc3166a4-8d26-4df9-b325-79e2ad0d1b76.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Palliative_In-Queue_Main_Call_Flow-INQUEUECALL-bc3166a4-8d26-4df9-b325-79e2ad0d1b76.yaml"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_In-Queue_Main_Call_Flow]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_Yukon_Direct_Transfer" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Yukon_Direct_Transfer-INQUEUECALL-81716cf1-3284-45a8-b328-231a902f0f92.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Yukon_Direct_Transfer-INQUEUECALL-81716cf1-3284-45a8-b328-231a902f0f92.yaml"
  name              = "[PROD] NAV_Yukon Direct Transfer"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_Palliative_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NAV_Yukon_In-Queue_Main_Call_Flow" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NAV_Yukon_In-Queue_Main_Call_Flow-INQUEUECALL-87efc1d2-4b7d-47ff-9b59-3d7342eb850f.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NAV_Yukon_In-Queue_Main_Call_Flow-INQUEUECALL-87efc1d2-4b7d-47ff-9b59-3d7342eb850f.yaml"
  name              = "[PROD] NAV Yukon In-Queue Main Call Flow"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NAV_Palliative_In-Queue_Main_Call_Flow]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_AfterHours_Direct_Transfer" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_AfterHours_Direct_Transfer-INQUEUECALL-f3264a3f-decb-46a8-b359-c60b58addcf4.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NS_AfterHours_Direct_Transfer-INQUEUECALL-f3264a3f-decb-46a8-b359-c60b58addcf4.yaml"
  name              = "[PROD] NS_AfterHours Direct Transfer"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_Event_Priority_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_AfterHours_Priority_Direct_Transfer" {
  name              = "[PROD] NS_AfterHours_Priority Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_AfterHours_Priority_Direct_Transfer-INQUEUECALL-46dd74be-33e6-4b24-86cf-580201d88345.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NS_AfterHours_Priority_Direct_Transfer-INQUEUECALL-46dd74be-33e6-4b24-86cf-580201d88345.yaml"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_AfterHours_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_EHS_Direct_Transfer" {
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_EHS_Direct_Transfer-INQUEUECALL-4a57455a-3e75-4455-b69b-b1fa8f569333.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NS_EHS_Direct_Transfer-INQUEUECALL-4a57455a-3e75-4455-b69b-b1fa8f569333.yaml"
  name              = "[PROD] NS_EHS Direct Transfer"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_AfterHours_Priority_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_EHS_Priority_Direct_Transfer" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_EHS_Priority_Direct_Transfer-INQUEUECALL-21412ad3-6e13-499d-87f0-377bed111929.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NS_EHS_Priority_Direct_Transfer-INQUEUECALL-21412ad3-6e13-499d-87f0-377bed111929.yaml"
  name              = "[PROD] NS_EHS_Priority Direct Transfer"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_EHS_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_Event_Direct_Transfer" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_Event_Direct_Transfer-INQUEUECALL-fbc5e023-4149-4f5b-bc0e-dd1d3af1fd99.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NS_Event_Direct_Transfer-INQUEUECALL-fbc5e023-4149-4f5b-bc0e-dd1d3af1fd99.yaml"
  name              = "[PROD] NS_Event Direct Transfer"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_EHS_Priority_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_Event_Priority_Direct_Transfer" {
  name              = "[PROD] NS_Event_Priority Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_Event_Priority_Direct_Transfer-INQUEUECALL-d685299b-3814-4be2-b1dd-de95f8cd5225.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NS_Event_Priority_Direct_Transfer-INQUEUECALL-d685299b-3814-4be2-b1dd-de95f8cd5225.yaml"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_Priority_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_General_Direct_Transfer" {
  filepath          = "${path.module}/architect_flows/[PROD]_NS_General_Direct_Transfer-INQUEUECALL-900bbfd3-5651-4f7d-86d6-1d3bbcc51819.yaml"
  name              = "[PROD] NS_General Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_General_Direct_Transfer-INQUEUECALL-900bbfd3-5651-4f7d-86d6-1d3bbcc51819.yaml")}"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__HCR_Support_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_Palliative_Direct_Transfer" {
  filepath          = "${path.module}/architect_flows/[PROD]_NS_Palliative_Direct_Transfer-INQUEUECALL-edc6f621-5c27-42f5-b025-07710ac6d130.yaml"
  name              = "[PROD] NS_Palliative Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_Palliative_Direct_Transfer-INQUEUECALL-edc6f621-5c27-42f5-b025-07710ac6d130.yaml")}"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_Event_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_Priority_Direct_Transfer" {
  name              = "[PROD] NS_Priority Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_Priority_Direct_Transfer-INQUEUECALL-5c4be0f8-518e-472a-8feb-8e3de0d4d080.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NS_Priority_Direct_Transfer-INQUEUECALL-5c4be0f8-518e-472a-8feb-8e3de0d4d080.yaml"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_General_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_Yukon_Direct_Transfer" {
  filepath          = "${path.module}/architect_flows/[PROD]_NS_Yukon_Direct_Transfer-INQUEUECALL-c7d6e90c-f78a-4c39-acfa-e2adae5bb8e1.yaml"
  name              = "[PROD] NS_Yukon Direct Transfer"
  type              = "INQUEUECALL"
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_Yukon_Direct_Transfer-INQUEUECALL-c7d6e90c-f78a-4c39-acfa-e2adae5bb8e1.yaml")}"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_Palliative_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__NS_Yukon_Priority_Direct_Transfer" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_NS_Yukon_Priority_Direct_Transfer-INQUEUECALL-dbb8fdcb-bbdf-4acc-bd75-accaabc4bd3a.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_NS_Yukon_Priority_Direct_Transfer-INQUEUECALL-dbb8fdcb-bbdf-4acc-bd75-accaabc4bd3a.yaml"
  name              = "[PROD] NS_Yukon_Priority Direct Transfer"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__NS_Yukon_Direct_Transfer]
}

resource "genesyscloud_flow" "INQUEUECALL__PROD__PAS_General_Direct_Transfer" {
  file_content_hash = "${filesha256("${path.module}/architect_flows/[PROD]_PAS_General_Direct_Transfer-INQUEUECALL-2644cfce-c2cd-4c66-8dc7-01f8f6ad041b.yaml")}"
  filepath          = "${path.module}/architect_flows/[PROD]_PAS_General_Direct_Transfer-INQUEUECALL-2644cfce-c2cd-4c66-8dc7-01f8f6ad041b.yaml"
  name              = "[PROD] PAS_General Direct Transfer"
  type              = "INQUEUECALL"
  depends_on = [genesyscloud_flow.INQUEUECALL__PROD__DS_Pediatric_Direct_Transfer]
}