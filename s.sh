#! /usr/bin/env bash


cd ~/sugiura-overlay

cat << 'EOF' > .github/workflows/update-concat.yml
name: Update Concat Bin

on:
  schedule:
    - cron: '0 6 * * *'
  workflow_dispatch:

permissions:
  contents: write

jobs:
  update-concat-bin:
    runs-on: ubuntu-latest
    container:
      image: gentoo/stage3:latest

    steps:
      - name: Checkout overlay files
        uses: actions/checkout@v4

      - name: Check upstream latest release
        id: check
        run: |
          NEW_VER=$(python3 - << 'EOF'
          import json, urllib.request
          req = urllib.request.Request(
              "https://api.github.com/repos/jub0t/Concat/releases/latest",
              headers={"User-Agent": "sugiura-overlay-updater"}
          )
          with urllib.request.urlopen(req) as resp:
              data = json.load(resp)
          print(data["tag_name"].lstrip("v"))
          EOF
          )

          echo "new_ver=${NEW_VER}" >> "${GITHUB_OUTPUT}"

          if [[ -f "media-video/concat-bin/concat-bin-${NEW_VER}.ebuild" ]]; then
            echo "updated=false" >> "${GITHUB_OUTPUT}"
            echo "concat-bin já está na versão mais recente (${NEW_VER})."
          else
            echo "updated=true" >> "${GITHUB_OUTPUT}"
            echo "Nova versão encontrada: ${NEW_VER}"
          fi

      - name: Setup Portage tree, Git and packaging tools
        if: steps.check.outputs.updated == 'true'
        run: |
          mkdir -p /etc/portage/repos.conf /etc/portage/binrepos.conf /var/db/repos/gentoo /var/cache/distfiles

          cat << 'EOF' > /etc/portage/repos.conf/gentoo.conf
          [DEFAULT]
          main-repo = gentoo

          [gentoo]
          location = /var/db/repos/gentoo
          sync-type = webrsync
          sync-uri = https://distfiles.gentoo.org/snapshots
          EOF

          cat << 'EOF' > /etc/portage/binrepos.conf/gentoobinhost.conf
          [binhost]
          priority = 9999
          sync-uri = https://distfiles.gentoo.org/releases/amd64/binpackages/23.0/x86-64/
          EOF

          getuto
          emerge-webrsync

          printf '%s\n' \
            'ACCEPT_KEYWORDS="~amd64"' \
            "MAKEOPTS=\"-j$(nproc)\"" \
            'FEATURES="getbinpkg"' >> /etc/portage/make.conf

          emerge --quiet --oneshot dev-vcs/git dev-util/pkgdev

      - name: Checkout repository with Git
        if: steps.check.outputs.updated == 'true'
        uses: actions/checkout@v4

      - name: Bump concat-bin ebuild
        if: steps.check.outputs.updated == 'true'
        run: |
          set -euo pipefail
          git config --global --add safe.directory "${GITHUB_WORKSPACE}"
          NEW_VER="${{ steps.check.outputs.new_ver }}"

          OLD_BIN=$(ls -v media-video/concat-bin/concat-bin-*.ebuild | tail -n 1)
          NEW_BIN="media-video/concat-bin/concat-bin-${NEW_VER}.ebuild"

          if [[ "${OLD_BIN}" != "${NEW_BIN}" ]]; then
            git mv "${OLD_BIN}" "${NEW_BIN}"
          fi

          (cd media-video/concat-bin && pkgdev manifest)
          pkgcheck scan media-video/concat-bin --exit error

      - name: Commit and push updates
        if: steps.check.outputs.updated == 'true'
        run: |
          NEW_VER="${{ steps.check.outputs.new_ver }}"
          git config user.name "github-actions[bot]"
          git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

          git add media-video/concat-bin
          if ! git diff --cached --quiet; then
            git commit -m "media-video/concat-bin: bump to ${NEW_VER}"
            git push
          fi
EOF

git add .github/workflows/update-concat.yml
git commit -m "ci: bump only media-video/concat-bin"
git push
