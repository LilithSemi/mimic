{
  lib,
  stdenvNoCC,
  mimic-ip,
}:

lib.extendMkDerivation {
  constructDrv = stdenvNoCC.mkDerivation;

  excludeDrvArgNames = [
    "board"
    "target"
    "pdkRoot"
    "pins"
    "cacheLines"
  ];

  extendDrvArgs =
    finalAttrs:
    {
      name,
      board ? null,
      target ? null,
      pdkRoot ? null,
      pins ? [ ],
      # Lines of the SD block cache. Null keeps the genip default.
      cacheLines ? null,
      ...
    }@args:
    let
      option =
        flag: value: lib.optionalString (value != null) "${flag} ${lib.escapeShellArg (toString value)}";
      pinFlags = lib.concatMapStringsSep " " (pin: "--pin ${lib.escapeShellArg pin}") pins;
    in
    builtins.removeAttrs args [
      "board"
      "target"
      "pdkRoot"
      "pins"
      "cacheLines"
    ]
    // {
      inherit name;
      dontUnpack = true;
      dontConfigure = true;
      nativeBuildInputs = (args.nativeBuildInputs or [ ]) ++ [ mimic-ip ];

      buildPhase = ''
        runHook preBuild
        mimic-genip \
          --output "$out" \
          ${option "--board" board} \
          ${option "--target" target} \
          ${option "--pdk-root" pdkRoot} \
          ${option "--cache-lines" cacheLines} \
          ${pinFlags}
        runHook postBuild
      '';

      dontInstall = true;

      passthru = {
        inherit
          board
          target
          pdkRoot
          pins
          cacheLines
          ;
      }
      // (args.passthru or { });
    };
}
