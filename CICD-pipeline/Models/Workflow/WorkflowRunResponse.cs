using CICD_pipeline.Models;
using CICD_Pipeline.Models;

namespace CICD_pipeline.Models.Workflow
{
    public class WorkflowRunResponse
    {
        public int total_count { get; set; }
        public List<WorkflowRun> workflow_runs { get; set; }
    }    
}
