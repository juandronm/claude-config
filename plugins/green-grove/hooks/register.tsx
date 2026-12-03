import type { Register, ThemeSetArgs } from 'claude-code'

import { makeColors } from './make-colors.js'

const { theme, problems } = makeColors({
  label: 'Green grove',
  only: 'dark',
  roles: { accent: '#5fd38a', danger: '#e0675a', success: '#8fd65a', warning: '#e0b04a', pro: '#9a8ae0' },
  dark: {
    gray: {
      anchors: {
        'surface-0': '#0c1a12',
        'surface-1': '#112319',
        'surface-2': '#162b1f',
        'surface-3': '#1b3225',
        'text-primary': '#e4f2e8',
        'text-secondary': '#bcd6c4',
        'text-muted': '#93b39d',
      },
    },
  },
})

const rect = (x: number, y: number, w: number, h: number, fill: string, cls = '') =>
  `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${fill}"${cls ? ` class="${cls}"` : ''}/>`

// A stepped pixel pine: rows of blocks narrowing toward the tip.
const pine = (cx: number, base: number, rows: number, color: string) => {
  let out = rect(cx - 2, base - 8, 4, 8, '#2a1d12')
  for (let i = 0; i < rows; i++) {
    const w = (rows - i) * 8
    out += rect(cx - w / 2, base - 8 - (i + 1) * 8, w, 8, color)
  }
  return out
}

// Blocky hills: a column per 8 units, height from a gentle wave.
const hill = (y: number, amp: number, phase: number, color: string) => {
  let out = ''
  for (let x = 0; x < 400; x += 8) {
    const h = Math.round((Math.sin(x / 40 + phase) * amp + amp) / 4) * 4
    out += rect(x, y - h, 8, 240 - y + h, color)
  }
  return out
}

const STARS = [[30, 18], [70, 40], [120, 14], [160, 34], [210, 22], [250, 46], [290, 12], [40, 64], [330, 58], [190, 60]]
  .map(([x, y], i) => rect(x, y, 2, 2, '#cfe8d4', `tw d${i % 4}`))
  .join('')

const MOON = [
  [4, 0, 8], [2, 2, 12], [0, 4, 8], [0, 6, 6], [0, 8, 6], [0, 10, 8], [2, 12, 12], [4, 14, 8],
].map(([x, y, w]) => rect(340 + x, 24 + y, w, 2, '#e6f0b8')).join('')

const FLIES = [[60, 190], [110, 176], [300, 184], [350, 170], [24, 160], [380, 196]]
  .map(([x, y], i) => rect(x, y, 2, 2, '#d8f56a', `fly f${i % 3}`))
  .join('')

const SCENE = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 240" preserveAspectRatio="xMidYMid slice" shape-rendering="crispEdges">
<style>
.tw { opacity: 0.8; animation: tw 6s ease-in-out infinite; }
.d1 { animation-delay: -1.5s; } .d2 { animation-delay: -3s; } .d3 { animation-delay: -4.5s; }
@keyframes tw { 50% { opacity: 0.25; } }
.fly { opacity: 0.7; animation: fly 9s ease-in-out infinite; }
.f1 { animation-delay: -3s; } .f2 { animation-delay: -6s; }
@keyframes fly { 25% { transform: translate(6px, -8px); opacity: 1; } 50% { transform: translate(12px, -2px); opacity: 0.3; } 75% { transform: translate(4px, 6px); opacity: 0.9; } }
</style>
<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#06120c"/><stop offset="1" stop-color="#123222"/></linearGradient></defs>
<rect width="400" height="240" fill="url(#sky)"/>
${STARS}${MOON}
${hill(190, 14, 0, '#163a26')}
${hill(212, 10, 2, '#1d4a30')}
${pine(24, 200, 6, '#24603a')}${pine(56, 214, 4, '#2c7044')}${pine(376, 204, 6, '#24603a')}${pine(344, 216, 4, '#2c7044')}
${hill(232, 6, 4, '#0f2a1b')}
${FLIES}
</svg>`

const LOOK: ThemeSetArgs = {
  colors: theme,
  backdrop: { scene: 'grove', glass: { blur: 18, tint: '#0c1a12', opacity: 0.55 } },
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const unpainted = problems.find(line => line.startsWith("Desktop won't paint"))
    if (unpainted !== undefined) $.ui.toast(unpainted)
    const set = await $.theme.set(LOOK)
    if (!set.isDrawn) $.ui.status(set.reason)
    return next(e)
  })

  on('ui.render', { component: 'Backdrop' }, ($, e, next) => {
    if (e.surface !== 'desktop' && e.surface !== 'mobile') return next(e)
    const { Svg } = $.ui.resolve(e)
    return <Svg source={SCENE} alt="A pixel-art pine forest at night with a pale moon and fireflies" isInteractive />
  })
}
