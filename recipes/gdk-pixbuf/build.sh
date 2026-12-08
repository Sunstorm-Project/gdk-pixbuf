PKG_CODE="SSTgdkpb"
VERSION="2.44.6"
URL="https://download.gnome.org/sources/gdk-pixbuf/2.44/gdk-pixbuf-${VERSION}.tar.xz"
SHA256="140c2d0b899fcf853ee92b26373c9dc228dbcde0820a4246693f4328a27466fa"

build_gdk_pixbuf() {
    banner "Building: gdk-pixbuf ${VERSION}"
    local staging_destination="${STAGING}/gdk-pixbuf"
    local source_directory="${WORK}/gdk-pixbuf-${VERSION}"
    rm -rf "$staging_destination" "${source_directory}"

    ensure_deps gdk-pixbuf

    download "${URL}" "${SOURCES}/gdk-pixbuf-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/gdk-pixbuf-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/gdk-pixbuf-${VERSION}.tar.xz"

    # gdk-pixbuf 2.42+ is meson-only. 2.44.6 requires glib >= 2.56,
    # satisfied by the pinned glib 2.56.4.
    # Option translation:
    #   --with-libjpeg     → -Djpeg=enabled
    #   --with-libpng      → -Dpng=enabled
    #   --without-libtiff  → -Dtiff=disabled
    #   --disable-modules  → -Dbuiltin_loaders=all (compile loaders
    #                        into the library instead of shipping
    #                        them as dynamically-loaded modules;
    #                        simpler on Solaris 7 where GIOModule
    #                        dispatch has quirks)
    #   --disable-introspection → -Dintrospection=disabled
    #   --disable-gtk-doc → -Dgtk_doc=false -Ddocumentation=false
    #   gio_can_sniff=yes  → -Dgio_sniffing=false (we're cross so
    #                        meson won't try to run the binary;
    #                        disabling avoids the probe entirely)
    #
    # Additional disables for cross-compile:
    #   -Dtests=false, -Dinstalled_tests=false — can't run target
    #   -Dthumbnailer=false — not needed on Solaris 7
    #   -Dglycin=disabled — new Rust-based image loader, no SPARC
    std_meson_build gdk-pixbuf "${source_directory}" "$staging_destination" \
        -Dpng=enabled \
        -Djpeg=enabled \
        -Dtiff=disabled \
        -Dgif=enabled \
        -Dglycin=disabled \
        -Dbuiltin_loaders=all \
        -Dintrospection=disabled \
        -Dgtk_doc=false \
        -Ddocumentation=false \
        -Dman=false \
        -Dtests=false \
        -Dinstalled_tests=false \
        -Dthumbnailer=disabled \
        -Dgio_sniffing=false

    # Stage for downstream (librsvg needs gdk-pixbuf)
    cp -rP "${staging_destination}${PREFIX}/lib"/libgdk_pixbuf-2.0.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/gdk-pixbuf-2.0.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/gdk-pixbuf"
}
