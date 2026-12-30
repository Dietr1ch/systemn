{ ... }:

{
  nixpkgs = {
    overlays = [
      (_: prev: {

        # 2026-12-30: OpenSnitch eBPF
        # LLVM 23 aborts in llc; build the eBPF module with LLVM 22 instead.
        # https://github.com/evilsocket/opensnitch/issues/1686
        # https://github.com/NixOS/nixpkgs/issues/608005
        kernelPackagesExtensions = prev.kernelPackagesExtensions ++ [
          (_: kernelPrev: {
            opensnitch-ebpf = kernelPrev.opensnitch-ebpf.override {
              llvmPackages = prev.llvmPackages_22;
            };
          })
        ];

      })
    ];
  };
}
