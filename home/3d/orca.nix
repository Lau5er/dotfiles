{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # orca-slicer wrapped with an English locale
    (symlinkJoin {
      name = "orca-slicer";
      paths = [ orca-slicer ];
      buildInputs = [ makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/orca-slicer \
          --set LC_ALL en_US.UTF-8
      '';
    })

  ];
}
