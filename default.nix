{
  stdenv,
  lib,
  broot,
  theme ? "onedark",
  style ? "dark",
  transparent ? false,
}:

let
  boolToString = bool: if bool then "true" else "false";
in
stdenv.mkDerivation {
  name = "neocode";

  src = ./.;

  installPhase = ''
    mkdir -p $out;

    cp -rf * $out;

    sed -i 's/name = "\w*",/name = "${theme}",/' $out/lua/settings.lua
    sed -i 's/style = "\w*",/style = "${style}",/' $out/lua/settings.lua
    sed -i 's/transparent = \w*,/transparent = ${boolToString transparent},/' $out/lua/settings.lua

    sed -i 's|^local executable = "broot"$|local executable = "${lib.getExe broot}"|' $out/lua/nvim/broot.lua
  '';

  meta = with lib; {
    description = "Configuration for neovim";
    longDescription = ''
      Configuration for neovim, which aims to enable an equal workflow for vscode and neovim.
    '';
    homepage = "https://github.com/aserowy/neocode";
    license = licenses.mit;
    maintainers = [ maintainers.aserowy ];
    platforms = platforms.all;
  };
}
