// The driver's panel (no focus is taken for it), and the brightness page for staff.
const panel = document.getElementById('panel')

function h(tag, props, ...kids) {
  const el = document.createElement(tag)
  for (const [k, v] of Object.entries(props || {})) {
    if (k === 'class') el.className = v
    else if (k === 'text') el.textContent = v
    else if (k.startsWith('on')) el.addEventListener(k.slice(2), v)
    else el.setAttribute(k, v)
  }
  for (const kid of kids) if (kid) el.append(kid)
  return el
}

window.addEventListener('message', ({ data }) => {
  if (data?.kind === 'bright') return brightness(data)
  if (!data || typeof data.visible !== 'boolean') return
  panel.hidden = !data.visible
  if (!data.visible) return
  panel.className = ['bottom', 'top', 'left', 'right'].includes(data.position) ? data.position : 'bottom'
  panel.replaceChildren(...data.parts.map(p => h('div', { class: p.on ? 'part on' : 'part' },
    h('span', {}, p.label, p.key && h('kbd', { text: p.key })), h('b', { text: p.value }))))
})
// ---- the brightness page
const page = document.getElementById('bright')
const post = (name, body = {}) => fetch(`https://${GetParentResourceName()}/${name}`, { method: 'POST', body: JSON.stringify(body) }).catch(() => {})

function brightness(d) {
  page.hidden = !d.visible
  if (!d.visible) return page.replaceChildren()
  const now = { lamps: d.lamps, ground: d.ground }
  const t = key => d.labels['bright_' + key] ?? key
  const sliders = {}
  const slider = (key, min, max, step) => {
    const value = h('output', { text: now[key] + '%' })
    const input = h('input', { type: 'range', id: key, min, max, step, value: now[key], 'aria-describedby': key + '-help' })
    const show = () => { now[key] = Number(input.value); value.textContent = now[key] + '%' }
    input.addEventListener('input', () => { show(); post('brightPreview', now) })
    sliders[key] = v => { input.value = v; show() }
    return h('div', { class: 'row' }, h('div', { class: 'head' }, h('label', { for: key, text: t(key) }), value), input,
      h('p', { id: key + '-help', text: t(key + '_help') }))
  }
  page.replaceChildren(h('section', { role: 'dialog', 'aria-label': t('title') },
    h('h1', { text: t('title') }), slider('lamps', d.min, d.max, 10), slider('ground', 0, 100, 5), h('p', { class: 'note', text: t('note') }),
    h('div', { class: 'buttons' },
      h('button', { class: 'primary', text: t('save'), onclick: () => post('brightSave', now) }),
      h('button', { text: t('default'), onclick: () => { sliders.lamps(d.defaults.lamps); sliders.ground(d.defaults.ground); post('brightPreview', now) } }),
      h('button', { text: t('close'), onclick: () => post('brightClose') }))))
  page.querySelector('input').focus()
}
window.addEventListener('keydown', e => { if (e.key === 'Escape' && !page.hidden) post('brightClose') })
post('ready')
