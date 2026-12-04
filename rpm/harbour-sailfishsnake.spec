Name: harbour-sailfishsnake
Summary: Snake game for Sailfish OS
Version: 0.1
Release: 1
Group: Games
License: MIT
URL: https://sailfishos.org/

BuildRequires: pkgconfig(Qt5Core)
BuildRequires: pkgconfig(Qt5Qml)
BuildRequires: pkgconfig(Qt5Quick)
BuildRequires: pkgconfig(Qt5Multimedia)
BuildRequires: pkgconfig(sailfishapp)
BuildRequires: qt5-qtfeedback

Requires: sailfishsilica-qt5
Requires: qt5-qtdeclarative-import-multimedia
Requires: qt5-qtfeedback

%description
A small touch-friendly Snake game for Sailfish OS.

%build
%qmake5
%make_build

%install
%qmake5_install

%files
%{_bindir}/harbour-sailfishsnake
%{_datadir}/applications/harbour-sailfishsnake.desktop
%{_datadir}/harbour-sailfishsnake/qml/
%{_datadir}/icons/hicolor/86x86/apps/harbour-sailfishsnake.png
%{_datadir}/icons/hicolor/108x108/apps/harbour-sailfishsnake.png
%{_datadir}/icons/hicolor/128x128/apps/harbour-sailfishsnake.png
%{_datadir}/icons/hicolor/172x172/apps/harbour-sailfishsnake.png
