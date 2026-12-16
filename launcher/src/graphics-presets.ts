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
  { id: 'optimal', label: 'Optimal (Auto)' },
  { id: 'low-spec', label: 'Low-Spec' },
  { id: 'performance', label: 'Maximum FPS' },
  { id: 'balanced', label: 'Balanced' },
  { id: 'high-quality', label: 'High Quality' },
  { id: 'quality', label: 'Maximum Quality' },
  { id: 'stability', label: 'Maximum Stability' },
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
    upscaler: provider, upscaler_mode: mode, frame_generator: provider, frame_generation: 'off',
  }
  // Compute the writable subset once. Matching, preview and apply must agree.
  for (const [key] of presetOverrides()) delete settings[key]
  if (nvidia) settings.reflex = 'on'
  else settings.reflex = 'off'
  return { launch: nvidia ? { useMfgUnlocker: false } : {}, settings }
}

function graphicsPresets() {
  const hw = state.hardware
  const vram = (hw?.vramBytes ?? 0) / 1073741824
  const cores = hw?.logicalCores ?? 0
  const ram = (hw?.ramBytes ?? 0) / 1073741824
  const dlss = isNvidiaGpu() && /\bRTX\b/i.test(hw?.gpu ?? '')
  const constrained = vram < 7 || cores < 8 || (ram > 0 && ram < 16)
  return profiles.map(profile => {
    const optimal = profile.id === 'optimal'
    const display = optimal && typeof screen !== 'undefined' ? screen : null
    const wide = !!display && display.width / display.height >= 2.2
    const low = profile.id === 'low-spec'
    const high = profile.id === 'high-quality'
    const fast = profile.id === 'performance'
    const stable = profile.id === 'stability'
    const quality = profile.id === 'quality'
    const pixels = display ? display.width * display.height : 1920 * 1080
    const budgetGpu = /\b(?:RTX 20[56]0|RTX 3050|GTX|RX 6[345]00|RX 5500)\b/i.test(hw?.gpu ?? '')
    const lowMemory = vram < 6 || (ram > 0 && ram < 16)
    const mode = optimal ? (lowMemory || (budgetGpu && pixels > 2200000) ? 'performance' : constrained || budgetGpu || pixels > 4000000 ? 'balanced' : 'quality') : low || stable || (constrained && fast) ? 'performance' : fast || constrained ? 'balanced' : 'quality'
    const density = optimal && (cores < 16 || lowMemory) ? '40%' : low ? '40%' : stable ? '50%' : constrained ? '65%' : (quality || high) && cores >= 12 ? '100%' : '75%'
    const launch: Partial<LaunchOptions> = {
      console: quality && vram >= 16 && cores >= 12 && ram >= 32 ? 'series-x' : 'series-s',
      prepareMode: 'full', lazyPipelines: false, useMfgUnlocker: false, subrenderWorkers: optimal ? (cores < 12 ? 5 : 6) : 0,
      dlssInt8: 'off', dlssPreset: 'default', cardBudget: null, streamBudget: null, keptMipsMb: null, mipBias: null,
    }
    if (optimal && display) {
      launch.ultrawide = wide && display.width >= 3440 && display.height >= 1440 && vram >= 7
      launch.resolution = launch.ultrawide ? '3440x1440' : lowMemory ? '1280x720' : display.width >= 2560 && display.height >= 1440 && !constrained && !budgetGpu ? '2560x1440' : display.width >= 1920 && display.height >= 1080 ? '1920x1080' : '1280x720'
    }
    const settings: Values = {
      upscaler: dlss ? 'dlss' : 'fsr', upscaler_mode: mode, frame_generation: 'off',
      texture_detail: low || vram < 6 ? '2 levels down' : constrained || fast || stable || (optimal && vram < 12) ? '1 level down' : 'full',
      draw_scale: optimal && (lowMemory || cores < 16) ? '70%' : low ? '70%' : stable || fast || constrained ? '80%' : '100%', crowd_density: density, traffic_density: density,
      motion_blur: 'off', depth_of_field: high ? 'default' : 'off', frame_warp: 'off', neural_rendering: 'off', ray_reconstruction: 'off',
      frame_rate: optimal ? '30' : low && constrained ? '20' : fast && !constrained ? '40' : '30',
    }
    settings.reflex = dlss ? 'on' : 'off'
    for (const [key] of presetOverrides()) delete settings[key]
    if (state.config.linux?.pins?.frame_rate) delete settings.frame_rate
    return { ...profile, launch, settings, description: `${launch.console} · ${dlss ? 'DLSS' : 'FSR'} ${mode} · ${density} density · ${settings.frame_rate ?? 'Pinned'} FPS target · FG off unless pinned · Starting point, not benchmarked` }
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
let selectedPreset: string | null = null
function lastGraphicsPreset(): string | null {
  if (!selectedPreset) {
    try { selectedPreset = localStorage.getItem(snapshotKey + '.id') } catch { /* session only */ }
  }
  return selectedPreset
}
function matchesPreset({ launch, settings, id }: GraphicsPreset & { id?: string }): boolean {
  if (state.hardwarePending || state.saveError) return false
  if (!snapshot) {
    try { snapshot = localStorage.getItem(snapshotKey); selectedPreset = localStorage.getItem(snapshotKey + ".id") } catch { /* session only */ }
  }
  return (!selectedPreset || !id || selectedPreset === id) && (!snapshot || snapshot === graphicsSnapshot()) &&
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
  selectedPreset = id
  snapshot = graphicsSnapshot()
  try { localStorage.setItem(snapshotKey, snapshot); localStorage.setItem(snapshotKey + ".id", id) } catch { /* session only */ }
  views.refreshSettingsViewPreservingFocus()
}

function upscalingPresetLabel(nvidia: boolean, mode = 'quality'): string {
  const overrides = presetOverrides()
  if (overrides.length) {
    const { settings } = upscalingPreset(nvidia, mode)
    const applied = ['upscaler', 'upscaler_mode', 'frame_generator', 'frame_generation']
      .filter(key => key in settings)
      .map(key => t('{0}: {1}', t(state.definitions.get(key)?.label ?? key), formatChoiceLabel(settings[key])))
    if (nvidia) applied.push(t('Reflex on; MFG-Unlocker off'))
    const excluded = overrides.map(([key, value]) =>
      t('{0}: {1}', t(state.definitions.get(key)?.label ?? key), formatChoiceLabel(value)))
    return [...applied, t('Unchanged by preset · {0}', excluded.join(', '))].join(' · ')
  }
  return nvidia ? t('DLSS Quality + Reflex; FG off') : t('FSR Quality; FG off')
}

// The Settings shortcut changes only upscaling and frame generation.
function applyBestPreset(): void {
  if (state.hardwarePending) return
  const nvidia = isNvidiaGpu() && /\bRTX\b/i.test(state.hardware?.gpu ?? '')
  applyPreset(upscalingPreset(nvidia, 'quality'), upscalingPresetLabel(nvidia))
  views.refreshSettingsViewPreservingFocus()
}

export { lastGraphicsPreset, applyBestPreset, applyGraphicsPreset, graphicsPresets, matchesPreset, presetOverrides, upscalingPresetLabel }
