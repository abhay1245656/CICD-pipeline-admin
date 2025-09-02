using System.Text.Json.Serialization;

namespace CICD_pipeline.Models.Workflow
{
    public class WorkflowRequestmodel
    {
        public string Id { get; set; }
        public string Payload { get; set; }
        public string Branch { get; set; }
        public string WorkFlowName { get; set; }
    }

    public class FrontendPlanApplyInput
    {
        public string Id { get; set; }
        public string Branch { get; set; }

        [JsonPropertyName("source_env")]
        public string Source { get; set; }

        [JsonPropertyName("destination_env")]
        public string Destination { get; set; }

        public string Option { get; set; }

        [JsonPropertyName("export_flows")]
        public bool ExportFlows { get; set; }

        [JsonPropertyName("export_scripts")]
        public bool ExportScripts { get; set; }

        [JsonPropertyName("workFlowName")]
        public string WorkFlowName { get; set; }
    }

    public class PlanApplyInput
    {
        public string Id { get; set; }
        public string Branch { get; set; }
        public string Source { get; set; }
        public string Destination { get; set; }
        public string Option { get; set; }
    }

    public class ExportResourcesInput
    {
        public string Id { get; set; }
        public string Branch { get; set; }
        public string Source { get; set; }
        public bool ExportFlows { get; set; }
        public bool ExportScripts { get; set; }
    }
}
