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
	fperms +x /opt/friction/friction

	if [[ -d "${srcdir}/bin" ]]; then
		fperms +x /opt/friction/bin/*
	fi

	local icon
	icon=$(find "${srcdir}" -maxdepth 3 \
		\( -name "friction.svg" -o -name "friction.png" -o -name "graphics.friction.Friction.*" \) \
		| head -n 1)
	if [[ -n "${icon}" ]]; then
		doicon "${icon}"
	fi

	make_wrapper friction /opt/friction/friction /opt/friction
	make_desktop_entry friction "Friction" friction "Graphics;2DGraphics;VectorGraphics;"
}
