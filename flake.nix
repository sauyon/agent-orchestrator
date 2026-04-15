{
  description = "Agent Orchestrator - parallel coding agent management";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.buildNpmPackage {
            pname = "agent-orchestrator";
            version = "0.2.5";

            src = ./.;

            npmDepsHash = "sha256-kcBq4IGa26D5CctOFfYYiC48qroHy2Tk4AFqkmkOVo8=";

            dontNpmBuild = true;

            installPhase = ''
              runHook preInstall
              mkdir -p $out/lib/node_modules/ao-wrapper
              cp -r node_modules $out/lib/node_modules/ao-wrapper/
              cp package.json $out/lib/node_modules/ao-wrapper/
              mkdir -p $out/bin
              ln -s $out/lib/node_modules/ao-wrapper/node_modules/.bin/ao $out/bin/ao
              runHook postInstall
            '';

            meta = with pkgs.lib; {
              description = "Agentic orchestrator for parallel coding agents";
              homepage = "https://github.com/ComposioHQ/agent-orchestrator";
              license = licenses.mit;
              mainProgram = "ao";
            };
          };
        }
      );
    };
}
