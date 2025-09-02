using CICD_pipeline.Models;
using CICD_pipeline.Models.Workflow;
using CICD_Pipeline.Models;
using CICD_Pipeline.Service;
using Microsoft.Extensions.Options;
using Newtonsoft.Json.Linq;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using YamlDotNet.RepresentationModel;

namespace CICD_Pipeline.Services
{
    /// <summary>
    /// Git-Hub request handler 
    /// </summary>
    public class GitHubService
    {
        private readonly GithubAccess _settings;

        private readonly IHttpContextAccessor _httpContextAccessor;
        private readonly IAppLoginState _loginState;

        /// <summary>
        /// Initializes a contructor of the <see cref="GitHubService"/> class with the specified configuration options.
        /// </summary>
        /// <param name="options">The configuration options containing GitHub access settings. This parameter cannot be null.</param>
        /// <param name="httpContextAccessor">The HTTP context accessor used to access the current HTTP context, including session data. This parameter cannot be null.</param>
        public GitHubService(IOptions<GithubAccess> options, IHttpContextAccessor httpContextAccessor, IAppLoginState loginState)
        {
            _settings = options.Value;
            _httpContextAccessor = httpContextAccessor;
            _loginState = loginState;
        }

        /// <summary>
        /// Creates and configures a new <see cref="HttpClient"/> instance with default headers for GitHub API requests.
        /// </summary>
        /// <remarks>The returned <see cref="HttpClient"/> is pre-configured with the following headers:
        /// <list type="bullet"> <item> <description><c>Authorization</c>: A Bearer token retrieved from the application
        /// settings.</description> </item> <item> <description><c>User-Agent</c>: Identifies the client as
        /// "GitHubMVC".</description> </item> <item> <description><c>Accept</c>: Specifies the media type
        /// <c>application/vnd.github+json</c> for GitHub API responses.</description> </item> </list></remarks>
        /// <returns>A new <see cref="HttpClient"/> instance configured with the required headers for interacting with the GitHub API.</returns>

        private HttpClient CreateClient(bool runningWorkflow = false)
        {
            var client = new HttpClient();
            var token = _httpContextAccessor.HttpContext.Session.GetString("gh_token");
            client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", runningWorkflow ? token : _settings.Token);
            client.DefaultRequestHeaders.Add("User-Agent", "GitHubMVC");
            client.DefaultRequestHeaders.Add("Accept", "application/vnd.github+json");
            return client;
        }

        /// <summary>
        /// Retrieves a list of workflows associated with the configured GitHub repository.
        /// </summary>
        /// <remarks>This method fetches workflow data from the GitHub Actions API for the repository
        /// specified in the application settings. The returned list contains details about each workflow.</remarks>
        /// <returns>A list of <see cref="WorkflowModel"/> objects representing the workflows in the repository. If no workflows
        /// are found, an empty list is returned.</returns>
        public async Task<List<WorkflowModel>> GetWorkflowsAsync(bool isAuthorize = true)
        {
            using var _http = CreateClient(isAuthorize);
            var url = $"{_settings.GithubURL}/{_settings.Owner}/{_settings.Repo}/actions/workflows";
            try
            {
                var json = await _http.GetStringAsync(url);
                var result = JsonSerializer.Deserialize<WorkflowListResponse>(json);

                return result?.workflows ?? new List<WorkflowModel>();
            }
            catch (Exception ex)
            {
                return await GetWorkflowModelsForUser();
            }
        }

        public async Task<List<WorkflowModel>> GetWorkflowModelsForUser()
        {
            using var _http = CreateClient(false);
            var url = $"{_settings.GithubURL}/{_settings.Owner}/{_settings.Repo}/actions/workflows";
            var json = await _http.GetStringAsync(url);
            var result = JsonSerializer.Deserialize<WorkflowListResponse>(json);
            result.workflows.ForEach(x => x.IsActive = false);
            return result?.workflows ?? new List<WorkflowModel>();

        }

