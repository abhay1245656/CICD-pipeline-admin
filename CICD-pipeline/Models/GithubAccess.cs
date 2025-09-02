namespace CICD_pipeline.Models
{
    public class GithubAccess
    {
        public string Token { get; set; }
        public string Owner { get; set; }
        public string Repo { get; set; }
        public string GithubURL { get; set; }
    }
    public class GitHubAuthSettings
    {
        public string ClientId { get; set; }
        public string ClientSecret { get; set; }
    }

}
