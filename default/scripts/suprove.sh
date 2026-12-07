export PATH=${BUILD_DIR}/python3-native${INSTALL_PREFIX}/bin:$PATH
cd suprove
patch -p1 < ${PATCHES_DIR}/suprove.diff
if [ ${ARCH} != 'linux-x64' ]; then
      sed -i -re 's,ARCHFLAGS_EXE=\$\{CMAKE_CURRENT_BINARY_DIR\}/abc_arch_flags_program.exe,ARCHFLAGS=\"-DLIN64 -DSIZEOF_VOID_P=8 -DSIZEOF_LONG=8 -DSIZEOF_INT=4\",g' abc/CMakeLists.txt
fi
pushd abc-zz
git checkout master
popd
if [ ${PACK_SOURCES} == 'True' ]; then
      pushd ..
      mkdir -p ${OUTPUT_DIR}${INSTALL_PREFIX}/src
      tar -cf ${OUTPUT_DIR}${INSTALL_PREFIX}/src/suprove.tar suprove
      popd
fi
mkdir -p build
cd build
cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=${OUTPUT_DIR}${INSTALL_PREFIX}/super_prove \
      -DPYTHON_EXECUTABLE=${BUILD_DIR}/python3-native${INSTALL_PREFIX}/bin/python3.11 \
      -DPYTHON_INCLUDE_DIR=${BUILD_DIR}/python3${INSTALL_PREFIX}/include/python3.11 \
      -DPYTHON_LIBRARY=${BUILD_DIR}/python3${INSTALL_PREFIX}/lib/libpython3.11${SHARED_EXT} \
      ..
make -j${NPROC}
make -j${NPROC} install
mkdir -p ${OUTPUT_DIR}${INSTALL_PREFIX}/bin
cat > ${OUTPUT_DIR}${INSTALL_PREFIX}/bin/suprove <<EOT
#!/usr/bin/env bash
tool=super_prove; if [ "\$1" != "\${1#+}" ]; then tool="\${1#+}"; shift; fi
export PYTHONNOUSERSITE=1
export PYTHONPATH=\$(dirname \${BASH_SOURCE[0]})/../lib/python3.11:\$(dirname \${BASH_SOURCE[0]})/../lib/python3.11/site-packages
exec \$(dirname \${BASH_SOURCE[0]})/../super_prove/bin/\${tool}.sh "\$@"
EOT
chmod +x ${OUTPUT_DIR}${INSTALL_PREFIX}/bin/suprove