        /// <summary>
        /// Triggers a GitHub Actions workflow for the specified repository and branch.
        /// </summary>
        /// <remarks>This method sends a POST request to the GitHub Actions API to dispatch a workflow
        /// run.  Ensure that the provided inputs contain valid values for the workflow ID, branch, and other required
        /// fields.</remarks>
        /// <param name="inputs">The input parameters required to trigger the workflow, including the workflow ID, branch, and additional
        /// options.</param>
        /// <returns><see langword="true"/> if the workflow was successfully triggered; otherwise, <see langword="false"/>.</returns>
        public async Task<bool> TriggerWorkflowAsync(WorkflowRequestmodel inputs)
        {
            using var _http = CreateClient(true);
            var url = $"{_settings.GithubURL}/{_settings.Owner}/{_settings.Repo}/actions/workflows/{inputs.Id}/dispatches";

            var payloadJson = JsonSerializer.Deserialize<JsonElement>(inputs.Payload);
            var content = JsonSerializer.Serialize(new
            {
                @ref = "master",
                inputs = payloadJson
            });

            var response = await _http.PostAsync(url, new StringContent(content, Encoding.UTF8, "application/json"));

            return response.IsSuccessStatusCode;
        }

        /// <summary>
        /// Retrieves the most recent workflow run for the specified workflow.
        /// </summary>
        /// <remarks>This method uses the GitHub API to fetch workflow run data. Ensure that the provided
        /// <paramref name="workflow"/> contains a valid workflow identifier and that the necessary permissions are in
        /// place to access the workflow runs. The returned workflow run includes additional work plan details fetched separately.</remarks>
        /// <param name="workflow">An object containing the workflow's unique identifier and related input data.</param>
        /// <returns>A <see cref="WorkflowRun"/> object representing the most recent workflow run, including its status and
        /// associated work plan. Returns <see langword="null"/> if no runs are available or the workflow does not exist.</returns>
        public async Task<WorkflowRun?> GetLatestRunAsync(FrontendPlanApplyInput workflow)
        {
            using var _http = CreateClient();
            var url = $"{_settings.GithubURL}/{_settings.Owner}/{_settings.Repo}/actions/workflows/{workflow.Id}/runs";
            var json = await _http.GetStringAsync(url);
            var result = JsonSerializer.Deserialize<WorkflowRunResponse>(json);
            var finalResult = result?.workflow_runs?.FirstOrDefault();
            if (finalResult != null) finalResult.WorkPlan = await GetWorkExport(workflow.Source, finalResult.id);
            return finalResult;
        }

        /// <summary>
        /// Retrieves and processes a Terraform work plan for the specified environment.
        /// </summary>
        /// <remarks>This method fetches a Terraform plan file from a remote repository based on the
        /// provided environment details in <paramref name="payload"/>. The plan file is parsed into individual
        /// Terraform blocks, which are returned as a list. The method also outputs a summary of the parsed blocks to the console.</remarks>
        /// <param name="payload">An object containing the input parameters for the operation, including the target environment where the
        /// Terraform plan is located.</param>
        /// <returns>A list of <see cref="TerraformBlock"/> objects representing the parsed Terraform plan blocks for the specified environment.</returns>
        public async Task<List<TerraformBlock>> GetWorkPlanApplyInput(PlanApplyInput payload, WorkflowRun obj)
        {
            //using var _http = CreateClient();
            //var url = $"https://raw.githubusercontent.com/{_settings.Owner}/{_settings.Repo}/main/environments/{payload.Destination}/plan_{payload.Destination}.txt";
            //var rawText = await _http.GetStringAsync(url);
            //var lines = rawText.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
            //var blocks = TerraformPlanParser.Parse(lines);
            //TerraformPlanParser.PrintSummary(blocks);
            //return blocks;


            using var _http = CreateClient();
            var urlJobs = $"{_settings.GithubURL}/{_settings.Owner}/{_settings.Repo}/actions/runs/{obj.id}/jobs";
            var rawText = await _http.GetStringAsync(urlJobs);
            var result = JsonSerializer.Deserialize<WorkflowJobsResponse>(rawText);
            var finalResult = result?.jobs?.FirstOrDefault();

            if (finalResult?.status == "in_progress" || finalResult?.status == "queued")
            {
                await Task.Delay(5000);
                return await GetWorkPlanApplyInput(payload, obj);
            }



            using var _https = CreateClient();
            var url = $"{_settings.GithubURL}/{_settings.Owner}/{_settings.Repo}/actions/jobs/{finalResult.id}/logs";
            var rawString = await _https.GetStringAsync(url);
            string timestampPattern = @"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d+Z\s?";
            string noTimestamps = Regex.Replace(rawString, timestampPattern, "", RegexOptions.Multiline);




            string pattern =
            @"(?<block># module\.NavigationServices*?" +  // match heading
            @"(?:(?!^# ).)*?)" +  // stop if next block starts
            @"(?=^#|\Z)";         // until next # or end of string

            var match = Regex.Match(noTimestamps, pattern, RegexOptions.Singleline | RegexOptions.Multiline);
            if (match.Success)
            {
                string block = match.Groups["block"].Value.Trim();

                var contents = Regex.Replace(block, @"\x1B\[[0-9;]*[mK]", "");
                string patterns = @"# module\.NavigationServices*?"
                       + @"(?=^# module|\Z)"; // until next block or end of string

                var matchs = Regex.Match(contents, pattern, RegexOptions.Singleline | RegexOptions.Multiline);
                if (matchs.Success)
                {
                    string blockString = matchs.Value.Trim();


                    var liness = blockString.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
                    var blockss = TerraformPlanParser.Parse(liness);
                    return blockss;
                }
            }

            var lines = noTimestamps.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
            var blocks = TerraformPlanParser.Parse(lines);
            return blocks;
        }

