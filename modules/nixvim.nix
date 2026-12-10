# Neovim, configured end-to-end via nixvim. No ~/.config/nvim, no runtime plugin
# manager — edit this file and `nixos-rebuild switch`. Minimal but IDE-grade for
# Python; VSCodium Dark+ look. Leader is <Space>. Launch from a project dev shell
# so the LSP and <leader>r pick up its interpreter.
{ pkgs, config, ... }:

{
  # ripgrep → Telescope live_grep; fd → find_files; symbols-only → icon glyphs
  # (a few MB vs ~GB for the full nerd-fonts), used via fontconfig fallback.
  home.packages = with pkgs; [
    ripgrep
    fd
    nerd-fonts.symbols-only
  ];

  programs.nixvim = {
    enable = true;
    defaultEditor = true; # sets $EDITOR/$VISUAL
    viAlias = true;
    vimAlias = true;

    # Yank/put go through the system clipboard.
    clipboard.register = "unnamedplus";

    # Both Wayland and X11 backends on PATH; Neovim auto-detects from the session.
    extraPackages = with pkgs; [
      wl-clipboard
      xclip
    ];

    opts = {
      number = true; # line numbers
      mouse = "a"; # full mouse
      signcolumn = "yes"; # stop the gutter jumping when diagnostics appear
      cursorline = true;
      guicursor = "n-v-c:block,i-ci-ve:ver25-blinkwait200-blinkon200-blinkoff200,r-cr-o:hor20"; # blink insert caret
      termguicolors = true; # 24-bit colour so the theme renders correctly
      # Off so a stale swap from an unclean exit can't block opening files;
      # undofile keeps history across sessions instead.
      swapfile = false;
      undofile = true;
      autoread = true; # pick up on-disk changes (see the checktime autocmd below)
      wrap = false;
      scrolloff = 6;
      updatetime = 300; # faster diagnostics / hover

      # 4-space soft tabs — Python default; ruff reformats anyway.
      expandtab = true;
      shiftwidth = 4;
      tabstop = 4;

      ignorecase = true; # case-insensitive search...
      smartcase = true; # ...unless the query has a capital
      hlsearch = true; # highlight matches — but auto-cleared (see extraConfigLua)
      incsearch = false; # highlight matches but don't jump around while typing
      splitright = true;
      splitbelow = true;
    };

    globals.mapleader = " ";

    # --- Look: VSCodium Default Dark+ ------------------------------------------
    extraPlugins = with pkgs.vimPlugins; [
      vscode-nvim
      glance-nvim # VSCodium-style peek block for definitions/references
      symbol-usage-nvim # inline "N references" counts above functions
    ];
    extraConfigLua = ''
      require('vscode').setup({ italic_comments = true })
      vim.cmd.colorscheme('vscode')

      -- Inline diagnostics, like PyCharm's squiggles + end-of-line message.
      vim.diagnostic.config({
        virtual_text = true,
        signs = true,
        underline = true,
        severity_sort = true,
        update_in_insert = false,
      })

      -- Search highlights persist (all matches stay "preselected") until you
      -- clear them with <Esc> (mapped below).

      -- Auto-reload files changed on disk when you haven't edited them here.
      local reloadgrp = vim.api.nvim_create_augroup('auto_reload', { clear = true })
      vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold', 'CursorHoldI' }, {
        group = reloadgrp,
        command = 'checktime',
      })
      vim.api.nvim_create_autocmd('FileChangedShellPost', {
        group = reloadgrp,
        callback = function()
          vim.notify('File changed on disk — reloaded', vim.log.levels.WARN)
        end,
      })

      -- Run the current file in a bottom terminal split, using the project's
      -- .venv/bin/python if present, else python3 from the launching shell.
      vim.keymap.set('n', '<leader>r', function()
        local file = vim.fn.expand('%:p')
        local venv = vim.fn.getcwd() .. '/.venv/bin/python'
        local py = (vim.fn.filereadable(venv) == 1) and venv or 'python3'
        vim.cmd('botright split | resize 15 | terminal ' .. py .. ' ' .. vim.fn.shellescape(file))
        vim.cmd('startinsert')
      end, { desc = 'Run current Python file' })

      -- Leave terminal insert-mode with <Esc> so you can scroll the output.
      vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]], { desc = 'Terminal: normal mode' })

      -- GUI-style undo/redo: Ctrl-z undo, Ctrl-y redo (Ctrl-Shift-z redo only on
      -- kitty-protocol terminals; Konsole sends it as Ctrl-z). u / Ctrl-r still work.
      vim.keymap.set({ 'n', 'i', 'v' }, '<C-z>', '<cmd>undo<CR>', { desc = 'Undo' })
      vim.keymap.set({ 'n', 'i', 'v' }, '<C-y>', '<cmd>redo<CR>', { desc = 'Redo' })
      vim.keymap.set({ 'n', 'i', 'v' }, '<C-S-z>', '<cmd>redo<CR>', { desc = 'Redo' })

      -- Granular undo: drop an undo breakpoint on space/sentence punctuation so
      -- Ctrl-z walks back a chunk at a time, not the whole insert session. (Not
      -- on <CR>/brackets — mini.pairs owns those.)
      for _, k in ipairs({ '<Space>', '.', ',', ';', ':', '!', '?' }) do
        vim.keymap.set('i', k, k .. '<C-g>u', { desc = 'Insert ' .. k .. ' + undo breakpoint' })
      end

      -- Peek definitions/references in a VSCodium-style block (glance.nvim): the
      -- result list plus a live code preview. <CR> jumps, q / <Esc> closes. The
      -- before_open hook runs `normal! m'` so the spot you peeked FROM lands on
      -- the jumplist — that's what makes <C-o> / Alt+Left come back (Glance's own
      -- jump only pushes the tagstack, i.e. <C-t>).
      require('glance').setup({
        border = { enable = true },
        -- Open every file group expanded, so all references show at once.
        folds = { folded = false },
        -- Double-click a result to jump to it (single click selects + previews);
        -- merged into Glance's default list mappings via tbl_deep_extend.
        mappings = {
          list = {
            ['<2-LeftMouse>'] = require('glance').actions.jump,
          },
        },
        hooks = {
          before_open = function(_results, open, _jump, _method)
            vim.cmd("normal! m'")
            open(_results)
          end,
        },
      })

      -- Inline "N references" count above each function/method/class, like
      -- VSCodium's codelens. symbol-usage queries the LSP itself (basedpyright
      -- doesn't emit reference codelenses), so it works where codelens doesn't.
      require('symbol-usage').setup()

      -- Neovim's built-in tag-jump mouse maps (g<LeftMouse> / <C-RightMouse> →
      -- <C-]> / <C-t>) throw "E433: No tags file" in an LSP project with no tags.
      -- We override <C-LeftMouse> below; disable the rest so no Ctrl/Alt+click
      -- variant can trigger a tag jump.
      for _, lhs in ipairs({ 'g<LeftMouse>', '<C-RightMouse>', 'g<RightMouse>' }) do
        pcall(vim.keymap.set, 'n', lhs, '<Nop>', { desc = 'disabled (LSP, no tags)' })
      end

      -- Mouse. We move the cursor to the CLICK via getmousepos() instead of
      -- injecting <LeftMouse>: feeding <LeftMouse> back while Ctrl is still held
      -- gets re-read as <C-LeftMouse>, firing Neovim's hardcoded Ctrl-click tag
      -- jump (<C-]>) → "E433: No tags file". A Lua callback sidesteps that.
      -- Definition JUMPS (come back with <C-S-Left> / Ctrl-o); references peek.
      --   Ctrl+click      → go to definition
      --   Ctrl+Alt+click  → peek references
      local function at_mouse(action)
        return function()
          local p = vim.fn.getmousepos()
          if p.winid ~= 0 and p.line > 0 then
            pcall(vim.api.nvim_set_current_win, p.winid)
            pcall(vim.api.nvim_win_set_cursor, p.winid, { p.line, math.max(p.column - 1, 0) })
          end
          action()
        end
      end
      vim.keymap.set('n', '<C-LeftMouse>', at_mouse(vim.lsp.buf.definition),
        { desc = 'Ctrl-click: go to definition' })
      vim.keymap.set('n', '<C-M-LeftMouse>', at_mouse(function() vim.cmd('Glance references') end),
        { desc = 'Ctrl-Alt-click: peek references' })

      -- Back / Forward through jump history, spatially obvious: Left = back,
      -- Right = forward. Ctrl+Shift+arrow (leaves the built-in Ctrl+arrow word
      -- motion alone) plus the mouse's thumb buttons, like a browser. Native
      -- <C-o>/<C-i> still work too.
      vim.keymap.set('n', '<C-S-Left>',  '<C-o>', { desc = 'Navigate back' })
      vim.keymap.set('n', '<C-S-Right>', '<C-i>', { desc = 'Navigate forward' })
      vim.keymap.set('n', '<X1Mouse>', '<C-o>', { desc = 'Navigate back (mouse)' })
      vim.keymap.set('n', '<X2Mouse>', '<C-i>', { desc = 'Navigate forward (mouse)' })

      -- Search the word under the cursor (the right-clicked one, since
      -- popup_setpos moves there first).
      --   …in Files → Telescope grep across the project
      --   …in File  → native /-search in this buffer, Ctrl+F style: set the
      --               pattern, highlight all, jump to the next match; n/N cycle.
      function SearchWordInFiles()
        require('telescope.builtin').grep_string({ search = vim.fn.expand('<cword>') })
      end
      function SearchWordInFile()
        local w = vim.fn.expand('<cword>')
        if w == "" then return end
        -- Highlight every match in place; cursor stays put (no jump). n/N move.
        vim.fn.setreg('/', '\\<' .. vim.fn.escape(w, '\\/') .. '\\>')
        vim.opt.hlsearch = true
      end

      -- Right-click menu: just these six. Nvim 0.12 ships a dynamic context menu
      -- (the nvim.popupmenu augroup) that toggles items like "Go to definition"
      -- on every MenuPopup — once we wipe PopUp it errors E329 and the menu never
      -- shows, so delete that autogroup first. Then aunmenu clears the built-in
      -- Cut/Copy/Paste/… (amenu only appends) and we add ours. popup_setpos puts
      -- the cursor on the clicked word so every action targets it; works in
      -- normal and visual mode.
      pcall(vim.api.nvim_del_augroup_by_name, 'nvim.popupmenu')
      vim.o.mousemodel = 'popup_setpos'
      vim.cmd([[
        silent! aunmenu PopUp
        amenu PopUp.Go\ to\ &Definition       <cmd>lua vim.lsp.buf.definition()<CR>
        amenu PopUp.Go\ to\ Imple&mentation   <cmd>lua vim.lsp.buf.implementation()<CR>
        amenu PopUp.Find\ &References         <cmd>Glance references<CR>
        amenu PopUp.Search\ Word\ in\ &Files  <cmd>lua SearchWordInFiles()<CR>
        amenu PopUp.Search\ in\ F&ile         <cmd>lua SearchWordInFile()<CR>
        amenu PopUp.Re&name\ Symbol           <cmd>lua vim.lsp.buf.rename()<CR>
        amenu PopUp.&Hover\ Docs              <cmd>lua vim.lsp.buf.hover()<CR>
      ]])
    '';

    # --- Keymaps ---------------------------------------------------------------
    keymaps = [
      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>Neotree toggle<cr>";
        options.desc = "File tree (toggle)";
      }
      {
        mode = "n";
        key = "<Esc>";
        action = "<cmd>nohlsearch<cr>";
        options.desc = "Clear search highlight";
      }
      {
        mode = "n";
        key = "<leader>u";
        action = "<cmd>UndotreeToggle<cr>";
        options.desc = "Undo tree (toggle)";
      }
      # Find usages in a Glance block (keyboard version of Ctrl+Alt+click).
      {
        mode = "n";
        key = "<leader>cu";
        action = "<cmd>Glance references<cr>";
        options.desc = "Find usages (peek)";
      }
      # Tabs: S-l/S-h switch, <leader>bh/<leader>bl reorder, <leader>bd close.
      {
        mode = "n";
        key = "<S-l>";
        action = "<cmd>BufferLineCycleNext<cr>";
        options.desc = "Next tab";
      }
      {
        mode = "n";
        key = "<S-h>";
        action = "<cmd>BufferLineCyclePrev<cr>";
        options.desc = "Previous tab";
      }
      {
        mode = "n";
        key = "<leader>bl";
        action = "<cmd>BufferLineMoveNext<cr>";
        options.desc = "Move tab right";
      }
      {
        mode = "n";
        key = "<leader>bh";
        action = "<cmd>BufferLineMovePrev<cr>";
        options.desc = "Move tab left";
      }
      {
        mode = "n";
        key = "<leader>bd";
        action = "<cmd>lua MiniBufremove.delete()<cr>";
        options.desc = "Close tab";
      }
    ];

    plugins = {
      # Icon glyphs for the tree, finder, and completion kinds.
      web-devicons.enable = true;

      # Highlighting, indent, and structure for pairs/surround.
      treesitter = {
        enable = true;
        settings = {
          highlight.enable = true;
          indent.enable = true;
        };
        # Only the grammars used here (not nixvim's default ~319), version-matched
        # from nixvim's package so there's no runtime :TSInstall or ABI mismatch.
        grammarPackages = with config.programs.nixvim.plugins.treesitter.package.passthru.builtGrammars; [
          python
          nix
          lua
          bash
          json
          yaml
          toml
          markdown
          markdown_inline
        ];
      };

      # mini.nvim bits: pairs (auto-close), comment (gcc/gc), surround (sa/sd/sr),
      # move (Alt+hjkl, re-indents horizontally), bufremove (see <leader>bd).
      mini = {
        enable = true;
        modules = {
          pairs = { };
          comment = { };
          surround = { };
          move = { };
          # Close a buffer without collapsing its window.
          bufremove = { };
        };
      };

      # Open files as tabs across the top: separated, closable (× / middle-click),
      # per-tab diagnostics, reorderable. Plain-unicode icons (no Nerd Font need).
      bufferline = {
        enable = true;
        settings.options = {
          mode = "buffers";
          diagnostics = "nvim_lsp";
          separator_style = "thick";
          always_show_bufferline = true;
          show_buffer_close_icons = true;
          show_close_icon = false;
          buffer_close_icon = "×";
          close_icon = "×";
          modified_icon = "●";
          left_mouse_command = "buffer %d";
          # Close via the × or middle-click without collapsing the window layout.
          middle_mouse_command = "lua MiniBufremove.delete(%d)";
          close_command = "lua MiniBufremove.delete(%d)";
          # Stop the tab strip from running over the neo-tree sidebar: reserve
          # that corner for an "Explorer" header and start the actual tabs to the
          # RIGHT of the tree. Only active while the tree is open.
          # Keep the tab strip to the right of the neo-tree sidebar.
          offsets = [
            {
              filetype = "neo-tree";
              text = "Explorer";
              text_align = "center";
              separator = true;
            }
          ];
        };
      };

      # Fuzzy finder. ff files, fg grep, fb buffers, fd diagnostics, fh help,
      # fr resume. (The right-click menu adds word-under-cursor searches.)
      telescope = {
        enable = true;
        extensions.fzf-native.enable = true;
        keymaps = {
          "<leader>ff" = "find_files";
          "<leader>fg" = "live_grep";
          "<leader>fb" = "buffers";
          "<leader>fd" = "diagnostics";
          "<leader>fh" = "help_tags";
          "<leader>fr" = "resume"; # reopen last picker with its query + results
        };
      };

      # Sidebar file tree; shows dotfiles and gitignored files.
      neo-tree = {
        enable = true;
        settings.filesystem.filtered_items = {
          visible = true;
          hide_dotfiles = false;
          hide_gitignored = false;
        };
      };

      # Git gutter signs + inline blame hunks.
      gitsigns.enable = true;

      # Visual undo tree (branches survive sessions via undofile). Toggle <leader>u.
      undotree = {
        enable = true;
        settings.SetFocusWhenToggle = true; # jump INTO the panel on open
      };

      # Write shortly after you stop typing / leave insert.
      auto-save.enable = true;

      # Highlight other occurrences of the symbol under the cursor (LSP-aware).
      illuminate.enable = true;

      # Vertical indent guides.
      indent-blankline.enable = true;

      # Status bar: mode, file, git, live diagnostics count.
      lualine = {
        enable = true;
        settings.options.theme = "codedark";
      };

      # Popup listing keybindings after a prefix; spec names the groups.
      which-key = {
        enable = true;
        settings.spec = [
          { __unkeyed-1 = "<leader>f"; group = "find"; }
          { __unkeyed-1 = "<leader>c"; group = "code"; }
          { __unkeyed-1 = "<leader>b"; group = "buffer/tabs"; }
        ];
      };

      # --- Language servers ---------------------------------------------------
      lsp = {
        enable = true;
        servers = {
          # Types + completion + hover/go-to; "standard" mode cuts the warning noise.
          basedpyright = {
            enable = true;
            settings.basedpyright.analysis = {
              typeCheckingMode = "standard";
              diagnosticMode = "openFilesOnly";
              autoImportCompletions = true;
            };
          };
          # Linting + formatting; hover disabled below so basedpyright owns it.
          ruff.enable = true;
          nil_ls.enable = true; # Nix
        };

        # basedpyright wins hover (type info on K), not ruff's noqa blurb.
        onAttach = ''
          if client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
          end
        '';

        keymaps = {
          lspBuf = {
            "gd" = "definition";
            "gD" = "declaration";
            # No bare "gr": it would shadow the built-in grr/grn/gra/… family.
            "gi" = "implementation";
            "K" = "hover";
            "<leader>cr" = "rename";
            "<leader>ca" = "code_action";
          };
          diagnostic = {
            "<leader>d" = "open_float"; # full message under the cursor
            "[d" = "goto_prev";
            "]d" = "goto_next";
          };
        };
      };

      # --- Completion: blink.cmp ----------------------------------------------
      blink-cmp = {
        enable = true;
        settings = {
          keymap = {
            # Enter accepts, <C-space> opens, <C-n> down. <C-p> → signature popup.
            preset = "enter";
            "<C-p>" = [ "show_signature" "hide_signature" "fallback" ];
          };
          appearance.nerd_font_variant = "normal";
          signature = {
            enabled = true;
            window.direction_priority = [ "s" "n" ]; # hint below the line, not over code
          };
          completion = {
            documentation.auto_show = true;
            documentation.auto_show_delay_ms = 200;
            # Nothing preselected or preview-inserted: text lands only when you
            # navigate to an item and accept with Enter.
            list.selection = {
              preselect = false;
              auto_insert = false;
            };
            ghost_text.enabled = false;
            menu.draw.columns = [
              [ "kind_icon" ]
              [ "label" "label_description" ]
              [ "kind" ]
            ];
          };
          sources.default = [ "lsp" "path" "snippets" "buffer" ];
        };
      };
    };
  };
}
