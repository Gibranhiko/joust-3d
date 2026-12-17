// Independent sequences. The simulation starts where the original island build ended.
export const scenerySeed = 412;
export const simulationSeed = 743879885;

export function createRandom(seed: number) {
  return () => {
    seed = (seed * 16807) % 2147483647;
    return seed / 2147483647;
  };
}
