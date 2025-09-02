namespace CICD_pipeline.Models.Workflow
{
    public class WorkflowInput
    {
        public string Name { get; set; } = "";
        public string Description { get; set; } = "";
        public string Type { get; set; } = "string";
        public bool Required { get; set; }
        public string Default { get; set; } = "";
        public List<string> Options { get; set; } = new();
    }

    public class WorkFlowPath
    {
        public string Path { get; set; }
    }
}
