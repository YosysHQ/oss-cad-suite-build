yosys_prefix="${BUILD_DIR}/yosys${INSTALL_PREFIX}"
yosys="${yosys_prefix}/bin/yosys"
yosys_config="${yosys_prefix}/bin/yosys-config"

sed -i "s|${INSTALL_PREFIX}/share|${yosys_prefix}/share|g" "$yosys_config"

cd "${BUILD_DIR}/yosys-checkrtl-plugin/src/plugins/checkrtl"
cmake -DSRC="$PWD/models" -DOUT="$PWD/models_builtin.inc" -P models_embed.cmake
cmake -DYOSYS="$yosys" -DOUT="$PWD/yosys_built_for.inc" -P version_guard.cmake

plugin_dir="${OUTPUT_DIR}${INSTALL_PREFIX}/share/yosys/plugins"
mkdir -p "$plugin_dir"
"$yosys_config" --build "$plugin_dir/checkrtl.so" -O2 -I. *.cc checks/*.cc

cd tests/cdc
"$yosys" -m "$plugin_dir/checkrtl.so" -p 'read_verilog -sv cdc.sv; hierarchy -check -top cdc; checkrtl -rule cdc -expect cdc 7'
