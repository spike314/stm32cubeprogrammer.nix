# # https://github.com/orual/flake/blob/f5df1eeaf02f4e8713683a31402a819bce577a8e/pkgs/stm32cubeprogrammer.nix
{
  lib,
  stdenv,
  requireFile,
  unzip,
  autoPatchelfHook,
  jdk17,
  writeTextFile,
  buildFHSEnv,
  libusb1,
  glib,
  libz,
  libkrb5,
}:
let
  version = "2.20.0";
  fileVerStr = builtins.replaceStrings [ "." ] [ "-" ] version;
in
stdenv.mkDerivation {
  inherit version;
  pname = "STM32CubeProg";

  src = requireFile rec {
    name = "en.stm32cubeprg-lin-v${fileVerStr}.zip";
    url = "https://www.st.com/en/development-tools/stm32cubeprog.html";
    message = ''
      This Nix expression requires that ${name} already be part of the store. To
      obtain it you need to navigate to ${url} and download it.

      and then add the file to the Nix store using either:

        nix-store --add-fixed sha256 ${name}

      or

        nix-prefetch-url --type sha256 file:///path/to/${name}
    '';
    sha256 = "07j0y7r4kw44p82zrq5ka84znv7bzl931al798xjriy0a29nmqjz";
  };

  nativeBuildInputs = [
    unzip
    autoPatchelfHook
  ];
  buildInputs = [
    jdk17
    libusb1
    glib
    libz
    libkrb5
  ];

  unpackCmd = ''
    unzip $curSrc
    rm -r jre
    mkdir stm32inst
    mv *.linux stm32inst
    mv *.exe stm32inst
  '';

  installPhase =
    let
      auto-install = writeTextFile {
        name = "auto-install.xml";
        text =
          let
            programmer = lib.boolToString true;
            packageCreator = lib.boolToString false;
          in
          ''
            <?xml version="1.0" encoding="UTF-8" standalone="no"?>
            <AutomatedInstallation langpack="eng">
                <com.st.CustomPanels.CheckedHelloPorgrammerPanel id="Hello.panel"/>
                <com.izforge.izpack.panels.info.InfoPanel id="Info.panel"/>
                <com.izforge.izpack.panels.licence.LicencePanel id="Licence.panel"/>
                <com.st.CustomPanels.TargetProgrammerPanel id="target.panel">
                    <installpath>./tmpInst</installpath>
                </com.st.CustomPanels.TargetProgrammerPanel>
                <com.st.CustomPanels.AnalyticsPanel id="analytics.panel"/>
                <com.st.CustomPanels.PacksProgrammerPanel id="Packs.panel">
                    <pack index="0" name="Core Files" selected="true"/>
                    <pack index="1" name="S/TM32CubeProgrammer" selected="${programmer}"/>
                    <pack index="2" name="STM32TrustedPackageCreator" selected="${packageCreator}"/>
                </com.st.CustomPanels.PacksProgrammerPanel>
                <com.izforge.izpack.panels.install.InstallPanel id="Install.panel"/>
                <com.izforge.izpack.panels.shortcut.ShortcutPanel id="Shortcut.panel">
                    <createMenuShortcuts>false</createMenuShortcuts>
                    <programGroup>STMicroelectronics\STM32CubeProgrammer</programGroup>
                    <createDesktopShortcuts>false</createDesktopShortcuts>
                    <createStartupShortcuts>false</createStartupShortcuts>
                    <shortcutType>user</shortcutType>
                </com.izforge.izpack.panels.shortcut.ShortcutPanel>
                <com.st.CustomPanels.FinishProgrammerPanel id="finish.panel"/>
            </AutomatedInstallation>
          '';
      };

      installEnv = buildFHSEnv {
        name = "installer-env";
        # runScript = "java -jar SetupSTM32CubeProgrammer-${version}.linux";
        runScript = "SetupSTM32CubeProgrammer-${version}.linux";
      };
    in
    ''
      runHook preInstall

      mkdir $out
      substituteAll ${auto-install} auto-install.xml
      ${installEnv}/bin/${installEnv.name} auto-install.xml || echo hi
      mv ./tmpInst/* $out/

      chmod +x $out/bin/STM32*

      autoPatchelf $out/bin/STM32_Programmer_CLI
      autoPatchelf $out/bin/STM32_SigningTool_CLI
      autoPatchelf $out/bin/STM32_KeyGen_CLI

      mkdir -p $out/bin/jre/bin
      ln -s ${jdk17}/bin/java $out/bin/jre/bin/java

      runHook postInstall
    '';

  autoPatchelfIgnoreMissingDeps = [ "*" ];

  doCheck = true;

  meta = with lib; {
    description = "All-in-one multi-OS software tool for programming STM32 products";
    longDescription = ''
      STM32CubeProgrammer (STM32CubeProg) is an all-in-one multi-OS
      software tool for programming STM32 products.
      It provides an easy-to-use and efficient environment for reading,
      writing, and verifying device memory through both the debug interface
      (JTAG and SWD)and the bootloader interface (UART and USB DFU, I2C, SPI, and CAN).
      STM32CubeProgrammer offers a wide range of features to program STM32 internal memories
      (such as flash, RAM, and OTP) as well as external memories.
      STM32CubeProgrammer also allows option programming and upload,
      programming content verification, and programming automation through scripting.
    '';
    homepage = "https://www.st.com/en/development-tools/stm32cubeprog.html";
    license = licenses.unfree;
    platforms = [ "x86_64-linux" ];
  };
}

# https://github.com/Flo2410/dotnix/blob/28ce3b696440960fc67676b2701fec17a4dcc841/pkgs/stm32cubeprog.nix
# {
#   lib,
#   stdenv,
#   requireFile,
#   pkgs,
#   fetchurl,
# }: let
#   name = "STM32CubeProg";
#   pname = "stm32cubeprog";
#   version = "2.20.0";

#   jdk_fx = pkgs.jdk8;
# in
#   stdenv.mkDerivation {
#     inherit name pname;

#     src = requireFile rec {
#       name = "en.stm32cubeprg-lin-v${builtins.replaceStrings ["."] ["-"] version}.zip";
#       message = ''
#         Unfortunately, we cannot download file ${name} automatically.
#         Please proceed with the following steps to download and add it to the Nix
#         store yourself:
#         1. get en.STM32CubeMX_${builtins.replaceStrings ["."] ["-"] version}.zip
#         2. add the result to the store: nix-prefetch-url file://\$PWD/${name}
#       '';
#       sha256 = "07j0y7r4kw44p82zrq5ka84znv7bzl931al798xjriy0a29nmqjz";
#     };

#     extra_java = fetchurl {
#       url = "https://aur.archlinux.org/cgit/aur.git/plain/AnalyticsPanelsConsoleHelper.java?h=stm32cubeprog";
#       sha256 = "sha256-EvP4ozAdb1DAAZX5yFLiX42EEkZ2i/O7/U6R/SBSzm4=";
#     };

#     nativeBuildInputs = with pkgs; [
#       unzip
#       p7zip
#       makeWrapper
#       autoPatchelfHook

#       jdk_fx

#       libusb1
#       stdenv.cc.cc.lib
#       zlib
#       libkrb5
#       libGL

#       libsForQt5.qt5.qtbase.out
#       openssl
#       pcsclite.lib

#       xorg.libX11
#       xorg.libxcb
#     ];

#     unpackPhase = ''
#       runHook preUnpack
#       unzip -j $src SetupSTM32CubeProgrammer-${version}.linux SetupSTM32CubeProgrammer-${version}.exe
#       runHook postUnpack
#     '';

#     patchPhase = ''
#       runHook prePatch

#       cp $extra_java AnalyticsPanelsConsoleHelper.java
#       ${jdk_fx}/bin/javac -cp "SetupSTM32CubeProgrammer-${version}.exe" -d . AnalyticsPanelsConsoleHelper.java
#       7z a SetupSTM32CubeProgrammer-${version}.exe com/st/CustomPanels/AnalyticsPanelsConsoleHelper.class

#       runHook postPatch
#     '';

#     buildPhase = ''
#       runHook preBuild

#       ln -s ${jdk_fx} jre

#       chmod u+x SetupSTM32CubeProgrammer-${version}.linux

#       echo "INSTALL_PATH=./build" > install.options
#       mkdir build
#       set +e
#       echo "\n" | ./SetupSTM32CubeProgrammer-${version}.linux -options-auto install.options
#       set -e

#       runHook postBuild
#     '';

#     installPhase = ''
#       runHook preInstall

#       mkdir -p $out/{bin,opt/STM32CubeProg}
#       cp -a ./build/. $out/opt/STM32CubeProg
#       # rm -r $out/opt/STM32CubeProg/updater
#       rm $out/opt/STM32CubeProg/bin/libssl.so

#       chmod u+x $out/opt/STM32CubeProg/bin/STM32_Programmer_CLI
#       chmod u+x $out/opt/STM32CubeProg/bin/STM32CubeProgrammerLauncher

#       makeWrapper ${jdk_fx}/bin/java $out/bin/${pname} \
#         --add-flags "-Djdk.gtk.version=3 -jar $out/opt/STM32CubeProg/bin/STM32CubeProgrammerLauncher"

#       runHook postInstall
#     '';

#     preFixup = ''
#       addAutoPatchelfSearchPath $out/opt/STM32CubeProg/lib
#     '';

#     meta = with lib; {
#       maintainers = with maintainers; [flo2410];
#       platforms = platforms.linux;
#     };
#   }

# { stdenv, lib, buildFHSEnv, autoPatchelfHook, unzip, dpkg, gtk3,
#   cairo, glib, webkitgtk, libusb1, bash, libsecret, alsa-lib, bzip2,
#   openssl, udev, ncurses5, tlf, xorg, fontconfig, pcsclite, python3, ...
# }:
# let
#   version = "2.20.0";
#   fileVerStr = builtins.replaceStrings ["."] ["-"] version;

#   makeself-pkg = stdenv.mkDerivation {
#     name = "stm32cubeprogrammer-makeself-pkg";
#     src = requireFile rec {
#       name = "en.stm32cubeprg-lin-v${fileVerStr}.zip";
#       url = "https://www.st.com/en/development-tools/stm32cubeprog.html";
#       message = ''
#         This Nix expression requires that ${name} already be part of the store. To
#         obtain it you need to navigate to ${url} and download it.

#         and then add the file to the Nix store using either:

#           nix-store --add-fixed sha256 ${name}

#         or

#           nix-prefetch-url --type sha256 file:///path/to/${name}
#       '';
#       sha256 = "07j0y7r4kw44p82zrq5ka84znv7bzl931al798xjriy0a29nmqjz";
#     };
#     unpackCmd = "mkdir tmp && ${unzip}/bin/unzip -d tmp $src";
#     installPhase = ''
#       sh en.stm32cubeprg-lin-v${fileVerStr}.zip --target $out --noexec
#     '';
#   };

#   stm32cubeprogrammer = stdenv.mkDerivation {
#     name = "stm32cubeprogrammer";
#     version = "1.18.1";
#     src = "${makeself-pkg}/st-stm32cubeide_${cubeide-version}_amd64.tar.gz";
#     dontUnpack = true;
#     nativeBuildInputs = [ autoPatchelfHook ];
#     buildInputs = [
#       stdenv.cc.cc.lib # libstdc++.so.6
#       libsecret
#       alsa-lib
#       bzip2
#       openssl
#       udev
#       ncurses5
#       tlf
#       fontconfig
#       pcsclite
#       python3
#     ] ++ (with xorg; [
#       libX11
#       libSM
#       libICE
#       libXrender
#       libXrandr
#       libXfixes
#       libXcursor
#       libXext
#       libXtst
#       libXi
#     ]);
#     autoPatchelfIgnoreMissingDeps = true; # libcrypto.so.1.0.0
#     preferLocalBuild = true;
#     installPhase = ''
#       mkdir -p $out
#       tar zxf $src -C $out
#     '';
#   };
# in
# buildFHSEnv {
#   name = "stm32cubeprogrammer";

#   targetPkgs = pkgs: with pkgs; [
#     stm32cubeprogrammer
#     gtk3 cairo glib webkitgtk

#     stdenv.cc.cc.lib # libstdc++.so.6
#     libsecret
#     alsa-lib
#     bzip2
#     openssl
#     udev
#     ncurses5
#     tlf
#     fontconfig
#     pcsclite
#     python3

#     ncurses5
#   ];

#   runScript = ''
#     JAVA_OPTS="-Djava.util.prefs.systemRoot=$HOME/.java -Djava.util.prefs.userRoot=$HOME/.java/.userPrefs" ${stm32cubeprogrammer}/stm32cubeprogrammer
#   '';
# }
