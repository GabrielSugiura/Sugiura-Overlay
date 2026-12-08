# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop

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
	cp "${DISTDIR}/${A}" "${S}/" || die
}

src_install() {
	exeinto /opt/concat
	newexe "${A}" concat.AppImage

	dosym ../opt/concat/concat.AppImage /usr/bin/concat
	make_desktop_entry concat "Concat" "" "AudioVideo;Video;AudioVideoEditing;"
}
