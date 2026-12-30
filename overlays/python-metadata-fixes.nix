_final: prev: {
  # Workaround for nixpkgs pythonMetadataCheckHook mismatch ("pywalfox-native" vs "pywalfox")
  pywalfox-native =
    assert _final.lib.assertMsg (
      prev.pywalfox-native.pname != "pywalfox" && !(prev.pywalfox-native.dontCheckPythonMetadata or false)
    ) "pywalfox-native is fixed upstream in nixpkgs; remove this overlay";
    prev.pywalfox-native.overrideAttrs (_: {
      pname = "pywalfox";
    });
}
