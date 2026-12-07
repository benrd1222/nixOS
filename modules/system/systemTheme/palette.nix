# Single source of truth for theming.
#
# `colors` is a one-to-one copy of AlexvZyl/nordic.nvim's base palette
{lib, ...}: {
  flake.lib.theme = rec {
    colors = {
      # Blacks. Not in base Nord.
      black0 = "#191D24";
      black1 = "#1E222A";
      black2 = "#222630"; # slightly darker than bg
      # Grays. gray0 is the editor background; gray1-4 are Polar Night.
      gray0 = "#242933";
      gray1 = "#2E3440";
      gray2 = "#3B4252";
      gray3 = "#434C5E";
      gray4 = "#4C566A";
      gray5 = "#60728A"; # light blue-gray
      # Dim white: the default foreground. nordic.nvim uses the
      # "reduce blue" variant unless `reduced_blue = false` is set.
      white0Normal = "#BBC3D4";
      white0ReduceBlue = "#C0C8D8";
      # Snow Storm
      white1 = "#D8DEE9";
      white2 = "#E5E9F0";
      white3 = "#ECEFF4";
      # Frost
      blue0 = "#5E81AC";
      blue1 = "#81A1C1";
      blue2 = "#88C0D0";
      cyan = "#8FBCBB";
      cyanBright = "#9FC6C5";
      cyanDim = "#80B3B2";
      # Aurora (base / bright / dim)
      red = "#BF616A";
      redBright = "#C5727A";
      redDim = "#B74E58";
      orange = "#D08770";
      orangeBright = "#D79784";
      orangeDim = "#CB775D";
      yellow = "#EBCB8B";
      yellowBright = "#EFD49F";
      yellowDim = "#E7C173";
      green = "#A3BE8C";
      greenBright = "#B1C89D";
      greenDim = "#97B67C";
      magenta = "#B48EAD";
      magentaBright = "#BE9DB8";
      magentaDim = "#A97EA1";
    };

    # Semantic roles. Modules use these names, never the raw colours above.
    roles = with colors; {
      crust = black0; # bg_dark, bg_statusline: shadows, backdrops
      mantle = black1; # bg_float: darker panels
      base = gray0; # bg
      surface0 = gray1; # lualine section b
      surface1 = gray2; # bg_selected
      surface2 = gray3;
      overlay = gray4; # comment: inactive borders, separators
      muted = gray5; # CursorLineNr, delimiters: dim text
      subtext = white0Normal;
      text = white0ReduceBlue; # fg
      bright = white1; # fg_bright

      accent = orangeBright;
      accent2 = yellow;

      # Aurora
      inherit red orange yellow green magenta;
      info = blue2;
      blue = blue1;
      deepBlue = blue0;
      teal = cyan;
    };

    # 16-colour ANSI table: for terminal based displays
    ansi = with colors; [
      black0 # 0  black
      red # 1
      green # 2
      yellow # 3
      blue0 # 4  blue
      magenta # 5
      cyan # 6
      white0ReduceBlue # 7  white
      gray2 # 8  bright black
      redBright # 9
      greenBright # 10
      yellowBright # 11
      blue2 # 12 bright blue
      magentaBright # 13
      cyanBright # 14
      white1 # 15 bright white
    ];

    # "#RRGGBB" -> "RRGGBB", for tools that want bare hex
    bare = lib.removePrefix "#";

    font = {
      mono = "FiraMono Nerd Font";
      monoStrict = "FiraMono Nerd Font Mono";
      size = 11;
    };

    gtk = {
      theme = "Nordic-darker";
      icons = "Papirus-Dark";
      cursor = "Nordzy-cursors";
      cursorSize = 24;
    };
  };
}
