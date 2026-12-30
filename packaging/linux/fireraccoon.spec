# Compiled by packaging/linux/build_rpm.sh, which passes bundle, app_version and
# app_build. What the app needs from the system is read from its libraries, so
# the package installs on Fedora and openSUSE alike, which name them differently.
%global debug_package %{nil}
%global _build_id_links none
# Only what a Java plugin would load, and there is none on Linux.
%global __requires_exclude ^libjvm\\.so
%global appdir %{_prefix}/lib/fireraccoon

Name:           fireraccoon
Version:        %{app_version}
Release:        %{app_build}
Summary:        Firefly III client with on-device balance projections
License:        GPL-3.0-only
URL:            https://github.com/kodsama/FireRaccoon

%description
FireRaccoon is a client for a Firefly III finance server, with balance
projections calculated on the device.

%install
mkdir -p %{buildroot}%{appdir} %{buildroot}%{_bindir}
cp -a %{bundle}/. %{buildroot}%{appdir}/
ln -s ../lib/fireraccoon/fireraccoon %{buildroot}%{_bindir}/fireraccoon
install -Dm644 %{desktop_file} %{buildroot}%{_datadir}/applications/com.fireraccoon.desktop
install -Dm644 %{icon_file} %{buildroot}%{_datadir}/icons/hicolor/256x256/apps/fireraccoon.png

%files
%{appdir}
%{_bindir}/fireraccoon
%{_datadir}/applications/com.fireraccoon.desktop
%{_datadir}/icons/hicolor/256x256/apps/fireraccoon.png
