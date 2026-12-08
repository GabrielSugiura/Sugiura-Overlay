#! /usr/bin/env bash

cd ~/Sugiura-Overlay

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

	if [[ -d "${ED}/opt/friction/bin" ]]; then
		find "${ED}/opt/friction/bin" -type f -exec chmod +x {} + || die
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
