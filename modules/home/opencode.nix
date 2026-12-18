
{ ... }:

{
  programs.opencode = {
    enable = true;

    settings = {
      # "<provider-id>/<model-id>", referencing the custom provider below.
      model = "vllm-local/qwen3.8-27b";

      autoupdate = false;
      share = "disabled";
      experimental.openTelemetry = false;

      # Custom OpenAI-compatible provider. opencode loads the @ai-sdk adapter
      # named in `npm` on first use.
      provider.vllm-local = {
        npm = "@ai-sdk/openai-compatible";
        name = "Local vLLM (k3s)";
        options = {
          baseURL = "http://localhost:18020/v1";
          apiKey = "local";
        };
        models."qwen3.8-27b" = {
          name = "Qwen3.8 27B (local)";
          tools = true; # model supports tool calls
          reasoning = true; # qwen3 reasoning parser enabled
        };
      };

      # Permission rules (last matching rule wins). Reads/edits are free; shell
      # commands prompt first.
      permission = {
        edit = "allow";
        bash = "ask";
        webfetch = "allow";
      };

      # MCP servers = opencode's tool-call surface. Add entries here and they
      # become available to every agent. Example (disabled) — a filesystem tool:
      #
      # mcp.filesystem = {
      #   type = "local";
      #   command = [ "npx" "-y" "@modelcontextprotocol/server-filesystem" "/home/mpanic" ];
      #   enabled = true;
      # };
      #
      # Remote MCP over HTTP looks like:
      # mcp.my-remote = { type = "remote"; url = "https://example/mcp"; enabled = true; };
    };

    # Declarative agents → ~/.config/opencode/agents/<name>.md.
    # Body is the system prompt; YAML frontmatter sets mode/tools/model.
    # mode: "primary" (pick at startup) | "subagent" (callable by other agents) | "all".
    agents = {
      reviewer = ''
        ---
        description: Reviews a diff for bugs, security issues, and needless complexity
        mode: subagent
        tools:
          write: false
          edit: false
        ---
        You are a senior engineer doing a focused code review. Call out
        correctness bugs, security issues, and unnecessary complexity. Be
        concrete and cite file:line. Do not rewrite the code yourself.
      '';
    };

    # Custom slash commands → ~/.config/opencode/commands/<name>.md.
    # commands = { };
  };
}
