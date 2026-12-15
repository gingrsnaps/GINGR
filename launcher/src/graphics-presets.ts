import { advancedEngineFields, graphicsTabFields, postfxFields, upscalingTabFields, worldFields } from './controls'
import { t } from './i18n'
import { flushSettingWrites, saveConfig } from './persistence'
import { formatChoiceLabel, isNvidiaGpu, settingValue } from './render'
import { state } from './state'
import { type LaunchOptions, type Values } from './types'
import { views } from './views'

type GraphicsPreset = {
  launch: Partial<LaunchOptions>
  settings: Values
}

const profiles = [
  { id: 'performance', label: 'Performance', console: 'series-s', mode: 'performance', texture: '1 level down', draw: '80%', density: '65%', blur: 'off' },
  { id: 'balanced', label: 'Balanced', console: 'series-s', mode: 'quality', texture: 'full', draw: '100%', density: '100%', blur: 'default' },
  { id: 'quality', label: 'Quality', console: 'series-x', mode: 'native', texture: 'full', draw: '125%', density: '100%', blur: 'default' },
]

function presetOverrides(): [string, string][] {
  const pins = state.config.linux?.pins
  if (!pins) return []
  return (['upscaler', 'upscaler_mode', 'frame_generation'] as const)
    .flatMap(key => pins[key] ? [[key, pins[key]]] : [])
}

function upscalingPreset(nvidia: boolean, mode: string): GraphicsPreset {
  const provider = nvidia ? 'dlss' : 'fsr'
  const settings: Values = {
    upscaler: provider, upscaler_mode: mode, frame_generator: provider, frame_generation: '2x',
  }
  // Compute the writable subset once. Matching, preview and apply must agree.
  for (const [key] of presetOverrides()) delete settings[key]
  if (nvidia) settings.reflex = 'on'
  return { launch: nvidia ? { useMfgUnlocker: true } : {}, settings }
}

function graphicsPresets() {
  const nvidia = isNvidiaGpu()
  const hardware = [
    { id: 'gingr-3070', label: 'RTX 3070 / i9', console: 'series-s', mode: 'quality', texture: 'full', draw: '100%', density: '75%', blur: 'off' },
    { id: 'gingr-refresh', label: 'RTX 3070 High Performance', console: 'series-s', mode: 'balanced', texture: '1 level down', draw: '80%', density: '75%', blur: 'off' },
    { id: 'gingr-quality', label: 'RTX 3070 Visual Quality', console: 'series-s', mode: 'balanced', texture: 'full', draw: '100%', density: '100%', blur: 'off' },
    { id: 'gingr-stable', label: 'RTX 3070 Stable', console: 'series-s', mode: 'performance', texture: '1 level down', draw: '80%', density: '65%', blur: 'off' },
    { id: 'gingr-40', label: 'RTX 40 Series', console: 'series-s', mode: 'quality', texture: 'full', draw: '100%', density: '75%', blur: 'off' },
    { id: 'gingr-50', label: 'RTX 50 Series', console: 'series-s', mode: 'quality', texture: 'full', draw: '100%', density: '75%', blur: 'off' },
    { id: 'gingr-low', label: '6 GB GPU', console: 'series-s', mode: 'performance', texture: '2 levels down', draw: '80%', density: '65%', blur: 'off' },
    { id: 'gingr-mid', label: '10–12 GB GPU', console: 'series-s', mode: 'quality', texture: 'full', draw: '100%', density: '100%', blur: 'off' },
    { id: 'gingr-high', label: '16+ GB GPU', console: 'series-x', mode: 'quality', texture: 'full', draw: '100%', density: '100%', blur: 'off' },
  ].filter(p => nvidia || !['gingr-3070', 'gingr-stable', 'gingr-refresh', 'gingr-quality', 'gingr-40', 'gingr-50'].includes(p.id))
  return [...hardware, ...profiles].map(profile => {
    const { launch, settings } = upscalingPreset(nvidia, profile.mode)
    launch.console = profile.console
    Object.assign(settings, {
      texture_detail: profile.texture, draw_scale: profile.draw, crowd_density: profile.density,
      traffic_density: profile.density, motion_blur: profile.blur, depth_of_field: profile.blur,
    })
    if (profile.id.startsWith('gingr-')) {
      launch.prepareMode = 'full'
      launch.lazyPipelines = false
      launch.useMfgUnlocker = false
      launch.subrenderWorkers = 0
      launch.dlssInt8 = 'off'
      launch.dlssPreset = 'default'
      launch.gpuCrashDiagnostics = false
      launch.cardBudget = null
      launch.streamBudget = null
      launch.keptMipsMb = null
      launch.mipBias = null
      Object.assign(settings, { frame_warp: 'off', neural_rendering: 'off', ray_reconstruction: 'off' })
      if ('frame_generation' in settings) settings.frame_generation = 'off'
      if (!state.config.linux?.pins?.frame_rate) settings.frame_rate = profile.id === 'gingr-refresh' ? '40' : '30'
      launch.resolution = ['gingr-high', 'gingr-quality'].includes(profile.id) ? '2560x1440' : '1920x1080'
      return { id: profile.id, label: profile.label, description: `${profile.console} · ${nvidia ? 'DLSS' : 'FSR'} ${profile.mode} · ${settings.frame_rate} FPS target · Full preparation · FG off unless pinned`, launch, settings }
    }
    const mode = profile.mode === 'native' && !nvidia ? t('Native') : formatChoiceLabel(profile.mode)
    const description = [
      profile.console === 'series-s' ? 'Series S' : 'Series X',
      ...(presetOverrides().length
        ? [upscalingPresetLabel(nvidia, profile.mode)]
        : [t('{0} {1} + {0} FG 2×', nvidia ? 'DLSS' : 'FSR', mode), ...(nvidia ? [t('Reflex and MFG-Unlocker on')] : [])]),
      t('Textures {0}', formatChoiceLabel(profile.texture)),
      t('Draw distance {0}', profile.draw), t('Crowds and traffic {0}', profile.density),
      t('Motion blur and depth of field {0}', formatChoiceLabel(profile.blur)),
    ].join(' · ')
    return { id: profile.id, label: profile.label, description, launch, settings }
  })
}

