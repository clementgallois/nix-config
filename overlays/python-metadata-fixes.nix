_final: prev: {
  # Workaround for nixpkgs pythonMetadataCheckHook mismatch ("pywalfox-native" vs "pywalfox")
  pywalfox-native =
    assert _final.lib.assertMsg (
      prev.pywalfox-native.pname != "pywalfox" && !(prev.pywalfox-native.dontCheckPythonMetadata or false)
    ) "pywalfox-native is fixed upstream in nixpkgs; remove this overlay";
    prev.pywalfox-native.overrideAttrs (_: {
      pname = "pywalfox";
    });

  # Workaround for nixpkgs pythonMetadataCheckHook mismatch ("proton-vpn" vs "proton-vpn-gtk-app")
  proton-vpn =
    assert _final.lib.assertMsg (
      prev.proton-vpn.pname != "proton-vpn-gtk-app" && !(prev.proton-vpn.dontCheckPythonMetadata or false)
    ) "proton-vpn is fixed upstream in nixpkgs; remove this overlay";
    prev.proton-vpn.overrideAttrs (_: {
      pname = "proton-vpn-gtk-app";
    });
}