        public async Task<List<TerraformBlock>> GetWorkExport(string Source, long Id)
        {
            //using var _http = CreateClient();
            ////environments/dev/exportedflows.tf
            //var urls = $"https://raw.githubusercontent.com/{_settings.Owner}/{_settings.Repo}/main/environments/{Source}/exportedflows.tf";
            //var rawTexts = await _http.GetStringAsync(urls);
            //var linesss = rawTexts.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
            //var blocksss = TerraformPlanParser.ParsePlan(linesss);
            //TerraformPlanParser.PrintSummary(blocksss);
            ////return blocks;





            using var _http = CreateClient();
            var urlJobs = $"{_settings.GithubURL}/{_settings.Owner}/{_settings.Repo}/actions/runs/{Id}/jobs";
            var rawText = await _http.GetStringAsync(urlJobs);
            var result = JsonSerializer.Deserialize<WorkflowJobsResponse>(rawText);
            var finalResult = result?.jobs?.FirstOrDefault();

            if (finalResult?.status == "in_progress")
            {
                await Task.Delay(5000); // Wait 3 seconds before retry
                return await GetWorkExport(Source, Id);
            }



            using var _https = CreateClient();
            var url = $"{_settings.GithubURL}/{_settings.Owner}/{_settings.Repo}/actions/jobs/{finalResult?.id}/logs";
            var rawString = await _https.GetStringAsync(url);

            string timestampPattern = @"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d+Z\s?";
            string noTimestamps = Regex.Replace(rawString, timestampPattern, "", RegexOptions.Multiline);


            var contents = Regex.Replace(noTimestamps, @"\x1B\[[0-9;]*[mK]", "");

            //string pattern = @"# genesyscloud_tf_export\.export_scripts\[0\].*?"   // resource heading
            //           + @"(?=^#|\Z)"; // until next block or end


            string pattern = @"# genesyscloud_tf_export\.export_scripts\[0\] will be created\s+" +
                         @"\+ resource\s+""genesyscloud_tf_export""\s+""export_scripts""\s*\{.*?\n\s*\}";

            Match match = Regex.Match(contents, pattern, RegexOptions.Singleline | RegexOptions.Multiline);
            if (match.Success)
            {
                Console.WriteLine("Extracted Block:\n");
                Console.WriteLine(match.Value.Trim());

                var dfvdf = match.Value.Trim();
                var liness = dfvdf.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
                var blockss = TerraformPlanParser.ParsePlan(dfvdf);
                return blockss;
            }
            return new List<TerraformBlock>{ };
        }

        public async Task<WorkflowPopupOutput> GetActionInputHtml(string name)
        {
            using var _https = CreateClient();
            var url = $"{_settings.GithubURL}/{_settings.Owner}/{_settings.Repo}/contents/{name}";
            var rawString = await _https.GetStringAsync(url);
            var jobject = JObject.Parse(rawString)["content"];
            var content = Convert.FromBase64String(jobject.ToString());
            var encoded = UTF8Encoding.UTF8.GetString(content);
            var inputs = ParseWorkflowInputs(encoded);
            var htmlForm = GenerateHtmlForm(inputs);
            var result = new WorkflowPopupOutput { };
            result.HtmlContent = htmlForm;
            result.Inputs = inputs.Select(x => x.Name).ToList();
            return result;
        }

