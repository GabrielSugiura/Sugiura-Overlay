#! /usr/bin/env bash

cat << 'EOF' > games-emulation/fulldex-bin/fulldex-bin-1.8.0.ebuild
# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop wrapper xdg

DESCRIPTION="All-in-one launcher for DS, GBA and 3DS games at 60 fps in widescreen"
HOMEPAGE="https://fulldex.co.uk https://github.com/mamesj/fulldex"
SRC_URI="
	https://github.com/mamesj/fulldex/releases/download/v${PV}/pokemon-ds-wide-pc-linux-x86_64.tar.gz
		-> ${P}-linux-x86_64.tar.gz
"

S="${WORKDIR}"

LICENSE="GPL-3 OFL-1.1"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="strip"

RDEPEND="
	elibc_glibc? ( >=sys-libs/glibc-2.38 )
	media-libs/alsa-lib
	media-libs/libsdl2
	virtual/opengl
	x11-libs/libX11
"

QA_PREBUILT="*"

src_install() {
	local bin_path
	bin_path=$(find "${WORKDIR}" -maxdepth 3 -type f -name "pokemon-ds-wide" | head -n 1)
	[[ -z "${bin_path}" ]] && die "Binário pokemon-ds-wide não encontrado"

	local target_dir
	target_dir=$(dirname "${bin_path}")

	insinto /opt/fulldex
	doins -r "${target_dir}"/.
	fperms +x /opt/fulldex/pokemon-ds-wide

	local icon
	icon=$(find "${target_dir}" -maxdepth 2 \( -name "*.png" -o -name "*.svg" \) | head -n 1)
	if [[ -n "${icon}" ]]; then
		newicon "${icon}" "fulldex.${icon##*.}"
	fi

	make_wrapper fulldex /opt/fulldex/pokemon-ds-wide /opt/fulldex
	dosym fulldex /usr/bin/pokemon-ds-wide

	cat <<- 'EOF' > "${T}/fulldex.desktop" || die
		[Desktop Entry]
		Version=1.0
		Type=Application
		Name=FullDex
		GenericName=DS, GBA & 3DS Launcher
		Comment=All-in-one launcher for DS, GBA and 3DS games at 60 fps in widescreen
		Exec=/usr/bin/fulldex
		Icon=fulldex
		Terminal=false
		Categories=Game;Emulator;
		StartupWMClass=pokemon-ds-wide
	EOF
	domenu "${T}/fulldex.desktop"
}
EOF

cat << 'EOF' > media-gfx/friction-bin/friction-bin-1.0.0.ebuild
# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop wrapper xdg

DESCRIPTION="Open-source 2D motion graphics and vector/raster animation software"
HOMEPAGE="https://friction.graphics https://github.com/friction2d/friction"
SRC_URI="
	!glx? (
		https://github.com/friction2d/friction/releases/download/v${PV}/friction-${PV}-linux-x86_64.tar.xz
	)
	glx? (
		https://github.com/friction2d/friction/releases/download/v${PV}/friction-${PV}-linux-x86_64-GLX.tar.xz
	)
"

S="${WORKDIR}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="glx"
RESTRICT="strip"

RDEPEND="
	media-libs/fontconfig
	media-libs/freetype
	media-libs/libglvnd
	sys-apps/dbus
	virtual/zlib:=
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libxkbcommon
"

QA_PREBUILT="*"

src_install() {
	local srcdir
	srcdir=$(find "${WORKDIR}" -mindepth 1 -maxdepth 1 -type d | head -n 1)
	[[ -z "${srcdir}" ]] && srcdir="${WORKDIR}"

	insinto /opt/friction
	doins -r "${srcdir}"/.

	local target_bin="/opt/friction/friction"
	if [[ -f "${srcdir}/friction" ]]; then
		fperms +x /opt/friction/friction
	elif [[ -f "${srcdir}/bin/friction" ]]; then
		target_bin="/opt/friction/bin/friction"
	fi

	if [[ -d "${srcdir}/bin" ]]; then
		fperms +x /opt/friction/bin/*
	fi

	local icon
	icon=$(find "${srcdir}" -maxdepth 4 \
		\( -name "friction.svg" -o -name "friction.png" -o -name "graphics.friction.Friction.*" \) \
		| head -n 1)
	if [[ -n "${icon}" ]]; then
		newicon "${icon}" "friction.${icon##*.}"
	fi

	make_wrapper friction "${target_bin}" /opt/friction

	cat <<- 'EOF' > "${T}/friction.desktop" || die
		[Desktop Entry]
		Version=1.0
		Type=Application
		Name=Friction
		GenericName=2D Animation Software
		Comment=Open-source 2D motion graphics and vector/raster animation software
		Exec=/usr/bin/friction %f
		Icon=friction
		Terminal=false
		Categories=Graphics;2DGraphics;VectorGraphics;
		StartupWMClass=friction
	EOF
	domenu "${T}/friction.desktop"
}
EOF

cat << 'EOF' > media-video/concat-bin/concat-bin-0.2.13.ebuild
# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop wrapper xdg

DESCRIPTION="Free, open-source, cross-platform non-linear video editor"
HOMEPAGE="https://concatapp.com https://github.com/jub0t/Concat"
SRC_URI="https://github.com/jub0t/Concat/releases/download/v${PV}/Concat-${PV}-x86_64.AppImage"

S="${WORKDIR}"

LICENSE="AGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="strip"

RDEPEND="
	sys-fs/fuse:0
"

QA_PREBUILT="*"

src_unpack() {
	cp "${DISTDIR}/${A}" "${S}/concat.AppImage" || die
	chmod +x "${S}/concat.AppImage" || die
}

src_install() {
	exeinto /opt/concat
	doexe "${S}/concat.AppImage"

	make_wrapper concat /opt/concat/concat.AppImage

	(
		cd "${T}" && "${S}/concat.AppImage" --appimage-extract "*.png" >/dev/null 2>&1
	) || true
	local icon
	icon=$(find "${T}/squashfs-root" -type f -name "*.png" 2>/dev/null | head -n 1)
	if [[ -n "${icon}" ]]; then
		newicon "${icon}" concat.png
	fi

	cat <<- 'EOF' > "${T}/concat.desktop" || die
		[Desktop Entry]
		Version=1.0
		Type=Application
		Name=Concat
		GenericName=Video Editor
		Comment=Free, open-source, cross-platform non-linear video editor
		Exec=/usr/bin/concat %U
		Icon=concat
		Terminal=false
		Categories=AudioVideo;Video;AudioVideoEditing;
		StartupWMClass=concat
	EOF
	domenu "${T}/concat.desktop"
}
EOF
