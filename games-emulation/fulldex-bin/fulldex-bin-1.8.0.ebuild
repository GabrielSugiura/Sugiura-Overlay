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
