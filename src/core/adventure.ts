export function standings(scores: readonly number[]) {
  const highest = Math.max(...scores);
  const first = scores.indexOf(highest);
  const tied = first !== scores.lastIndexOf(highest);
  return {
    highest,
    tied,
    leader: highest > 0 && !tied ? first : -1,
    places: scores.map(score => 1 + scores.filter(n => n > score).length),
  };
}
export const goals = [
  { key: 'plumes', text: 'Recoge 10 plumas', total: 10 },
  { key: 'kills', text: 'Derriba a 5 rivales', total: 5 },
  { key: 'escaped', text: 'Escapa como huevo', total: 1 },
] as const;
export function duration(seconds: number) {
  const n = Math.floor(seconds);
  return Math.floor(n / 60) + ':' + String(n % 60).padStart(2, '0');
}

export function collection(mask: number) {
  const found = mask.toString(2).split('1').length - 1;
  return mask === 127 ? '8/8 · Huevo solar' : found + '/7 · Huevos ocultos';
}
