// Core data contracts for «Соляной меридиан». Everything gameplay-facing is data-driven.
export type Domain = 'ground' | 'air' | 'sea';
export type Side = 'ally' | 'enemy';
export type ProfileId = 'arcade' | 'realistic' | 'sim';
export type DifficultyId = 'novice' | 'standard' | 'veteran' | 'custom';
export type TimeOfDay = 'dawn' | 'day' | 'dusk' | 'night';
export type WeatherId = 'clear' | 'overcast' | 'rain' | 'snow' | 'fog' | 'dust' | 'storm';
export type VisibilityId = 'normal' | 'limited' | 'poor';
export type ThemeId = 'temperate' | 'desert' | 'snow' | 'industrial' | 'airfield' | 'coast' | 'ocean';

export type ShellKind =
  | 'ap' | 'apcr' | 'aphe' | 'heat' | 'he' | 'he_frag' | 'smoke'
  | 'naval_ap' | 'naval_he' | 'aa' | 'mg'
  | 'bomb' | 'rocket' | 'torpedo' | 'depth';

export type MissionCategory = 'campaign' | 'scenario' | 'tutorial' | 'quick' | 'custom' | 'range';
export type ObjectiveKind =
  | 'destroy' | 'capture' | 'defend' | 'escort' | 'recon' | 'rescue'
  | 'survive' | 'return' | 'reach' | 'preserve' | 'protect';
export type Outcome = 'victory' | 'partial' | 'defeat';

export interface Vec2 { x: number; z: number; }

// ---------------------------------------------------------------------------
// Vehicle data
// ---------------------------------------------------------------------------
export interface AmmoDef {
  id: string;
  name: string;
  kind: ShellKind;
  pen: number;        // mm at muzzle (or blast rating for HE)
  damage: number;     // base damage
  velocity: number;   // m/s
  mass: number;       // kg
  explosive?: number; // HE filler factor 0..1
  radius?: number;    // blast radius, m
  spreadMult?: number;
  reloadMult?: number;
  share?: number;     // share of the weapon's capacity (default = equal split)
  desc: string;
}

export type WeaponCategory = 'main' | 'mg' | 'rocket' | 'bomb' | 'torpedo' | 'depth' | 'aa';

export interface WeaponDef {
  id: string;
  name: string;
  short: string;
  category: WeaponCategory;
  ammo: AmmoDef[];
  capacity: number;          // rounds / salvos for this weapon system
  reload: number;            // seconds per shot or salvo
  spread: number;            // base dispersion, degrees
  automatic?: boolean;       // fires continuously while trigger held
  fireRate?: number;         // rounds per second when automatic
  barrels?: number;          // visual / salvo multiplier
  elevation?: number;        // max elevation, deg
  traverse?: number;         // override traverse speed, deg/s
  arcs?: [number, number][]; // allowed relative arcs (ship mounts), deg
  desc?: string;
}

export interface ArmorSpec {
  front: number;
  side: number;
  rear: number;
  top: number;
  slope?: { front: number; side: number; rear: number };
}

export type ModStat =
  | 'power' | 'maxSpeed' | 'turn' | 'grip' | 'hp' | 'armorFront' | 'armorAll'
  | 'reload' | 'traverse' | 'spread' | 'aimSpeed' | 'viewRange' | 'repair'
  | 'thrust' | 'roll' | 'pitch' | 'fuel' | 'ammo' | 'damage';

export interface ModEffect { stat: ModStat; mult: number; }

export interface UpgradeDef {
  id: string;
  name: string;
  desc: string;
  costs: [number, number];
  mods: ModEffect[]; // applied per level (compounding)
}

export interface CrewRoleDef { role: string; label: string; count: number; }

export interface GroundStats {
  mass: number;          // t
  enginePower: number;   // hp
  maxSpeed: number;      // km/h
  reverseSpeed: number;  // km/h
  turnRate: number;      // deg/s at low speed
  turretSpeed: number;   // deg/s
  elevation: number;     // deg
  depression: number;    // deg
  viewRange: number;     // m
  repairRate: number;    // repair efficiency
  grip: number;          // 0.6..1.2
  turretType?: 'full' | 'casemate' | 'open';
}

export interface AirStats {
  mass: number;          // kg
  thrust: number;        // arbitrary thrust units (scaled in motion model)
  maxSpeed: number;      // km/h at sea level
  stallSpeed: number;    // km/h
  climbRate: number;     // m/s (reference for AI/info)
  rollRate: number;      // deg/s at cruise
  pitchRate: number;     // deg/s at cruise
  yawRate: number;       // deg/s at cruise
  gLimit: number;
  fuel: number;          // seconds of nominal flight
  viewRange: number;     // m
  repairRate: number;
  rotor?: boolean;       // helicopter
}

