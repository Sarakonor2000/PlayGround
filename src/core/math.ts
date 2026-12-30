// Deterministic math helpers shared by simulation, terrain and UI.
export const DEG = Math.PI / 180;
export const RAD = 180 / Math.PI;

export function clamp(v: number, a: number, b: number): number { return v < a ? a : v > b ? b : v; }
export function lerp(a: number, b: number, t: number): number { return a + (b - a) * t; }
export function invLerp(a: number, b: number, v: number): number { return clamp((v - a) / (b - a), 0, 1); }
export function smoothstep(a: number, b: number, v: number): number { const t = clamp((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); }
export function damp(current: number, target: number, lambda: number, dt: number): number {
  return lerp(current, target, 1 - Math.exp(-lambda * dt));
}
export function wrapAngle(a: number): number {
  while (a > Math.PI) a -= Math.PI * 2;
  while (a < -Math.PI) a += Math.PI * 2;
  return a;
}
export function wrapDeg(a: number): number {
  while (a > 180) a -= 360;
  while (a < -180) a += 360;
  return a;
}
export function approachAngle(cur: number, target: number, maxDelta: number): number {
  const d = wrapAngle(target - cur);
  if (Math.abs(d) <= maxDelta) return target;
  return cur + Math.sign(d) * maxDelta;
}
export function approach(cur: number, target: number, maxDelta: number): number {
  if (Math.abs(target - cur) <= maxDelta) return target;
  return cur + Math.sign(target - cur) * maxDelta;
}
export function dist2D(ax: number, az: number, bx: number, bz: number): number {
  return Math.hypot(bx - ax, bz - az);
}
export function distSq2D(ax: number, az: number, bx: number, bz: number): number {
  const dx = bx - ax, dz = bz - az; return dx * dx + dz * dz;
}
export function fmtTime(sec: number, tenths = false): string {
  if (!isFinite(sec) || sec < 0) sec = 0;
  const m = Math.floor(sec / 60);
  const s = Math.floor(sec % 60);
  if (tenths) { const t = Math.floor((sec * 10) % 10); return `${m}:${String(s).padStart(2, '0')}.${t}`; }
  return `${m}:${String(s).padStart(2, '0')}`;
}
export function fmtNum(n: number, digits = 0): string {
  if (!isFinite(n)) return '—';
  return n.toLocaleString('ru-RU', { minimumFractionDigits: digits, maximumFractionDigits: digits });
}
export function compassLabel(deg: number): string {
  const names = ['С', 'СВ', 'В', 'ЮВ', 'Ю', 'ЮЗ', 'З', 'СЗ'];
  const i = Math.round(((deg % 360) + 360) % 360 / 45) % 8;
  return names[i];
}
// Heading: yaw=0 faces +Z (south on the tactical map, which draws north up). Bearing 0 = north (-Z).
export function yawToCompass(yaw: number): number {
  return (((-yaw * RAD + 180) % 360) + 360) % 360;
}
export function compassToYaw(bearingDeg: number): number {
  return -((bearingDeg - 180) * DEG);
}

// Seeded RNG (mulberry32)
export class RNG {
  private s: number;
  constructor(seed: number) { this.s = seed >>> 0 || 1; }
  next(): number {
    this.s |= 0; this.s = (this.s + 0x6d2b79f5) | 0;
    let t = Math.imul(this.s ^ (this.s >>> 15), 1 | this.s);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  }
  range(a: number, b: number): number { return a + (b - a) * this.next(); }
  int(a: number, b: number): number { return Math.floor(this.range(a, b + 1)); }
  pick<T>(arr: T[]): T { return arr[Math.floor(this.next() * arr.length)]; }
  chance(p: number): boolean { return this.next() < p; }
  sign(): number { return this.next() < 0.5 ? -1 : 1; }
  gauss(): number { return (this.next() + this.next() + this.next() + this.next() - 2) / 0.577; }
}

// Value noise
function hash2(ix: number, iz: number, seed: number): number {
  let h = Math.imul(ix | 0, 374761393) ^ Math.imul(iz | 0, 668265263) ^ Math.imul(seed | 0, 1274126177);
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  h ^= h >>> 16;
  return (h >>> 0) / 4294967296;
}
export function valueNoise(x: number, z: number, seed = 1): number {
  const ix = Math.floor(x), iz = Math.floor(z);
  const fx = x - ix, fz = z - iz;
  const ux = fx * fx * (3 - 2 * fx), uz = fz * fz * (3 - 2 * fz);
  const a = hash2(ix, iz, seed), b = hash2(ix + 1, iz, seed), c = hash2(ix, iz + 1, seed), d = hash2(ix + 1, iz + 1, seed);
  return lerp(lerp(a, b, ux), lerp(c, d, ux), uz);
}
export function fbm(x: number, z: number, seed = 1, octaves = 4, lacunarity = 2.0, gain = 0.5): number {
  let amp = 0.5, freq = 1, sum = 0, norm = 0;
  for (let i = 0; i < octaves; i++) {
    sum += amp * valueNoise(x * freq, z * freq, seed + i * 101);
    norm += amp; amp *= gain; freq *= lacunarity;
  }
  return sum / norm; // 0..1
}
export function gauss2D(x: number, z: number, cx: number, cz: number, r: number): number {
  const dx = x - cx, dz = z - cz;
  return Math.exp(-(dx * dx + dz * dz) / (r * r));
}

// Ray / geometry helpers (segment = p + d*t, t in [0,1])
export interface RayHit { t: number; x: number; y: number; z: number; }
export function segmentSphere(px: number, py: number, pz: number, dx: number, dy: number, dz: number, cx: number, cy: number, cz: number, r: number): number | null {
  const ox = px - cx, oy = py - cy, oz = pz - cz;
  const a = dx * dx + dy * dy + dz * dz;
  const b = 2 * (ox * dx + oy * dy + oz * dz);
  const c = ox * ox + oy * oy + oz * oz - r * r;
  const disc = b * b - 4 * a * c;
  if (disc < 0 || a < 1e-9) return null;
  const sq = Math.sqrt(disc);
  let t = (-b - sq) / (2 * a);
  if (t < 0) t = (-b + sq) / (2 * a);
  if (t < 0 || t > 1) return null;
  return t;
}
export function pointSegmentDist2D(px: number, pz: number, ax: number, az: number, bx: number, bz: number): number {
  const dx = bx - ax, dz = bz - az;
  const l = dx * dx + dz * dz;
  let t = l > 1e-6 ? ((px - ax) * dx + (pz - az) * dz) / l : 0;
  t = clamp(t, 0, 1);
  return Math.hypot(px - (ax + dx * t), pz - (az + dz * t));
}
export function pointSegmentDist(px: number, py: number, pz: number, ax: number, ay: number, az: number, bx: number, by: number, bz: number): number {
  const dx = bx - ax, dy = by - ay, dz = bz - az;
  const l = dx * dx + dy * dy + dz * dz;
  let t = l > 1e-6 ? ((px - ax) * dx + (py - ay) * dy + (pz - az) * dz) / l : 0;
  t = clamp(t, 0, 1);
  return Math.hypot(px - (ax + dx * t), py - (ay + dy * t), pz - (az + dz * t));
}
export function uid(prefix = 'u'): string {
  return `${prefix}_${Math.random().toString(36).slice(2, 9)}`;
}
export function plural(n: number, one: string, few: string, many: string): string {
  const n10 = n % 10, n100 = n % 100;
  if (n10 === 1 && n100 !== 11) return one;
  if (n10 >= 2 && n10 <= 4 && (n100 < 12 || n100 > 14)) return few;
  return many;
}
