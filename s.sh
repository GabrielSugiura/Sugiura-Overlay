#! /usr/bin/env bash


cd ~/sugiura-overlay
mkdir -p media-video/concat

cat << 'EOF' > media-video/concat/metadata.xml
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

cat << 'EOF' > media-video/concat/concat-0.2.13.ebuild
# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {18..21} )
RUST_MIN_VER="1.93.0"

inherit cargo desktop llvm-r1 xdg

DESCRIPTION="Free, open-source, cross-platform non-linear video editor"
HOMEPAGE="https://concatapp.com https://github.com/jub0t/Concat"

SKIA_TAG="0.157.0"
SKIA_KEY="30669978c3f39a73e8a7-x86_64-unknown-linux-gnu-ganesh-gl-jpegd-jpege-pdf-vulkan"

CRATES="
"

SRC_URI="
	https://github.com/jub0t/Concat/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	amd64? (
		https://github.com/rust-skia/skia-binaries/releases/download/${SKIA_TAG}/skia-binaries-${SKIA_KEY}.tar.gz
	)
	${CARGO_CRATE_URIS}
"

S="${WORKDIR}/Concat-${PV}"

LICENSE="AGPL-3+"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	dev-libs/openssl:0=
	dev-libs/wayland
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/freetype
	media-libs/libglvnd
	media-libs/vulkan-loader
	>=media-video/ffmpeg-7.0:=
	sci-libs/onnxruntime:=
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXi
	x11-libs/libXrandr
	x11-libs/libxkbcommon
"
RDEPEND="
	${DEPEND}
	!media-video/concat-bin
"
BDEPEND="
	dev-build/cmake
	virtual/pkgconfig
	$(llvm_gen_dep '
		llvm-core/clang:${LLVM_SLOT}=
	')
"

pkg_setup() {
	llvm-r1_pkg_setup
	rust_pkg_setup
}

src_unpack() {
	cargo_src_unpack

	if use amd64; then
		mkdir -p "${WORKDIR}/skia-binaries" || die
		cp "${DISTDIR}/skia-binaries-${SKIA_KEY}.tar.gz" "${WORKDIR}/skia-binaries/" || die
	fi
}

src_configure() {
	export SKIA_BINARIES_URL="file://${WORKDIR}/skia-binaries/skia-binaries-{key}.tar.gz"
	export ORT_LIB_LOCATION="${ESYSROOT}/usr/$(get_libdir)"
	export ORT_PREFER_DYNAMIC_LINK="1"
	export CARGO_PROFILE_RELEASE_CODEGEN_UNITS="16"

	pushd "${S}/src" >/dev/null || die
	cargo_src_configure
	popd >/dev/null || die
}

src_compile() {
	pushd "${S}/src" >/dev/null || die
	cargo_src_compile --package concat
	popd >/dev/null || die
}

src_install() {
	dobin "${S}/src/target/release/concat"

	newicon -s 512 "${S}/assets/concat_logo_512.png" concat.png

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
