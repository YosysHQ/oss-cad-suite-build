cd gtkwave

if [ ${ARCH} != 'linux-x64' ]; then
    case ${ARCH} in
        linux-arm64)  SYSTEM=linux;   CPU=aarch64 ;;
        darwin-arm64) SYSTEM=darwin;  CPU=aarch64 ;;
        windows-x64)  SYSTEM=windows; CPU=x86_64 ;;
    esac
    cat > cross.ini <<CROSS_EOF
[binaries]
c = '${CC}'
cpp = '${CXX}'
ar = '${AR}'
strip = '${STRIP}'
pkgconfig = 'pkg-config'

[host_machine]
system = '${SYSTEM}'
cpu_family = '${CPU}'
cpu = '${CPU}'
endian = 'little'
CROSS_EOF
    CROSS_ARG="--cross-file cross.ini"
fi

meson setup builddir --prefix=${INSTALL_PREFIX} --libdir=lib -Dupdate_mime_database=false -Dintrospection=false -Dtests=false -Dset_rpath=disabled ${CROSS_ARG}
ninja -C builddir -j${NPROC}
DESTDIR=${OUTPUT_DIR} ninja -C builddir install
rm -rf ${OUTPUT_DIR}${INSTALL_PREFIX}/lib/pkgconfig
rm -rf ${OUTPUT_DIR}${INSTALL_PREFIX}/include
if [ ${ARCH_BASE} == 'darwin' ]; then
    install_name_tool -id ${OUTPUT_DIR}${INSTALL_PREFIX}/lib/libfst.1.dylib ${OUTPUT_DIR}${INSTALL_PREFIX}/lib/libfst.1.dylib
    install_name_tool -id ${OUTPUT_DIR}${INSTALL_PREFIX}/lib/libgtkwave.dylib ${OUTPUT_DIR}${INSTALL_PREFIX}/lib/libgtkwave.dylib
    find "${OUTPUT_DIR}${INSTALL_PREFIX}" -type f -exec sh -c '
    for file; do
        install_name_tool -change "'"${INSTALL_PREFIX}"'/lib/libfst.1.dylib" "'"${OUTPUT_DIR}${INSTALL_PREFIX}"'/lib/libfst.1.dylib" "$file" 2>/dev/null || true
        install_name_tool -change "'"${INSTALL_PREFIX}"'/lib/libgtkwave.dylib" "'"${OUTPUT_DIR}${INSTALL_PREFIX}"'/lib/libgtkwave.dylib" "$file" 2>/dev/null || true
    done
    ' sh {} +
fi 
