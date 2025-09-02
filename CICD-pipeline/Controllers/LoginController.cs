using CICD_pipeline.Models;
using CICD_Pipeline.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;

namespace CICD_pipeline.Controllers
{
    /// <summary>
    /// Provides actions for handling user login and logout functionality.
    /// </summary>
    /// <remarks>This controller manages the login state of the application, allowing users to log in and out.
    /// It uses <see cref="AdminCredentials"/> for validating login credentials and <see cref="AppLoginState"/>  to
    /// track the current login state. The login view is displayed for unauthenticated users, and authenticated  users
    /// are redirected to the home page.</remarks>
    public class LoginController : Controller
    {
        private readonly AdminCredentials _admin;
        private readonly IAppLoginState _appLogin;
        private readonly IHttpContextAccessor _httpContextAccessor;
        private readonly GitHubAuthSettings _authSettings;

        /// <summary>
        /// Constructor
        /// </summary>
        /// <param name="adminOptions"></param>
        /// <param name="loginState"></param>
        public LoginController(IOptions<AdminCredentials> adminOptions, IAppLoginState loginState,
            IHttpContextAccessor httpContextAccessor,
             IOptions<GitHubAuthSettings> authOptions)
        {
            _admin = adminOptions.Value;
            _appLogin = loginState;
            _httpContextAccessor = httpContextAccessor;
            _authSettings = authOptions.Value;
        }

        /// <summary>
        /// Displays the login page or redirects to the home page if the user is already logged in.
        /// </summary>
        /// <returns>A <see cref="IActionResult"/> that renders the login view if the user is not logged in,  or redirects to the
        /// home page if the user is already logged in.</returns>
        [HttpGet]
        public IActionResult Login()
        {
            if (_appLogin.IsLoggedIn)
                return RedirectToAction("Index", "Home");

            return View();
        }

        /// <summary>
        /// Authenticates a user based on the provided login credentials.
        /// </summary>
        /// <remarks>The method validates the provided credentials against a predefined administrator
        /// account.  If the credentials are valid, the user is marked as logged in and redirected to the home page.
        /// Otherwise, an error is added to the model state, and the login view is returned.</remarks>
        /// <param name="model">The login information, including username and password.</param>
        /// <returns>A redirect to the home page if authentication is successful; otherwise,  the login view with an error
        /// message indicating invalid credentials.</returns>
        [HttpPost]
        public IActionResult Login(LoginViewModel model)
        {
            if (ModelState.IsValid && model.Username == _admin.Username && model.Password == _admin.Password)
            {
                _appLogin.IsLoggedIn = true;
                _appLogin.Avtar = _admin.Avatar;
                _appLogin.UserName = _admin.Username;
                return RedirectToAction("Index", "Home");
            }

            ModelState.AddModelError("", "Invalid credentials");
            return View(model);
        }

        /// <summary>
        /// Logs the user out of the application and redirects to the login page.
        /// </summary>
        /// <returns>A <see cref="IActionResult"/> that redirects the user to the login page.</returns>
        [HttpGet("logout")]
        public async Task<IActionResult> Logout()
        {
            var token = _httpContextAccessor.HttpContext?.Session.GetString("gh_token");

            if (!string.IsNullOrEmpty(token))
            {
                using var client = new HttpClient();
                var authValue = Convert.ToBase64String(
                    Encoding.UTF8.GetBytes($"{_authSettings.ClientId}:{_authSettings.ClientSecret}")
                );

                client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Basic", authValue);
                client.DefaultRequestHeaders.Add("User-Agent", "GitHubMVC");

                var body = new { access_token = token };
                var content = new StringContent(JsonSerializer.Serialize(body), Encoding.UTF8, "application/json");

                var url = $"https://api.github.com/applications/{_authSettings.ClientId}/token";

                var request = new HttpRequestMessage(HttpMethod.Delete, url)
                {
                    Content = content
                };

                var response = await client.SendAsync(request);
                response.EnsureSuccessStatusCode();
            }

            _httpContextAccessor.HttpContext?.Session.Clear();
            _appLogin.IsLoggedIn = false;
            _appLogin.IsAdmin = false;
            _appLogin.UserName = "";
            _appLogin.Avtar = "";
            _appLogin.Token = "";

            return RedirectToAction("Login");
        }

    }
}
