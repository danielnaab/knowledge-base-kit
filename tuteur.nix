# What a repository that takes knowledge-base-kit as a pattern gets: tuteur's provider file (provider/3,
# tuteur 0.1.0 or later). graft v2 read graft.nix, which this kit no longer ships.
#
# tools (on PATH through the repo's packages.<system>.tools; each takes the knowledge base's directory,
# default `.`, and --report-only):
#   kb-lint         frontmatter status, provenance, OKF conformance (kb_linter)
#   check-links     internal Markdown links and their heading anchors (link_validator)
#   scan-backlinks  `# spec:` annotations against the specs (backlink_scanner)
#   kb-validate     check-links, then kb-lint's findings as a report
# checks: `kb` (checks.<system>.knowledge-base-kit-kb): check-links and kb-lint on the repo, when it has a
#   knowledge-base.yaml at the top of its flake's source; none otherwise.
# For a sibling pattern: patterns.knowledge-base-kit.src, the checker's Python sources (PYTHONPATH).
# python: the interpreter the tools and check run on; default the consumer's pkgs.python3. The kit's own flake
#   passes the Python its CI runs (.python-version).
{ pkgs, lib, pattern, consumer, python ? pkgs.python3, ... }:
let
  src = "${pattern}/src";
  tool = name: description: text: pkgs.writeShellApplication {
    inherit name;
    runtimeInputs = [ python ];
    text = ''
      export PYTHONPATH=${src} PYTHONDONTWRITEBYTECODE=1
      ${text}
    '';
    meta.description = description;
  };
in
{
  inherit src;

  tools = {
    kb-lint = tool "kb-lint" "Check frontmatter status, provenance and OKF conformance"
      ''exec python3 -m kb_linter "$@"'';
    check-links = tool "check-links" "Find broken internal Markdown links and heading anchors"
      ''exec python3 -m link_validator "$@"'';
    scan-backlinks = tool "scan-backlinks" "Trace specs to their implementations"
      ''exec python3 -m backlink_scanner "$@"'';
    kb-validate = tool "kb-validate" "Check links, then report lint findings"
      ''python3 -m link_validator "$@" && exec python3 -m kb_linter --report-only "$@"'';
  };

  # A repo without a knowledge-base.yaml (or a flake in a subdirectory, whose source is that directory)
  # gets no check.
  checks = lib.optionalAttrs (builtins.pathExists "${consumer}/knowledge-base.yaml") {
    kb = pkgs.runCommand "knowledge-base-kit-check" { nativeBuildInputs = [ python ]; } ''
      cd ${consumer}
      export PYTHONPATH=${src} PYTHONDONTWRITEBYTECODE=1
      # one command per line: under set -e, a failure left of `&&` would not stop the build
      python3 -m link_validator .
      python3 -m kb_linter .
      touch $out
    '';
  };
}
