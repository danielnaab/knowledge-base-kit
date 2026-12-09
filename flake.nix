{
  description = "knowledge-base-kit: knowledge base conventions, and the checker that enforces them (link validation, linting, backlink scanning)";

  # .patterns/living-specifications is a git submodule, a pattern (tuteur).
  inputs.self.submodules = true;
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    tuteur = { url = "github:danielnaab/tuteur/v0.6.1"; inputs.nixpkgs.follows = "nixpkgs"; };
  };

  outputs = { self, tuteur, ... }@inputs:
    tuteur.lib.mkFlake {
      inherit inputs;
      # The kit's tools and check come from tuteur.nix, exactly as a repo that takes the kit gets them, so
      # they are defined once: packages.<system>.tools, an app per tool (`nix run .#kb-lint` from a knowledge
      # base's root), and checks.<system>.kb, the kit's own docs against its conventions.
      perSystem = { pkgs, lib, system, patterns, ... }:
        let
          # The Python CI's python job runs (.python-version); checks.python-version keeps the two in step.
          python = pkgs.python311;
          kit = consumer: import ./tuteur.nix { inherit pkgs lib system patterns consumer python; pattern = self; };
          own = kit self;
          app = drv: { type = "app"; program = lib.getExe drv; meta.description = drv.meta.description; };
        in
        {
          inherit (own) tools;
          # nix develop: uv, ruff and the kit's tools on CI's Python; uv uses it and downloads none
          devShells.default = pkgs.mkShell {
            packages = [ python pkgs.uv pkgs.ruff ] ++ lib.attrValues own.tools;
            env = { UV_PYTHON = lib.getExe python; UV_PYTHON_DOWNLOADS = "never"; };
          };
          apps = lib.mapAttrs (_: app) own.tools;
          checks = own.checks // {
            # .python-version (uv, CI) and the flake's Python name the same minor version
            python-version =
              let
                pinned = lib.versions.majorMinor (lib.trim (builtins.readFile ./.python-version));
                flake = lib.versions.majorMinor python.version;
              in
              pkgs.runCommand "python-version" { } (if pinned == flake then "touch $out" else ''
                echo ".python-version names Python ${pinned}, the flake's Python is ${flake}: change both together" >&2
                exit 1
              '');
            # tuteur.nix's contract: the four tools, and a check only where there is a knowledge-base.yaml
            tuteur-nix =
              let bare = kit "${self}/src"; in  # a subpath of self, not a fresh store copy: valid under --no-build
              assert lib.assertMsg (lib.attrNames own.tools == [ "check-links" "kb-lint" "kb-validate" "scan-backlinks" ])
                "tuteur.nix: tools are ${toString (lib.attrNames own.tools)}";
              assert lib.assertMsg (lib.attrNames own.checks == [ "kb" ]) "tuteur.nix: a knowledge base gets the kb check";
              assert lib.assertMsg (bare.checks == { }) "tuteur.nix: a repo without knowledge-base.yaml gets no check";
              pkgs.runCommand "tuteur-nix-test" { nativeBuildInputs = lib.attrValues own.tools; } ''
                mkdir -p kb/docs && cd kb
                printf 'apiVersion: kb/v1\nname: t\n' > knowledge-base.yaml
                printf -- '---\nstatus: draft\n---\n# A\n\n[gone](missing.md)\n' > docs/a.md
                if check-links > links.json; then echo "check-links passed a broken link"; exit 1; fi
                grep -q '"broken": 1' links.json
                check-links --report-only . > /dev/null
                if kb-validate . > /dev/null; then echo "kb-validate passed a broken link"; exit 1; fi
                kb-lint --report-only > /dev/null
                scan-backlinks > /dev/null
                touch $out
              '';
          };
        };
    };
}
