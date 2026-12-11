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
