namespace CICD_pipeline.Models.Workflow
{
    public class WorkflowModel
    {
        public long id { get; set; }
        public string name { get; set; }
        public string path { get; set; }
        public string state { get; set; }
        public bool IsActive { get; set; } = true;
    }
}
