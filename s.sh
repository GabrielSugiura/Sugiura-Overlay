#! /usr/bin/env bash

cd ~/Sugiura-Overlay

cat << 'EOF' > games-emulation/fulldex-bin/fulldex-bin-1.8.0.ebuild
# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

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

	doicon "${FILESDIR}/fulldex.png"

	cat <<- 'EOF' > "${T}/fulldex" || die
		#!/bin/sh
		ROM_TARGET="${HOME}/.roms"
		DATA_DIR="${XDG_DATA_HOME:-${HOME}/.local/share}/pokemon-ds-wide"
		DEFAULT_ROM_DIR="${DATA_DIR}/roms"

		mkdir -p "${ROM_TARGET}" "${DATA_DIR}"

		if [ -L "${DEFAULT_ROM_DIR}" ]; then
			ln -sfn "${ROM_TARGET}" "${DEFAULT_ROM_DIR}"
		elif [ -d "${DEFAULT_ROM_DIR}" ]; then
			cp -rn "${DEFAULT_ROM_DIR}/." "${ROM_TARGET}/" 2>/dev/null || true
			rm -rf "${DEFAULT_ROM_DIR}"
			ln -s "${ROM_TARGET}" "${DEFAULT_ROM_DIR}"
		elif [ ! -e "${DEFAULT_ROM_DIR}" ]; then
			ln -s "${ROM_TARGET}" "${DEFAULT_ROM_DIR}"
		fi

		cd /opt/fulldex || exit 1
		exec ./pokemon-ds-wide "$@"
	EOF
	newbin "${T}/fulldex" fulldex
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