export interface SeaStats {
  mass: number;          // t
  maxSpeed: number;      // knots
  accel: number;         // m/s^2
  turnRate: number;      // deg/s at cruise
  draft: number;         // m
  viewRange: number;     // m
  repairRate: number;
  length: number;
  beam: number;
}

export interface ModelSpec {
  style: string;
  length: number;
  width: number;
  height: number;
  primary: string;
  secondary: string;
  accent: string;
}

export interface VehicleDef {
  id: string;
  name: string;
  designation: string;
  domain: Domain;
  kind: string;
  kindLabel: string;
  role: string;
  tier: 1 | 2 | 3;
  maker: string;
  starter?: boolean;
  aiOnly?: boolean;
  cost?: number;
  requires?: string[];
  desc: string;
  strong: string;
  weak: string;
  hp: number;
  armor: ArmorSpec;
  crew: CrewRoleDef[];
  weapons: WeaponDef[];
  upgrades: UpgradeDef[];
  ground?: GroundStats;
  air?: AirStats;
  sea?: SeaStats;
  model: ModelSpec;
}

// ---------------------------------------------------------------------------
// Settings / profile / AI
// ---------------------------------------------------------------------------
export type MarkerLevel = 'full' | 'limited' | 'none';
export type DamageModelId = 'forgiving' | 'standard' | 'hardcore';
export type FlightAssist = 'full' | 'partial' | 'off';

export interface ProfileConfig {
  sensitivity: number;
  aimAssist: boolean;
  hints: boolean;
  markers: MarkerLevel;
  damageModel: DamageModelId;
  difficulty: DifficultyId;
  flightAssist: FlightAssist;
  invertY: boolean;
}

export interface AiParams {
  accuracy: number;    // 0..1.5
  reaction: number;    // 0..1.5 (higher = faster)
  aggression: number;  // 0..1.5
  detection: number;   // 0..1.5
  coordination: number;// 0..1.5
  durability: number;  // 0..1.5 (damage taken multiplier for bots; 1 = default)
}

export interface AudioSettings {
  master: number; music: number; radio: number; engine: number; guns: number; ambience: number;
}

export interface AccessibilitySettings {
  uiScale: number;
  colorblind: 'none' | 'protanopia' | 'deuteranopia' | 'tritanopia';
  subtitles: boolean;
  cameraShake: number; // 0..1.5
  flashIntensity: number; // 0..1
  reducedMotion: boolean;
}

export interface GraphicsSettings {
  quality: 'low' | 'medium' | 'high';
  fov: number;
  drawDistance: number;
}

export interface Settings {
  classes: Record<Domain, { activeProfile: ProfileId; profiles: Record<ProfileId, ProfileConfig> }>;
  audio: AudioSettings;
  accessibility: AccessibilitySettings;
  graphics: GraphicsSettings;
  keybinds: Record<Domain, Record<string, string>>;
  aiCustom: AiParams;
}

// ---------------------------------------------------------------------------
// Save data
// ---------------------------------------------------------------------------
export interface CrewMember {
  id: string;
  name: string;
  callsign: string;
  domain: Domain;
  rank: string;
  xp: number;
  level: number;
  skills: { repair: number; observation: number; reload: number; reaction: number; coordination: number };
  missions: number;
}

export interface VehicleProgress {
  unlocked: boolean;
  upgrades: Record<string, number>;
  preferredAmmo?: string;
  crewId?: string;
}

export interface MissionRecord {
  attempts: number;
  outcomes: Record<Outcome, number>;
  bestOutcome?: Outcome;
  bestScore: number;
  secondaryDone: boolean;
  supportEarned?: string;
  lastPlayed?: number;
}

export interface ProfileStats {
  battles: number;
  wins: number;
  kills: number;
  shots: number;
  hits: number;
  damage: number;
  repairs: number;
  captures: number;
  assists: number;
  deaths: number;
  playSeconds: number;
}

export interface SaveData {
  version: number;
  callsign: string;
  createdAt: number;
  xp: number;
  credits: number;
  vehicles: Record<string, VehicleProgress>;
  crews: CrewMember[];
  campaign: {
    records: Record<string, MissionRecord>;
    support: Record<string, boolean>;
    lastStory?: string;
  };
  scenarios: Record<string, MissionRecord>;
  tutorials: Record<string, boolean>;
  statsByDomain: Record<Domain, ProfileStats>;
  settings: Settings;
  lastPlayed?: string;
}

// ---------------------------------------------------------------------------
// Map / mission data
// ---------------------------------------------------------------------------
export interface MapAnchors {
  west: Vec2; east: Vec2; center: Vec2; north: Vec2; south: Vec2;
  extra: Record<string, Vec2>;
}

