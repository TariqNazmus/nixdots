{ ... }:

{
  # Compressed in-RAM swap (useful on PC, laptop, and Raspberry Pi)
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };
}
