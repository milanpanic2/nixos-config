# opencode — AI coding agent (TUI), configured declaratively via home-manager's
# programs.opencode module. See https://opencode.ai/docs/config/.
#
# Default model is the local vLLM instance (qwen3.8-27b) served from the k3s
# cluster on localhost:18020. It's an OpenAI-compatible endpoint started with
#   --enable-auto-tool-choice --tool-call-parser qwen3_coder
# so it does NATIVE tool calling — which is what opencode's agents and MCP
# tools rely on. If you move it behind an ingress hostname, change baseURL only.
#
# Everything here lives read-only in the nix store, so:
#   * autoupdate = false  — nix owns the binary; `opencode upgrade` would fail.
#   * mutableSettings stays false (default) — opencode.json is fully declarative;
#     opencode cannot write back to it, which is the point.
{ ... }:

{
  programs.opencode = {
    enable = true;
    # package defaults to pkgs.opencode (1.17.9 in this pin); leave as-is.

    settings = {
      # "<provider-id>/<model-id>", referencing the custom provider below.
      model = "vllm-local/qwen3.8-27b";

      # No data leaves the machine: don't check GitHub for updates (nix owns the
      # binary), never upload conversations to opencode.ai, and don't emit
      # OpenTelemetry trace spans. These are opencode's only outbound features.
      autoupdate = false;
      share = "disabled";
      experimental.openTelemetry = false;

      # Custom OpenAI-compatible provider. opencode loads the @ai-sdk adapter
      # named in `npm` on first use. vLLM runs without --api-key, so any
      # non-empty apiKey satisfies the SDK's required field.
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
          reasoning = true; # qwen3 reasoning parser enabled server-side
        };
      };

      # Permission rules (last matching rule wins). Reads/edits are free; shell
      # commands prompt first. Flip bash to "allow" once you trust the setup.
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
