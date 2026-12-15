{
  lib,
  python3Packages,
  src,
}:

let
  inherit (builtins.fromTOML (builtins.readFile "${src}/pyproject.toml")) project;
  # The server imports FastMCP from SDK 1. SDK 2 does not provide that module
  mcp = python3Packages.mcp_1 or python3Packages.mcp;
in
python3Packages.buildPythonApplication {
  pname = project.name;
  inherit (project) version;
  inherit src;
  pyproject = true;

  build-system = [ python3Packages.hatchling ];

  # The server does not import the separate fastmcp distribution
  pythonRemoveDeps = [ "fastmcp" ];

  dependencies =
    with python3Packages;
    [
      beautifulsoup4
      feedparser
      httpx
      lxml
      mcp
      pypdf
      requests
      socksio
    ]
    ++ (mcp.optional-dependencies.cli or [ ]);

  # The upstream tests need live search services
  doCheck = false;

  pythonImportsCheck = [
    "paper_search_mcp"
    "paper_search_mcp.cli"
    "paper_search_mcp.server"
  ];

  meta = {
    description = "Search and read academic papers through MCP";
    homepage = "https://github.com/openags/paper-search-mcp";
    license = lib.licenses.mit;
    mainProgram = "paper-search-mcp";
    platforms = lib.platforms.all;
  };
}
