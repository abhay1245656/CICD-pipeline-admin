using CICD_Pipeline.Models;

namespace CICD_pipeline.Models.Workflow
{
    public class WorkflowRun
    {
        public long id { get; set; }
        public string name { get; set; }
        public string status { get; set; }
        public string conclusion { get; set; }
        public DateTime created_at { get; set; }
        public DateTime updated_at { get; set; }
        public string html_url { get; set; }
        public int run_number { get; set; }
        public List<TerraformBlock> WorkPlan { get; set; }
    }
}
