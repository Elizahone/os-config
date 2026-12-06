{
lib,
pkgs,
stdenv,

wayland-enable ? true,
...
}:

stdenv.mkDerivation (finalAttrs: {
  pname = if wayland-enable then "gf-wayland" else "gf-x11";

  nativeBuildInputs = with pkgs; [
    pkg-config
    makeWrapper
  ] ++ lib.optionals wayland-enable with pkgs; [
    wayland-scanner
    wayland-protocols
  ];

  buildInputs = with pkgs; [
    freetype
  ] ++ lib.optionals wayland with pkgs; [
    wayland
    libxkbcommon
  ] ++ lib.optionals (!wayland) with pkgs; [
    xorg.libX11
  ];

  runtimeDeps = with pkgs; [ gdb fontconfig ];


    buildPhase = ''
      runHook preBuild

      ${pkgs.lib.optionalString wayland ''
        wayland-scanner client-header \
          ${pkgs.wayland-protocols}/share/wayland-protocols/stable/xdg-shell/xdg-shell.xml \
          xdg-shell-client-protocol.h
        wayland-scanner private-code \
          ${pkgs.wayland-protocols}/share/wayland-protocols/stable/xdg-shell/xdg-shell.xml \
          xdg-shell-protocol.c
      ''}

      $CXX gf2.cpp -o gf2 -g -O2 \
        ${pkgs.lib.optionalString wayland "-DUSE_WAYLAND"} \
        ${pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isx86_64 "-DUI_SSE2"} \
        -DUI_FREETYPE \
        $(pkg-config --cflags freetype2) \
        -pthread \
        -Wall -Wextra \
        -Wno-unused-parameter \
        -Wno-unused-result \
        -Wno-missing-field-initializers \
        -Wno-format-truncation \
        ${
          if wayland
          then "-lwayland-client -lwayland-cursor -lxkbcommon"
          else "-lX11"
        } \
        $(pkg-config --libs freetype2)

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      install -Dm755 gf2 $out/bin/gf2
      wrapProgram $out/bin/gf2 \
        --prefix PATH : ${pkgs.lib.makeBinPath finalAttrs.runtimeDeps}

      runHook postInstall
    '';


    meta = {
      description = "A GDB frontend with native Wayland support";
      homepage = "https://github.com/Jerry-Gren/gf-wayland";
      license = pkgs.lib.licenses.mit;
      mainProgram = "gf2";
      platforms = pkgs.lib.platforms.linux;
    };
})

