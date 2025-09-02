using System.Security.Claims;

namespace CICD_Pipeline.Models
{
    public class AdminCredentials
    {
        public string? Username { get; set; }
        public string? Password { get; set; }
        public string? Avatar { get; set; }
    }
    public interface IAppLoginState
    {
        
        public bool IsLoggedIn { get; set; }
        public bool IsAdmin { get; set; }
        public string Avtar { get; set; }
        public string UserName { get; set; }
        public string Token { get; set; }
    }

    public class AppLoginState : IAppLoginState
    {
        private readonly IHttpContextAccessor _httpContextAccessor;

        public AppLoginState(IHttpContextAccessor httpContextAccessor)
        {
            _httpContextAccessor = httpContextAccessor;
        }

        private ISession Session => _httpContextAccessor.HttpContext!.Session;

        public bool IsLoggedIn
        {
            get => Session.GetString("IsLoggedIn") == "true";
            set => Session.SetString("IsLoggedIn", value ? "true" : "false");
        }

        public bool IsAdmin
        {
            get => Session.GetString("IsAdmin") == "true";
            set => Session.SetString("IsAdmin", value ? "true" : "false");
        }

        public string Avtar
        {
            get => Session.GetString("gh_avatar") ?? string.Empty;
            set => Session.SetString("gh_avatar", value ?? string.Empty);
        }

        public string UserName
        {
            get => Session.GetString("gh_user") ?? string.Empty;
            set => Session.SetString("gh_user", value ?? string.Empty);
        }

        public string Token
        {
            get => Session.GetString("gh_token") ?? string.Empty;
            set => Session.SetString("gh_token", value ?? string.Empty);
        }
    }

}