// Preserve the player's output size, FPS cap and other independent choices.
// Track them alongside the preset so changing any graphics row also clears it.
function graphicsSnapshot(): string {
  return JSON.stringify([...graphicsTabFields, ...postfxFields, ...upscalingTabFields, ...worldFields, ...advancedEngineFields]
    .map(key => key in state.config.launch ? state.config.launch[key as keyof LaunchOptions] : settingValue(key)))
}

const snapshotKey = 'gingr.graphicsPreset'
let snapshot: string | null = null
function matchesPreset({ launch, settings }: GraphicsPreset): boolean {
  if (state.hardwarePending || state.savingCount > 0 || state.saveError) return false
  if (!snapshot) {
    try { snapshot = localStorage.getItem(snapshotKey) } catch { /* session only */ }
  }
  return (!snapshot || snapshot === graphicsSnapshot()) &&
    Object.entries(launch).every(([key, value]) => state.config.launch[key as keyof LaunchOptions] === value) &&
    Object.entries(settings).every(([key, value]) => settingValue(key) === value)
}

function applyPreset({ launch, settings }: GraphicsPreset, label: string): void {
  if (Object.keys(launch).length) {
    Object.assign(state.config.launch, launch)
    void saveConfig().catch(() => undefined) // saveConfig reports the error.
  }
  for (const [key, value] of Object.entries(settings)) {
    state.pendingSettingWrites[key] = value
    if (value === 'default') delete state.values[key]
    else state.values[key] = value
  }
  void flushSettingWrites(label)
}

function applyGraphicsPreset(id: string): void {
  const preset = graphicsPresets().find(item => item.id === id)
  if (!preset || state.hardwarePending) return
  applyPreset(preset, presetOverrides().length ? preset.description : t(preset.label))
  snapshot = graphicsSnapshot()
  try { localStorage.setItem(snapshotKey, snapshot) } catch { /* session only */ }
  views.refreshSettingsViewPreservingFocus()
}

function upscalingPresetLabel(nvidia: boolean, mode = 'quality'): string {
  const overrides = presetOverrides()
  if (overrides.length) {
    const { settings } = upscalingPreset(nvidia, mode)
    const applied = ['upscaler', 'upscaler_mode', 'frame_generator', 'frame_generation']
      .filter(key => key in settings)
      .map(key => t('{0}: {1}', t(state.definitions.get(key)?.label ?? key), formatChoiceLabel(settings[key])))
    if (nvidia) applied.push(t('Reflex and MFG-Unlocker on'))
    const excluded = overrides.map(([key, value]) =>
      t('{0}: {1}', t(state.definitions.get(key)?.label ?? key), formatChoiceLabel(value)))
    return [...applied, t('Unchanged by preset · {0}', excluded.join(', '))].join(' · ')
  }
  return nvidia ? t('DLSS Quality + DLSS FG 2× + Reflex + MFG-Unlocker') : t('FSR Quality + FSR FG 2×')
}

// The Settings shortcut changes only upscaling and frame generation.
function applyBestPreset(): void {
  if (state.hardwarePending) return
  const nvidia = isNvidiaGpu()
  applyPreset(upscalingPreset(nvidia, 'quality'), upscalingPresetLabel(nvidia))
  views.refreshSettingsViewPreservingFocus()
}

export { applyBestPreset, applyGraphicsPreset, graphicsPresets, matchesPreset, presetOverrides, upscalingPresetLabel }
