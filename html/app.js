// The driver's panel: lights, siren, tone and air horn. No focus is taken, so push-to-talk is not affected.
const panel = document.getElementById('panel')

function h(tag, props, ...kids) {
  const el = document.createElement(tag)
  for (const [k, v] of Object.entries(props || {})) {
    if (k === 'class') el.className = v
    else if (k === 'text') el.textContent = v
    else el.setAttribute(k, v)
  }
  for (const kid of kids) if (kid) el.append(kid)
  return el
}

window.addEventListener('message', ({ data }) => {
  if (!data || typeof data.visible !== 'boolean') return
  panel.hidden = !data.visible
  if (!data.visible) return
  panel.className = ['bottom', 'top', 'left', 'right'].includes(data.position) ? data.position : 'bottom'
  panel.replaceChildren(...data.parts.map(p => h('div', { class: p.on ? 'part on' : 'part' },
    h('span', {}, p.label, p.key && h('kbd', { text: p.key })), h('b', { text: p.value }))))
})
fetch(`https://${GetParentResourceName()}/ready`, { method: 'POST', body: '{}' }).catch(() => {})
