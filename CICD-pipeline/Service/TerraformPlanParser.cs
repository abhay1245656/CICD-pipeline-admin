using CICD_pipeline.Models;
using CICD_Pipeline.Models;
using System.Text.RegularExpressions;
using static System.Net.Mime.MediaTypeNames;

namespace CICD_Pipeline.Service
{
    public static class TerraformPlanParser
    {
        /// <summary>
        /// This method parses a Terraform plan output and extracts blocks of resources.
        /// This will filterout the lines that contain module information and extract the resource type, name, and properties.
        /// </summary>
        /// <param name="lines"></param>
        /// <returns></returns>
        public static List<TerraformBlock> Parse(string[] lines)
        {
            var blocks = new List<TerraformBlock>();
            TerraformBlock? currentBlock = null;
            bool insideBlock = false;
            bool firstSymbolLine = true;

            foreach (var line in lines)
            {
                if (line.Contains("module."))
                {
                    if (insideBlock && currentBlock != null)
                    {
                        blocks.Add(currentBlock);
                    }

                    currentBlock = new TerraformBlock
                    {
                        RawBlock = new List<string> { line }
                    };
                    
                    var match = Regex.Match(line, @"module\.(.*)");
                    if (match.Success)
                        currentBlock.ResourceType = match.Groups[1].Value ?? "Resource type not found!";

                    insideBlock = true;
                    firstSymbolLine = true;
                    continue;
                }

                if (insideBlock && currentBlock != null)
                {
                    currentBlock.RawBlock.Add(line);
                    if (line.TrimStart().StartsWith("id"))
                    {
                        var idMatchAdded = Regex.Match(line, @"id\s*=\s*""([^""]+)""");
                        if (idMatchAdded.Success)
                        {
                            currentBlock.Id = idMatchAdded.Groups[1].Value;
                        }

                    }
                    else if (line.TrimStart().StartsWith("name"))
                    {
                        var namesMatchAdded = Regex.Match(line, @"name\s*=\s*""([^""]+)""");
                        if (namesMatchAdded.Success)
                        {
                            currentBlock.Name = namesMatchAdded.Groups[1].Value;
                        }

                        var nameMatchAdded = Regex.Match(line, @"[+] name\s*=\s*""([^""]+)""");
                        
                        if (nameMatchAdded.Success)
                        {
                            currentBlock.Name = "Added " + nameMatchAdded.Groups[1].Value;
                        }

                        var nameMatchDeleted = Regex.Match(line, @"[-] name\s*=\s*""([^""]+)""");
                        if (nameMatchDeleted.Success)
                        {
                            currentBlock.Name = "Deleted " + nameMatchDeleted.Groups[1].Value;
                        }
                        var nameMatchModified = Regex.Match(line, @"id\s*=\s*""([^""]+)""");
                        if (nameMatchModified.Success)
                        {
                            currentBlock.Name = "Modified " + nameMatchModified.Groups[1].Value;
                        }


                    }
                    else if (string.IsNullOrEmpty(currentBlock.Name))
                    {
                        currentBlock.Name = "Resource name not identified!";
                    }

                    if (!firstSymbolLine && Regex.IsMatch(line.TrimStart(), @"^[\+\-\~]\s+\w+"))
                    {
                        var modifiedMatch = Regex.Match(line.Trim(), @"^~\s+(\w+)\s*=\s*""([^""]*)""\s*->\s*""([^""]*)""");
                        if (modifiedMatch.Success)
                        {
                            var key = modifiedMatch.Groups[1].Value.Trim();
                            var oldValue = modifiedMatch.Groups[2].Value.Trim();
                            var newValue = modifiedMatch.Groups[3].Value.Trim();
                            currentBlock.Properties[$"~ {key}"] = $"'{oldValue}' → '{newValue}'";
                        }
                        else
                        {
                            var kvMatch = Regex.Match(line.Trim(), @"^[\+\-]\s+(\w+)\s*=\s*(.+)");
                            if (kvMatch.Success)
                            {
                                var symbol = line.Trim()[0]; // + or -
                                var key = kvMatch.Groups[1].Value.Trim();
                                var value = kvMatch.Groups[2].Value.Trim();
                                currentBlock.Properties[$"{symbol} {key}"] = value;
                            }
                        }
                    }

                    if (Regex.IsMatch(line.TrimStart(), @"^[-\+\~]\sresource"))
                        firstSymbolLine = false;
                    
                }
            }

            if (insideBlock && currentBlock != null)
            {
                blocks.Add(currentBlock);
            }

            return blocks;
        }
        public static List<TerraformBlock> ParsePlan(string terraformOutput)
        {
            var resources = new List<TerraformBlock>();
            var lines = terraformOutput.Split('\n');

            var keyValuePattern = new Regex(@"^\s*\+\s*(\w+)\s*=\s*(.+)$");
            var resourceHeaderPattern = new Regex(@"resource\s+""([^""]+)""\s+""([^""]+)""");

            TerraformBlock currentResource = null;
            bool insideResource = false;
            string currentArrayKey = null;
            List<string> arrayValues = new();

            foreach (var rawLine in lines)
            {
                var line = rawLine.TrimEnd();

                if (!insideResource)
                {
                    var match = resourceHeaderPattern.Match(line);
                    if (match.Success)
                    {
                        currentResource = new TerraformBlock
                        {
                            ResourceType = match.Groups[1].Value,
                            Name = match.Groups[2].Value
                        };
                        insideResource = true;
                    }
                    continue;
                }

                if (line.Trim() == "}")
                {
                    if (currentArrayKey != null)
                    {
                        currentResource.Properties[currentArrayKey] = string.Join(", ", arrayValues);
                        currentArrayKey = null;
                        arrayValues = new List<string>();
                    }

                    resources.Add(currentResource);
                    currentResource = null;
                    insideResource = false;
                    continue;
                }

                if (currentArrayKey != null)
                {
                    if (line.Trim() == "]")
                    {
                        currentResource.Properties[currentArrayKey] = string.Join(", ", arrayValues);
                        currentArrayKey = null;
                        arrayValues = new List<string>();
                    }
                    else
                    {
                        var cleaned = line.Trim().Trim('+', ' ', '"', ',');
                        cleaned = cleaned.Replace(@"\\", @"\").Replace(@"\-", "-");
                        arrayValues.Add(cleaned);
                    }
                    continue;
                }

                var kvMatch = keyValuePattern.Match(line);
                if (kvMatch.Success)
                {
                    var key = kvMatch.Groups[1].Value;
                    var value = kvMatch.Groups[2].Value.Trim();

                    if (value == "[")
                    {
                        currentArrayKey = key;
                    }
                    else
                    {
                        if (value.StartsWith("\"") && value.EndsWith("\""))
                            value = value.Trim('"');
                        value = value.Replace(@"\\", @"\").Replace(@"\-", "-");
                        currentResource.Properties[key] = value;
                    }
                }
            }

            return resources;
        }
    }
}
