namespace CICD_Pipeline.Models
{
    public class TerraformBlock
    {
        public string? Module { get; set; }
        public string? ResourceType { get; set; }
        public string? ResourceName { get; set; }
        public string? ResourceKey { get; set; }
        public string? Name { get; set; }
        public string? Id { get; set; }
        public Dictionary<string, string> Properties { get; set; } = new();
        public List<string> RawBlock { get; set; } = new();
    }
}
