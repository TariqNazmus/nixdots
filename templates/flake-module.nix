{ ... }:

{
  flake.templates = {
    python = {
      path = ./python;
      description = "Python + uv + ruff + pyright environment";
    };
    web = {
      path = ./web;
      description = "Node 26 + pnpm + bun + TypeScript + Biome environment";
    };
  };
}
