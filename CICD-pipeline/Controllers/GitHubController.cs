using CICD_pipeline.Models.Workflow;
using CICD_Pipeline.Models;
using CICD_Pipeline.Services;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Mvc;
using System.Net.Http.Headers;
using System.Text.Json;

namespace CICD_pipeline.Controllers
{
    /// <summary>
    /// This is Git-Hub controller used to handle git requests.
    /// </summary>
    public class GitHubController : Controller
    {
        private readonly GitHubService _gitHubService;
        private readonly IAppLoginState _loginState;

        /// <summary>
        /// Initializes a new instance of the <see cref="GitHubController"/> class.
        /// </summary>
        /// <param name="loginState">The current application login state, used to manage user authentication and session information.</param>
        /// <param name="gitHubService">The service used to interact with GitHub APIs for performing operations such as fetching repositories or user data.</param>
        public GitHubController(IAppLoginState loginState, GitHubService gitHubService)
        {
            _loginState = loginState;
            _gitHubService = gitHubService;
        }

        /// <summary>
        /// Displays the main view for workflows if the user is logged in; otherwise, redirects to the login page.
        /// </summary>
        /// <returns>An <see cref="ActionResult"/> that represents the rendered view of workflows if the user is logged in,  or a redirection to the login page if the user is not logged in.</returns>

        public async Task<ActionResult> Index()
        {
            if (!_loginState.IsLoggedIn)
            {
                return RedirectToAction("Home", "Login");
            }
            var workflows = await _gitHubService.GetWorkflowsAsync();
            await GetWorkflows();
            return View(workflows);
        }
        /// <summary>
        /// Retrieves the list of workflows from the GitHub service and returns them as a JSON result.
        /// </summary>
        /// <remarks>If the user is not logged in, the method redirects to the "Login" action of the "Home" controller. Otherwise,
        /// it retrieves workflows asynchronously from the GitHub service and returns them in JSON format.</remarks>
        /// <returns>A <see cref="Task{TResult}"/> representing the asynchronous operation.  The result contains an 
        /// <see cref="IActionResult"/> that is either a JSON representation of the workflows  or a redirection to the login page if the user is not logged in.</returns>
        public async Task<IActionResult> GetWorkflows()
        {
            if (!_loginState.IsLoggedIn)
            {
                return RedirectToAction("Login", "Home");
            }
            var workflows = await _gitHubService.GetWorkflowsAsync();
            return Json(workflows);
        }

        /// <summary>
        /// Triggers a GitHub workflow and retrieves the status of the latest workflow run.
        /// </summary>
        /// <remarks>This method first attempts to trigger the specified GitHub workflow using the provided identifier. If the workflow is successfully triggered,
        /// it retrieves details about the latest workflow run. The response includes information such as the run's status, conclusion, creation time, 
        /// and a link to the run's details on GitHub.</remarks>
        /// <param name="request">The request body containing the workflow identifier.</param>
        /// <returns>A JSON result indicating whether the workflow was successfully triggered and providing details about the
        /// latest workflow run, including its status, conclusion, creation time, URL, and work plan.</returns>
        [HttpPost]
        public async Task<JsonResult> RunWorkflow([FromBody] WorkflowRequestmodel request)
        {
            var triggered = await _gitHubService.TriggerWorkflowAsync(request);
            if (!triggered)
                return Json(new { success = false, status = "Failed to Trigger" });

            var options = new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            };

            var inputs = JsonSerializer.Deserialize<FrontendPlanApplyInput>(request.Payload, options);
            inputs.Id = request.Id;
            inputs.WorkFlowName = request.WorkFlowName;
            inputs.Branch = inputs.Branch;
            var run = await _gitHubService.GetLatestRunAsync(inputs);
            return Json(new
            {
                success = true,
                status = run?.status ?? "Unknown",
                conclusion = run?.conclusion,
                createdAt = run?.created_at.ToString("g"),
                url = run?.html_url,
                workplan = run?.WorkPlan
            });
        }

        public async Task<IActionResult> GetWorkflowInputs([FromBody] WorkFlowPath path)
        {
            var result = await _gitHubService.GetActionInputHtml(path.Path);
            return Ok(result);
        }

        [HttpGet("login-github")]
        public IActionResult LoginWithGitHub(string returnUrl = "/")
        {
            var redirectUrl = Url.Action("GitHubResponse", "GitHub", new { returnUrl });
            var properties = new AuthenticationProperties { RedirectUri = redirectUrl };
            return Challenge(properties, "GitHub");
        }

        [HttpGet("github-response")]
        public async Task<IActionResult> GitHubResponse(string returnUrl = "/")
        {
            var accessToken = await HttpContext.GetTokenAsync("access_token");
            var username = User.FindFirst(System.Security.Claims.ClaimTypes.Name)?.Value;
            HttpContext.Session.SetString("gh_token", accessToken ?? "");
            HttpContext.Session.SetString("gh_user", username ?? "");
            using var client = new HttpClient();
            client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
            client.DefaultRequestHeaders.Add("User-Agent", "GitHubMVC");

            var response = await client.GetAsync("https://api.github.com/user");
            var avatarUrl = "";
            if (response.IsSuccessStatusCode)
            {
                var json = await response.Content.ReadAsStringAsync();
                var userData = System.Text.Json.JsonDocument.Parse(json);

                avatarUrl = userData.RootElement.GetProperty("avatar_url").GetString();
                HttpContext.Session.SetString("gh_avatar", avatarUrl ?? "");
            }

            _loginState.Token = accessToken ?? "";
            _loginState.UserName = username ?? "";
            _loginState.Avtar = avatarUrl ?? "";
            _loginState.IsLoggedIn = true;
            return Redirect("/");
        }


    }
}
