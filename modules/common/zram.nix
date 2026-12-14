{ ... }:

{
  # Compressed in-RAM swap (fleet default for laptop, Raspberry Pi, and VPS)
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };
}
