{
  lib,
  fetchpatch,
  fetchPypi,
  python3Packages,
}:

let
  # The server imports FastMCP from SDK 1. SDK 2 does not provide that module
  mcp = python3Packages.mcp_1 or python3Packages.mcp;
in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "paper-search-mcp";
  version = "0.1.4";
  pyproject = true;

  src = fetchPypi {
    pname = "paper_search_mcp";
    inherit (finalAttrs) version;
    hash = "sha256-NQGmJYQMqzQQ6ZDi8t9RvULKcwCHJFi/1Ev2vx8RiPg=";
  };

  # WORKAROUNDS.md: report source failures as errors instead of empty results
  patches = [
    (fetchpatch {
      url = "https://github.com/openags/paper-search-mcp/commit/f298a3c679d34d498f3cd6c567cc9b3202c28ef4.patch";
      includes = [ "paper_search_mcp/*" ];
      hash = "sha256-WAe058TzuaVWrf/QAb3yZDorpVOHgNuT2jt2ZkontSI=";
    })
  ];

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
})
