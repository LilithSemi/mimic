{ asix }:

# Harbor emits the synthesis and place and route scripts into the IP, and
# asix runs them against the PDK.
{
  ip,
  name ? "${ip.name}-asic",
  topCell ? "MimicSoC",
  # The USB full speed clock.
  clockPeriodNs ? 20.833,
  ...
}@args:
let
  tapeout = asix.mkTapeout (
    args
    // {
      inherit
        ip
        name
        topCell
        clockPeriodNs
        ;
    }
  );
in
tapeout.overrideAttrs (prev: {
  passthru = (prev.passthru or { }) // {
    inherit ip;
    verify = asix.mkVerify { inherit tapeout; };
  };
})