export interface TownSpec { x: number; z: number; r: number; count: number; kind: 'village' | 'town' | 'industrial' | 'port' | 'fort' }
export interface ForestSpec { x: number; z: number; r: number; density: number; kind: 'pine' | 'broadleaf' | 'scrub' }
export interface AirfieldSpec { x: number; z: number; length: number; width: number; heading: number }
export interface HarborSpec { x: number; z: number; heading: number }

export interface MapDef {
  id: string;
  name: string;
  region: string;
  description: string;
  domainTags: Domain[];
  theme: ThemeId;
  size: number;
  water: boolean;
  waterLevel: number;
  weatherDefault: WeatherId;
  timeDefault: TimeOfDay;
  height: (x: number, z: number) => number;
  anchors: MapAnchors;
  towns: TownSpec[];
  forests: ForestSpec[];
  rocks: number;
  airfield?: AirfieldSpec;
  harbor?: HarborSpec;
  routeRoads: Vec2[][];
  convoyRoute?: Vec2[];
  patrolRoute?: Vec2[];
  landingBeach?: Vec2;
  subArea?: Vec2;
}

export interface AmmoLoad { weaponId: string; ammoId?: string; multiplier?: number; }

export interface SpawnOrder {
  vehicleId: string;
  side: Side;
  group?: string;       // used for targeting objectives
  tag?: string;
  anchor?: 'west' | 'east' | 'center' | 'north' | 'south' | string;
  offset?: [number, number];
  altitude?: number;
  yawOffset?: number;
  aiRole?: AiRole;
  name?: string;
  skill?: number;
  route?: Vec2[];
  passive?: boolean;
  count?: number;       // convenience: spawn several units
  spacing?: number;
}

export type AiRole =
  | 'assault' | 'defend' | 'hold' | 'convoy' | 'bomber' | 'escort' | 'patrol'
  | 'sub' | 'target' | 'landing' | 'shore' | 'strafe' | 'support';

export type ObjectiveTarget = {
  group?: string;       // destroy units of a group
  tag?: string;
  allEnemies?: boolean;
  heavyOnly?: boolean;
  unitId?: string;      // e.g. 'player', 'ally-base' (set at runtime)
  side?: Side;
  zone?: Vec2;          // for defend zones, capture zones, recon, rescue, reach
  radius?: number;
};

export interface ObjectiveDef {
  id: string;
  title: string;
  desc: string;
  kind: ObjectiveKind;
  optional?: boolean;
  target?: ObjectiveTarget;
  count?: number;       // required units / max losses for preserve
  duration?: number;    // seconds to hold / survive / defend
  hiddenUntilPrevious?: boolean;
  failsMission?: boolean; // optional=false always fails mission unless note says partial
  supportReward?: string; // campaign support flag granted when completed
  supportLabel?: string;
}

export interface TutorialStepDef {
  id: string;
  title: string;
  text: string;
  hint?: string;
  condition: 'move' | 'steer' | 'aim' | 'fire' | 'kill' | 'repair' | 'explode' | 'throttle' | 'pitch' | 'roll' | 'takeoff' | 'land' | 'rocket' | 'bomb' | 'captureZone' | 'reachZone' | 'turretTurn' | 'look' | 'priority' | 'depth' | 'torpedo' | 'dropAmmo';
  value?: number;
  zone?: Vec2;
  radius?: number;
  telemetry?: string;
  effect?: 'damageTrack' | 'ignite' | 'spawnTarget';
}

export interface SupportAbilityDef {
  id: 'barrage' | 'supply_drop' | 'air_recon';
  name: string;
  desc: string;
  key: string;
}

export interface MissionRewards { credits: number; xp: number; firstBonus?: number; }

export interface MissionRules {
  repairMode?: 'field' | 'safe' | 'none';
  rearm?: boolean;
  infiniteAmmo?: boolean;
  invulnerable?: boolean;
  freeCamera?: boolean;
  passiveAi?: boolean;
  noRewards?: boolean;
  limitedAmmoMult?: number;
  ammoMult?: number;
  courses?: boolean; // show training telemetry
  respawns?: number;
  fogOfWar?: boolean;
  tutorialVehicle?: string;
}

