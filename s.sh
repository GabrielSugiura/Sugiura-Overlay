#! /usr/bin/env bash


cd ~/Sugiura-Overlay
rm -f games-emulation/fulldex-bin/fulldex-bin-1.8.ebuild

cat << 'EOF' > games-emulation/fulldex-bin/metadata.xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE pkgmetadata SYSTEM "https://www.gentoo.org/dtd/metadata.dtd">
<pkgmetadata>
	<maintainer type="person">
		<email>pggleme@protonmail.com</email>
		<name>Gabriel Sugiura</name>
	</maintainer>
	<upstream>
		<remote-id type="github">mamesj/fulldex</remote-id>
	</upstream>
</pkgmetadata>
EOF

cat << 'EOF' > games-emulation/fulldex-bin/fulldex-bin-1.8.0.ebuild
# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop wrapper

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
	local target_dir="${S}"
	if [[ -d "${S}/pokemon-ds-wide" && ! -f "${S}/pokemon-ds-wide" ]]; then
		target_dir="${S}/pokemon-ds-wide"
	fi

	insinto /opt/fulldex
	doins -r "${target_dir}"/.
	fperms +x /opt/fulldex/pokemon-ds-wide

	make_wrapper fulldex /opt/fulldex/pokemon-ds-wide /opt/fulldex
	dosym fulldex /usr/bin/pokemon-ds-wide
	make_desktop_entry fulldex "FullDex" "" "Game;Emulator;"
}
EOF

cat << 'EOF' > media-gfx/friction-bin/metadata.xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE pkgmetadata SYSTEM "https://www.gentoo.org/dtd/metadata.dtd">
<pkgmetadata>
	<maintainer type="person">
		<email>pggleme@protonmail.com</email>
		<name>Gabriel Sugiura</name>
	</maintainer>
	<use>
		<flag name="glx">Use the legacy X11 GLX build instead of the default EGL build</flag>
	</use>
	<upstream>
		<remote-id type="github">friction2d/friction</remote-id>
	</upstream>
</pkgmetadata>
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
EOF

cat << 'EOF' > media-video/concat-bin/metadata.xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE pkgmetadata SYSTEM "https://www.gentoo.org/dtd/metadata.dtd">
<pkgmetadata>
	<maintainer type="person">
		<email>pggleme@protonmail.com</email>
		<name>Gabriel Sugiura</name>
	</maintainer>
	<upstream>
		<remote-id type="github">jub0t/Concat</remote-id>
	</upstream>
</pkgmetadata>
EOF
