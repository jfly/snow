{ config, pkgs, ... }:
# nvim-treesitter does not yet have support for openscad.
# I'd like to add it, but everything is locked down right now: <https://github.com/nvim-treesitter/nvim-treesitter/discussions/8728>
let
  treesitter-openscad-grammar = pkgs.tree-sitter-grammars.tree-sitter-openscad;
in
{
  plugins.treesitter = {
    enable = true;
    grammarPackages = config.plugins.treesitter.package.allGrammars ++ [
      treesitter-openscad-grammar
    ];

    # Register the parser to filetype.
    languageRegister.openscad = "oepnscad";
  };

  extraPlugins = [ treesitter-openscad-grammar ];
}
