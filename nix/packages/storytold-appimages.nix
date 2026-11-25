# Pinned upstream AppImages, using the same FHS wrapper as the installed
# Craft office apps. SHA-256 hashes verify downloads during the build.
{ pkgs }:

let
  apps = [
    {
      pname = "wordcraft";
      version = "0.11.0";
      hash = "sha256-2S1dN3UrlfCJBMyDKPOnPCl5NhM3/yYNI1GPQCTNXGQ=";
      desktopName = "WordCraft";
      description = "Word processor built in pure Rust";
      icon = "x-office-document";
      categories = [ "Office" ];
    }
    {
      pname = "gridcraft";
      version = "0.12.1";
      hash = "sha256-6y3gQB4Qidb3bAe4hLgtccROdFXvriAUzDR6igyfEnc=";
      desktopName = "GridCraft";
      description = "Spreadsheet application built in pure Rust";
      icon = "x-office-spreadsheet";
      categories = [ "Office" ];
    }
    {
      pname = "pdfcraft";
      version = "0.14.0";
      hash = "sha256-oRUTLrmqXu1RCk6FqleFyB5mkHaSA0FVBqGkst0BEZA=";
      desktopName = "PdfCraft";
      description = "PDF reader and editor built in pure Rust";
      icon = "application-pdf";
      categories = [ "Office" ];
    }
    {
      pname = "deckcraft";
      version = "0.11.1";
      hash = "sha256-FWy57wkkvsUIUk86UrpjBVqKdPhgv0WIQprv2sbV+wE=";
      desktopName = "DeckCraft";
      description = "Presentation editor built in pure Rust";
      icon = "x-office-presentation";
      categories = [ "Office" ];
    }
    {
      pname = "filmcraft";
      version = "0.20.1";
      hash = "sha256-SiWuyy6UgbZec1NSi8qeSoxTiN1V8Uhv/mRQLgi9+gI=";
      desktopName = "FilmCraft";
      description = "Nonlinear video editor built in pure Rust";
      icon = "video-x-generic";
      categories = [ "AudioVideo" "Video" "AudioVideoEditing" ];
    }
    {
      pname = "designcraft";
      version = "0.21.1";
      hash = "sha256-uwj2OcoDbaDScayh8fTJvXEUFcT34IW8G/Qtex9uDAM=";
      desktopName = "DesignCraft";
      description = "Page layout and publishing application built in pure Rust";
      icon = "x-office-document";
      categories = [ "Graphics" "Publishing" ];
    }
    {
      pname = "vectorcraft";
      version = "0.24.1";
      hash = "sha256-vc5+gumB+fTtC/JfpvJeb+T6sn6JZB5vlIiZ4BsTpRQ=";
      desktopName = "VectorCraft";
      description = "Vector illustration application built in pure Rust";
      icon = "image-svg+xml";
      categories = [ "Graphics" "VectorGraphics" ];
    }
  ];

  mkApp = app:
    let
      src = pkgs.fetchurl {
        url = "https://github.com/storytold/${app.pname}/releases/download/v${app.version}/${app.pname}-${app.version}-linux-x86_64.AppImage";
        inherit (app) hash;
      };
    in
    [
      (pkgs.appimageTools.wrapType2 {
        inherit (app) pname version;
        inherit src;

        meta = with pkgs.lib; {
          inherit (app) description;
          homepage = "https://github.com/storytold/${app.pname}";
          license = with licenses; [ mit asl20 ];
          mainProgram = app.pname;
          platforms = [ "x86_64-linux" ];
        };
      })
      (pkgs.makeDesktopItem {
        name = app.pname;
        inherit (app) desktopName icon categories;
        exec = "${app.pname} %U";
        comment = app.description;
      })
    ];
in
pkgs.lib.concatMap mkApp apps