export interface MissionDef {
  id: string;
  title: string;
  subtitle: string;
  category: MissionCategory;
  domain: Domain;
  mapId: string;
  chapter?: string;
  chapterNo?: number;
  order?: number;
  timeOfDay: TimeOfDay;
  weather: WeatherId;
  visibility?: VisibilityId;
  situation: string;
  taskText: string;
  intel: string;
  supportText: string;
  playerVehicle: 'fixed' | 'anyUnlocked';
  fixedVehicleId?: string;
  playerAnchor?: 'west' | 'east';
  playerOffset?: [number, number];
  playerYaw?: number;
  playerAltitude?: number;
  forces: SpawnOrder[];
  objectives: ObjectiveDef[];
  timeLimit?: number;
  rewards: MissionRewards;
  rules?: MissionRules;
  tutorialSteps?: TutorialStepDef[];
  abilities?: SupportAbilityDef[];
  nextMissionId?: string;
  storyAfter?: { victory: string; defeat: string };
  supportFlag?: string;
  difficultyHint?: string;
  durationEstimate?: string;
  tutorialKind?: 'tank' | 'plane' | 'heli' | 'ship' | 'landing';
}

// ---------------------------------------------------------------------------
// Runtime loadout & results
// ---------------------------------------------------------------------------
export interface ModSet {
  power: number; maxSpeed: number; turn: number; grip: number; hp: number; armorFront: number; armorAll: number;
  reload: number; traverse: number; spread: number; aimSpeed: number; viewRange: number; repair: number;
  thrust: number; roll: number; pitch: number; fuel: number; ammo: number; damage: number;
}

export interface Loadout {
  vehicle: VehicleDef;
  upgrades: Record<string, number>;
  crew?: CrewMember;
  profileId: ProfileId;
  profile: ProfileConfig;
  difficulty: DifficultyId;
  ai: AiParams;
  mods: ModSet;
  rewardMult: number;
  crewBonus: { repair: number; reload: number; observation: number; reaction: number; coordination: number };
}

export interface ObjectiveState {
  def: ObjectiveDef;
  status: 'hidden' | 'active' | 'done' | 'failed';
  progress: number;
  required: number;
  timeLeft?: number;
  timer?: number;       // hold / survival elapsed
  counted?: number;     // units counted for destroy/reach etc
  note?: string;
  points: { x: number; z: number; r: number }[]; // runtime target zones
  unitIds: string[];    // runtime linked units
}

export interface HitReport {
  time: number;
  attackerId: string;
  targetId: string;
  targetName: string;
  attackerIsPlayer: boolean;
  targetIsPlayer: boolean;
  shell: string;
  shellShort: string;
  outcome: 'penetration' | 'ricochet' | 'no_pen' | 'splash' | 'destroyed' | 'hit' | 'miss' | 'module';
  faceLabel: string;
  armorMm?: number;
  angleDeg?: number;
  effectiveMm?: number;
  penMm?: number;
  moduleLabels: string[];
  damage: number;
  text: string;
  distance: number;
}

export interface ResultObjective {
  id: string;
  title: string;
  optional: boolean;
  status: 'done' | 'failed';
  desc: string;
}

export interface RewardLine { label: string; amount: number; kind: 'xp' | 'credits'; detail?: string; }

export interface BattleResult {
  missionId: string;
  missionTitle: string;
  category: MissionCategory;
  domain: Domain;
  outcome: Outcome;
  objectives: ResultObjective[];
  primaryDone: number;
  primaryTotal: number;
  secondaryDone: number;
  secondaryTotal: number;
  stats: {
    kills: number; groundKills: number; airKills: number; seaKills: number;
    assists: number; shots: number; hits: number; damage: number; repair: number;
    captures: number; defended: number; rescued: number; friendlyDamage: number;
    alliesLost: number; enemiesTotal: number; time: number; survived: boolean;
    spotted: number; orders: number;
  };
  rewardLines: RewardLine[];
  xp: number; credits: number;
  explanations: string[];
  unlocked: string[];
  newRecord: boolean;
  supportEarned?: string;
  nextMissionId?: string;
  canContinueStory?: boolean;
  entryTitle?: string;
  entryText?: string;
  score: number;
  replayAvailable: boolean;
}

// ---------------------------------------------------------------------------
// Replay
// ---------------------------------------------------------------------------
export interface ReplaySample {
  t: number;
  units: { i: number; x: number; y: number; z: number; yaw: number; pitch: number; roll: number; alive: number; hp: number }[];
}
export interface ReplayEvent {
  t: number; kind: 'shot' | 'explosion' | 'objective' | 'radio' | 'destroyed' | 'order';
  x?: number; y?: number; z?: number; x2?: number; y2?: number; z2?: number;
  text?: string; side?: Side; unit?: number; color?: string;
}
export interface ReplayUnitInfo { id: string; name: string; vehicleName: string; side: Side; domain: Domain; kind: string; isPlayer: boolean; }
export interface ReplayData { units: ReplayUnitInfo[]; samples: ReplaySample[]; events: ReplayEvent[]; duration: number; }
