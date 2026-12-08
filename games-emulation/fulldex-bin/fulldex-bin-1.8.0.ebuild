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
