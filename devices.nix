# Declarative build targets. FPGA entries produce generated IP and a bitstream.
# PDK entries produce generated ASIC IP for a later tapeout flow.
{
  mimic-ip,
  sky130-pdk ? null,
  gf180mcu-pdk ? null,
  asix ? null,
}:
{
  orangecrab-25f = {
    kind = "fpga";
    ip = mimic-ip.mkDevice {
      name = "mimic-orangecrab-25f";
      board = "orangecrab-25f";
    };
  };

  sky130-hd = {
    kind = "asic";
    ip = mimic-ip.mkDevice {
      name = "mimic-sky130-hd";
      target = "sky130:hd";
      # No SRAM macros yet, so the cache is flops. Keep it at the minimum.
      cacheLines = 2;
      pdkRoot = "${sky130-pdk}/${sky130-pdk.pdkPath}";
    };
    pdk = sky130-pdk;
  };

  gf180mcu-3v3 = {
    kind = "asic";
    ip = mimic-ip.mkDevice {
      name = "mimic-gf180mcu-3v3";
      target = "gf180mcu:3v3";
      cacheLines = 2;
      pdkRoot = "${gf180mcu-pdk}/${gf180mcu-pdk.pdkPath}";
    };
    pdk = gf180mcu-pdk;
    fab = asix.fabs.wafer-space.gf180mcuD;
    fabSlot = "1x1";
  };
}
