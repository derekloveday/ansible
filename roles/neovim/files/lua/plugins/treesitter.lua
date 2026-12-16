return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  dependencies = { "HiPhish/rainbow-delimiters.nvim" },
  config = function()
    local treesitter = require("nvim-treesitter")
    local languages = {
      "awk", "bash", "c", "cpp", "css", "dockerfile", "gitignore", "html",
      "java", "javascript", "jsdoc", "json", "json5", "kotlin", "latex",
      "lua", "markdown", "markdown_inline", "ninja", "python", "query",
      "regex", "tmux", "toml", "tsx", "typescript", "vim", "vimdoc", "xml",
      "yaml",
    }
    local installing = {}

    vim.api.nvim_create_autocmd("User", {
      pattern = "TSUpdate",
      callback = function()
        require("nvim-treesitter.parsers").tmux = {
          install_info = {
            url = "https://github.com/Freed-Wu/tree-sitter-tmux",
            revision = "d974a14c2ca7b6303588c813e120864db0f7ab02",
            queries = "queries",
            generate = true,
            generate_from_json = false,
          },
        }
      end,
    })
    vim.treesitter.language.register("templ", "templ")
    local install_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site")
    vim.fn.mkdir(install_dir, "p")
    treesitter.setup({ install_dir = install_dir })
    vim.api.nvim_exec_autocmds("User", { pattern = "TSUpdate" })

    local function enable_buffer(buf, lang)
      if not vim.api.nvim_buf_is_loaded(buf)
        or (vim.treesitter.language.get_lang(vim.bo[buf].filetype) or vim.bo[buf].filetype) ~= lang
      then
        return
      end

      if vim.treesitter.query.get(lang, "highlights") then
        vim.treesitter.start(buf, lang)
        vim.bo[buf].syntax = "ON"
      end
      if vim.treesitter.query.get(lang, "indents") then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
      vim.keymap.set("n", "<C-n>", "van", { buffer = buf, remap = true, desc = "Select syntax node" })
      vim.keymap.set("x", "<C-n>", "an", { buffer = buf, remap = true, desc = "Expand syntax selection" })
      vim.keymap.set("x", "<BS>", "in", { buffer = buf, remap = true, desc = "Shrink syntax selection" })
      return true
    end

    local function install_parsers(missing)
      if #missing == 0 then
        return
      end
      for _, lang in ipairs(missing) do
        installing[lang] = true
      end
      treesitter.install(missing, { force = true, max_jobs = 4 }):await(function(err, success)
        vim.schedule(function()
          for _, lang in ipairs(missing) do
            installing[lang] = nil
          end
          if err or not success then
            vim.notify("Treesitter parser installation failed. See :TSLog for details.", vim.log.levels.ERROR)
          end
          local installed = treesitter.get_installed("parsers")
          for _, buf in ipairs(vim.api.nvim_list_bufs()) do
            local ft = vim.bo[buf].filetype
            local lang = vim.treesitter.language.get_lang(ft) or ft
            if vim.list_contains(missing, lang) and vim.list_contains(installed, lang) then
              if enable_buffer(buf, lang) and vim.g.loaded_rainbow_delimiters then
                require("rainbow-delimiters").enable(buf)
              end
            end
          end
        end)
      end)
    end

    vim.api.nvim_create_autocmd("FileType", {
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match) or args.match
        if not require("nvim-treesitter.parsers")[lang] then
          return
        end
        if vim.list_contains(treesitter.get_installed("parsers"), lang) then
          enable_buffer(args.buf, lang)
        elseif not installing[lang] then
          install_parsers({ lang })
        end
      end,
    })

    local installed = treesitter.get_installed("parsers")
    install_parsers(vim.tbl_filter(function(lang)
      return not vim.list_contains(installed, lang)
    end, languages))
  end,
}
