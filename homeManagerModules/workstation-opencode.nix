# Package selection only. The consuming workstation keeps its OpenCode
# enable, settings and MCP scopes. Do not refresh nixpkgs just for this CLI.
{ pkgs, lib, ... }:
let
  fallback = pkgs.callPackage ../packages/opencode-v2.nix { };
in
{
  programs.opencode.package =
    if lib.versionAtLeast pkgs.opencode.version fallback.version then
      pkgs.opencode
    else
      fallback;
}
