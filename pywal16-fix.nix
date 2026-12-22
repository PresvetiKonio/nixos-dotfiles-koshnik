{ ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (pyFinal: pyPrev: {
          pywal16 = pyPrev.pywal16.overridePythonAttrs (old: {
            makeWrapperArgs = [
              "--prefix" "PATH" ":" "${prev.lib.makeBinPath [ prev.imagemagick ]}"
            ];
          });
        })
      ];
    })
  ];
}
