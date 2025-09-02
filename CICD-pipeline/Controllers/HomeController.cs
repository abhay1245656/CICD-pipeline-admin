using System.Diagnostics;
using CICD_Pipeline.Models;
using Microsoft.AspNetCore.Mvc;

namespace CICD_pipeline.Controllers
{
    /// <summary>
    /// Represents the main controller for handling requests to the home page and related views.
    /// </summary>
    /// <remarks>The <see cref="HomeController"/> class provides actions for rendering the home page, privacy
    /// policy,  and error pages. It also manages user authentication state to ensure that certain actions are 
    /// accessible only to logged-in users.</remarks>
    public class HomeController : Controller
    {
        private readonly IAppLoginState _loginState;

        /// <summary>
        /// Initializes a contructor of the <see cref="HomeController"/> class.
        /// </summary>
        /// <param name="loginState">The current login state of the application, used to manage user authentication and session information.</param>
        public HomeController(IAppLoginState loginState)
        {
            _loginState = loginState;
        }

        /// <summary>
        /// Serves as the entry point for the main page of the application.
        /// </summary>
        /// <remarks>Redirects to the login page if the user is not logged in. Otherwise, renders the
        /// default view for the action.</remarks>
        /// <returns>An <see cref="IActionResult"/> that either redirects to the login page or renders the main page view.</returns>
        public IActionResult Index()
        {
            if (!_loginState.IsLoggedIn)
            {
                return RedirectToAction("Login", "Login");
            }

            return View();
        }
        /// <summary>
        /// Displays the Privacy Policy page.
        /// </summary>
        /// <returns>An <see cref="IActionResult"/> that renders the Privacy Policy view.</returns>
        public IActionResult Privacy()
        {
            return View();
        }

        /// <summary>
        /// Returns the error view with details about the current request.
        /// </summary>
        /// <remarks>This method generates an error view using an <see cref="ErrorViewModel"/> that
        /// includes the current request's unique identifier. The request ID is retrieved from the current
        /// activity or the HTTP context trace identifier if no activity is available.</remarks>
        /// <returns>An <see cref="IActionResult"/> that renders the error view.</returns>
        [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
        public IActionResult Error()
        {
            return View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
        }
    }
}
