// Stages: titled blocks filling the width, joined by block arrows and wrapping into rows
// like a snake.  Import with:  #import "stages.typ": stages
//
//   #stages(([Collect], ([Clean], [Missing values, outliers]), ([Analyse], [Statistics], red)))
#import "common.typ": _card, _fluid, _items, _lens, _on, _pair, _tallest, _theme, _txt

#let stages(
  items,
  columns: 3,
  item-height: 4em,
  gap: 2em,
  inset: 0.7em,
  text-size: 1em,
  width: auto,
  theme: (:),
  ..style,
) = layout(area => {
  let t = _theme("stages", theme, style)
  let items = _items("stages", items, t.palette, fields: ("title",), optional: ("body",))
  let (h, inset, size, em) = _lens("stages", item-height: item-height, inset: inset, text-size: text-size,
    em: 1em).values()
  let (gx, gy) = _pair("stages", "gap", gap)
  if not (type(columns) == int and columns > 0) { assert(false, message: "stages: `columns` must be a positive integer, got " + repr(columns)) }
  let n = items.len()
  let k = calc.min(n, columns)
  let total = _fluid("stages", width, area)
  let w = (total - (k - 1) * gx) / k
  let labels = items.map(it => {
    let ink = _on(t, it.fill)
    if it.body == none { _txt(it.title, ink, size) } else {
      stack(spacing: 0.5 * em, _txt(it.title, ink, size), _txt(it.body, ink, size * t.small, weight: auto))
    }
  })
  let h = calc.max(h, _tallest(labels, w - 2 * inset) + 2 * inset)
  let rows = calc.quo(n - 1, k) + 1
  // top-left corner of block i; odd rows run right to left
  let corner(i) = {
    let (row, col) = (calc.quo(i, k), calc.rem(i, k))
    ((if calc.odd(row) { k - 1 - col } else { col }) * (w + gx), row * (h + gy))
  }
  // a block arrow centred on (x, y), pointing along the unit vector (ux, uy), filling `gap`
  // and no thicker than half the side `side` it leaves from
  let arrow(x, y, ux, uy, gap, side) = {
    let (len, thick) = (gap * 0.7, calc.min(gap * 0.95, side * 0.5))
    let (shaft, head) = (thick * 0.5, len * 0.5)
    let at((along, across)) = (x + ux * along - uy * across, y + uy * along + ux * across)
    place(top + left, polygon(fill: t.accent, ..(
      (-len / 2, -shaft / 2), (len / 2 - head, -shaft / 2), (len / 2 - head, -thick / 2), (len / 2, 0pt),
      (len / 2 - head, thick / 2), (len / 2 - head, shaft / 2), (-len / 2, shaft / 2),
    ).map(at)))
  }
  box(width: total, height: rows * (h + gy) - gy, {
    for i in range(n - 1) {
      let (ax, ay) = corner(i)
      let (bx, by) = corner(i + 1)
      if ay == by {
        let dir = if bx > ax { 1 } else { -1 }
        arrow((ax + bx + w) / 2, ay + h / 2, dir, 0, gx, h)
      } else {
        arrow(ax + w / 2, ay + h + gy / 2, 0, 1, gy, w)
      }
    }
    for (i, it) in items.enumerate() {
      let (x, y) = corner(i)
      place(top + left, dx: x, dy: y, _card(t, width: w, height: h, fill: it.fill, radius: t.corner-radius,
        inset: inset, align(if it.body == none { center + horizon } else { left + top }, labels.at(i))))
    }
  })
})
