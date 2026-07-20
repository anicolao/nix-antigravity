{
  description = "Run Google Antigravity CLI with Nix";

  # Nixpkgs unstable dropped x86_64-darwin in 26.11. The 26.05 Darwin
  # release branch keeps all four systems supported by this flake available.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      supportedSystems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      version = "1.1.4";
      release = "${version}-6277569641840640";
      sources = {
        aarch64-darwin = {
          url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${release}/darwin-arm/cli_mac_arm64.tar.gz";
          hash = "sha512-Aq3QAk37ZLlBFb05220hwjt9nYsQ6EH2zmXxZgb/8uWiSRnFAdXCGJS81Fnt3gen9jzmHUe4Iud2Mhb0cR+6HQ==";
        };
        x86_64-darwin = {
          url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${release}/darwin-x64/cli_mac_x64.tar.gz";
          hash = "sha512-ZP9TWUY0sURHSq+iiicxPE4TbMie428D9JDncgIiN5oiPK5gs0DqLRCs46hjRxE63qnGVzBavghX1Zx7AwVrig==";
        };
        aarch64-linux = {
          url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${release}/linux-arm/cli_linux_arm64.tar.gz";
          hash = "sha512-jTxGQwOyNbbywtRB7KB7DBzDXvpo964WsWelotSTc5A+/faGs+QQY0JPDPDFtdXrBW95RNreer8bjrIly4xDjA==";
        };
        x86_64-linux = {
          url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${release}/linux-x64/cli_linux_x64.tar.gz";
          hash = "sha512-oIih8jHYVltmc87Nhlb8NQTknInpxrjEEWk3tf5wacjc+6eLuyvFwP+Oh7pk/iG2PbcAHjpXlFBJJ9rZ6J2pcw==";
        };
      };
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePredicate = package: nixpkgs.lib.getName package == "antigravity-cli";
          };
          source = sources.${system};
          antigravity-cli = pkgs.stdenvNoCC.mkDerivation {
            pname = "antigravity-cli";
            inherit version;

            src = pkgs.fetchurl source;
            sourceRoot = ".";

            nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [ pkgs.autoPatchelfHook ];
            buildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [ pkgs.glibc ];

            dontBuild = true;

            installPhase = ''
              runHook preInstall
              install -Dm755 antigravity "$out/bin/agy"
              runHook postInstall
            '';

            meta = {
              description = "Terminal interface for Google Antigravity agents";
              homepage = "https://antigravity.google/product/antigravity-cli";
              license = pkgs.lib.licenses.unfree;
              mainProgram = "agy";
              platforms = supportedSystems;
              sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
            };
          };
        in
        {
          inherit antigravity-cli;
          default = antigravity-cli;
        }
      );

      apps = forAllSystems (
        system:
        let
          package = self.packages.${system}.default;
          app = {
            type = "app";
            program = "${package}/bin/agy";
            meta.description = "Run Google Antigravity CLI";
          };
        in
        {
          antigravity-cli = app;
          default = app;
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