        public static List<WorkflowInput> ParseWorkflowInputs(string yamlContent)
        {
            var inputs = new List<WorkflowInput>();
            var yaml = new YamlStream();
            yaml.Load(new StringReader(yamlContent));

            var root = (YamlMappingNode)yaml.Documents[0].RootNode;
            if (!root.Children.ContainsKey("on")) return inputs;

            var onNode = (YamlMappingNode)root.Children[new YamlScalarNode("on")];
            if (!onNode.Children.ContainsKey("workflow_dispatch")) return inputs;

            var dispatchNode = (YamlMappingNode)onNode.Children[new YamlScalarNode("workflow_dispatch")];
            if (!dispatchNode.Children.ContainsKey("inputs")) return inputs;

            var inputsNode = (YamlMappingNode)dispatchNode.Children[new YamlScalarNode("inputs")];

            foreach (var input in inputsNode.Children)
            {
                var name = ((YamlScalarNode)input.Key).Value;
                var details = (YamlMappingNode)input.Value;

                var wfInput = new WorkflowInput
                {
                    Name = name,
                    Description = details.Children.ContainsKey("description")
                        ? ((YamlScalarNode)details.Children["description"]).Value
                        : "",
                    Type = details.Children.ContainsKey("type")
                        ? ((YamlScalarNode)details.Children["type"]).Value
                        : "string",
                    Required = details.Children.ContainsKey("required") &&
                               bool.Parse(((YamlScalarNode)details.Children["required"]).Value ?? "false"),
                    Default = details.Children.ContainsKey("default")
                        ? ((YamlScalarNode)details.Children["default"]).Value
                        : ""
                };

                if (details.Children.ContainsKey("options"))
                {
                    var optionsNode = (YamlSequenceNode)details.Children["options"];
                    wfInput.Options = optionsNode.Select(o => ((YamlScalarNode)o).Value).ToList();
                }

                inputs.Add(wfInput);
            }

            return inputs;
        }
        public static string GenerateHtmlForm(List<WorkflowInput> inputs)
        {
            var sb = new StringBuilder();
            sb.AppendLine("<span class=\"close-btn\" id=\"closeModalBtn\" onclick='CloseModal()'>&times;</span>");
            sb.AppendLine("<form id='workflowInputs' style='padding: 20px;\r\ndisplay: flex\r\n;\r\nflex-direction: column;\r\njustify-content: space-between;\r\ngap: 20px;'>");
            sb.AppendLine(" <div id=\"loaderOverlay\" class=\"loader-overlay\" style=\"display: none;\">\r\n                <div class=\"loader\"></div>\r\n            </div>");
            foreach (var input in inputs)
            {
                sb.AppendLine("<div class='form-group'>");
                sb.AppendLine($"<label for='{input.Name}'>{input.Description} ({input.Name})</label>");

                switch (input.Type)
                {
                    case "choice":
                        sb.AppendLine($"<select name='{input.Name}' id='{input.Name}' class='form-control'>");
                        foreach (var option in input.Options)
                        {
                            var selected = option == input.Default ? "selected" : "";
                            sb.AppendLine($"<option value='{option}' {selected}>{option}</option>");
                        }
                        sb.AppendLine("</select>");
                        break;

                    case "boolean":
                        sb.AppendLine("<div>");
                        sb.AppendLine($"<input type='checkbox' id='{input.Name}' name='{input.Name}' value='true'>");
                        sb.AppendLine($"<label for='{input.Name}'>True</label>");
                        sb.AppendLine("</div>");
                        break;
                    case "string":
                    default:
                        var required = input.Required ? "required" : "";
                        sb.AppendLine($"<input type='text' id='{input.Name}' name='{input.Name}' " +
                                      $"value='{input.Default}' {required} class='form-control'/>");
                        break;
                }

                sb.AppendLine("</div>");
            }

            sb.AppendLine("<button onclick='submitForm(event)'>Run Workflow</button>");
            sb.AppendLine("</form>");
            return sb.ToString();
        }


    }
}
