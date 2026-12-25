# The two container images `dev` runs, built from the same pinned nixpkgs as the
# rest of the system, so `update` and its 30-day rule cover them too.
# Every file in them belongs to root, which is what lets Podman run them
# without a subuid range: root in the container is me on the Mac.
{ pkgs }:
let
  inherit (pkgs) lib;

  # iron-proxy is not in nixpkgs: the official ARM64 build, v0.61.0
  # (published 25 November 2026), checked against its checksums.txt.
  iron-proxy = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "iron-proxy";
    version = "0.61.0";
    src = pkgs.fetchurl {
      url = "https://github.com/ironsh/iron-proxy/releases/download/v${version}/iron-proxy_${version}_linux_arm64.tar.gz";
      sha256 = "824441e4982f2ddbd14afa26dfb72a3e61259ab277cdab586e24e1ecd54cca52";
    };
    sourceRoot = ".";
    installPhase = "install -Dm755 iron-proxy $out/bin/iron-proxy";
  };

  # Ready-made programs in npm packages (Biome, SWC, ...) expect the usual Linux
  # loader. nix-ld stands in for it and finds these libraries.
  loaderLibs = with pkgs; [ stdenv.cc.cc.lib zlib openssl glibc ];

  etc = pkgs.runCommand "dev-etc" { } ''
    mkdir -p $out/etc/dev $out/lib $out/tmp $out/home/dev $out/work $out/claude
    ln -s ${pkgs.nix-ld}/bin/nix-ld $out/lib/ld-linux-aarch64.so.1
    mkdir -p $out/usr/bin && ln -s ${pkgs.coreutils}/bin/env $out/usr/bin/env  # #!/usr/bin/env scripts
    echo 'root:x:0:0:root:/home/dev:/bin/bash' > $out/etc/passwd
    echo 'root:x:0:'                          > $out/etc/group
    echo 'hosts: files dns'                   > $out/etc/nsswitch.conf
  '';
in
{
  inherit iron-proxy;

  dev = pkgs.dockerTools.streamLayeredImage {
    name = "localhost/dev";
    contents = with pkgs; [
      etc
      bashInteractive coreutils findutils gnugrep gnused gawk diffutils
      gnutar gzip which less procps
      git ripgrep fd curl jq getent
      nodejs pnpm claude-code
    ];
    config = {
      Cmd = [ "claude" ];
      WorkingDir = "/work";
      Env = [
        "HOME=/home/dev"
        "PATH=/bin"
        "LANG=C.UTF-8"
        "NIX_LD=${pkgs.glibc}/lib/ld-linux-aarch64.so.1"
        "NIX_LD_LIBRARY_PATH=${lib.makeLibraryPath loaderLibs}"
        # The proxy's certificate is the only one trusted: every connection goes through it.
        "SSL_CERT_FILE=/etc/dev/ca.crt"
        "NODE_EXTRA_CA_CERTS=/etc/dev/ca.crt"
        "GIT_SSL_CAINFO=/etc/dev/ca.crt"
        "CURL_CA_BUNDLE=/etc/dev/ca.crt"
        "GIT_OPTIONAL_LOCKS=0"
        "CLAUDE_CONFIG_DIR=/claude"
        "DISABLE_AUTOUPDATER=1"
        "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1"
        # 30-day rule for packages (npm counts days, pnpm minutes). Set in the
        # environment, so it wins over a project's .npmrc.
        "NPM_CONFIG_MIN_RELEASE_AGE=30"
        "NPM_CONFIG_UPDATE_NOTIFIER=false" # the image decides the npm version
        "PNPM_CONFIG_MINIMUM_RELEASE_AGE=43200"
      ];
    };
  };

  proxy = pkgs.dockerTools.streamLayeredImage {
    name = "localhost/dev-proxy";
    contents = [ iron-proxy pkgs.cacert ];
    config = {
      Entrypoint = [ "/bin/iron-proxy" ];
      Env = [ "SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt" ];
    };
  };
}
