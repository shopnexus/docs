// ============================================================
//  req.typ: mã yêu cầu đọc từ registry/requirements.yaml.
//  Bảng ca sử dụng, yêu cầu chức năng, quy tắc nghiệp vụ, yêu cầu phi
//  chức năng và bảng đặc tả ca đều sinh từ file đó. Mã sai làm báo cáo
//  dừng biên dịch. Chương nào dùng thì import thêm:
//    #import "../../common/req.typ": *
// ============================================================
#import "tokens.typ": ucspec, headfill, fig, ink, muted
#import "@preview/fletcher:0.5.8" as fletcher: node, edge

// Chữ trong registry có chỗ giữ như {catalog.MaxOnSale}: giá trị lấy từ
// code của server, `make trace` ghi vào registry/trace.json. Thiếu giá trị
// thì dừng biên dịch, để báo cáo không bao giờ in chỗ giữ.
#let _values = json("/registry/trace.json").at("values", default: (:))
#let _placeholder = regex("\\{([a-z][a-z0-9/]*)\\.([A-Za-z_][\\w.()\\[\\]]*)(?:\\|([\\w%]+))?\\}")
#let _fill(v, lang: "vi") = {
  if type(v) == str {
    v.replace(_placeholder, m => {
      let key = m.text.slice(1, -1)
      let val = _values.at(key, default: none)
      if val == none { panic("{" + key + "} không có giá trị trong registry/trace.json; chạy make trace") }
      val.at(lang)
    })
  } else if type(v) == array {
    v.map(x => _fill(x, lang: lang))
  } else if type(v) == dictionary {
    let out = (:)
    for (k, x) in v { out.insert(k, _fill(x, lang: if k == "en" { "en" } else { lang })) }
    out
  } else { v }
}

#let req = _fill(yaml("/registry/requirements.yaml"))

#let _items = (req.uc + req.fr + req.br + req.nfr + req.adr)
#let _by-id = _items.fold((:), (acc, it) => { acc.insert(it.id, it); acc })

// Một mục theo mã; mã không có trong registry làm dừng biên dịch.
#let req-item(id) = {
  let it = _by-id.at(id, default: none)
  if it == none { panic("mã " + id + " không có trong registry/requirements.yaml") }
  it
}

#let _title(it) = {
  let s = it.at("short", default: it.title)
  s.at("vi", default: it.title.vi)
}

// "UC-DEAL-02 · Trả giá", dùng cho nhãn sơ đồ và văn xuôi.
#let uc(id) = [#id · #_title(req-item(id))]

#let _actor(key) = req.actors.at(key).vi
#let _lower(s) = lower(s.first()) + s.slice(s.first().len())

// Mã không xuống dòng ở dấu gạch ngang; cột mã co theo mã dài nhất.
#let _id(id) = box(id)

// Mục đã bỏ (status: retired) không lên bảng.
#let _live(xs) = xs.filter(x => x.at("status", default: "") != "retired")

#let _band(n, body) = table.cell(colspan: n, fill: rgb("#F7F7F7"))[*#body*]

// Bảng danh mục ca sử dụng, chia theo nhóm.
#let uc-table(caption: [Danh mục ca sử dụng của hệ thống]) = {
  let rows = ()
  let letters = "ABCDEFGHIJ"
  let i = 0
  for (key, name) in req.groups {
    let ucs = req.uc.filter(u => u.id.split("-").at(1) == key and u.at("status", default: "") != "retired")
    if ucs.len() == 0 { continue }
    let band = if key == "SHR" { name.vi } else { letters.at(i) + ". " + name.vi }
    if key != "SHR" { i += 1 }
    rows.push(_band(3, band))
    for u in ucs {
      let who = u.actors.map(_actor).join(", ")
      let note = u.at("actorsNote", default: none)
      if note != none { who += "; " + note }
      rows += (_id(u.id), [#u.title.vi], [#who])
    }
  }
  figure(
    kind: table,
    caption: caption,
    table(
      columns: (auto, 1fr, 4.2cm),
      inset: (x: 6pt, y: 6pt),
      align: (left + horizon, left + horizon, left + horizon),
      table.header([Mã], [Tên ca sử dụng], [Tác nhân chính]),
      ..rows,
    ),
  )
}

// Cột UC liên quan: một khoảng ghi sẵn (ucText) hoặc danh sách mã.
#let _ucs(f) = {
  let span = f.at("ucText", default: none)
  if span != none { span.split(" – ").map(_id).join([ – ]) } else { f.uc.map(_id).join([, ]) }
}

#let fr-table(caption: [Danh mục yêu cầu chức năng]) = figure(
  kind: table,
  caption: caption,
  table(
    columns: (auto, 1fr, 2.4cm, 3.4cm),
    inset: (x: 6pt, y: 3pt),
    align: (left + top, left + top, left + top, left + top),
    table.header([Mã], [Yêu cầu], [Module], [UC liên quan]),
    .._live(req.fr).map(f => (
      _id(f.id), [#f.text.vi], [#f.module],
      _ucs(f),
    )).flatten(),
  ),
)

#let br-table(caption: [Danh mục quy tắc nghiệp vụ]) = figure(
  kind: table,
  caption: caption,
  table(
    columns: (auto, 1fr),
    inset: (x: 6pt, y: 3.2pt),
    align: (left + top, left + top),
    table.header([Mã], [Nội dung]),
    .._live(req.br).map(b => (_id(b.id), [#b.text.vi])).flatten(),
  ),
)

#let nfr-table(caption: [Danh mục yêu cầu phi chức năng]) = figure(
  kind: table,
  caption: caption,
  table(
    columns: (auto, 3.2cm, 1fr),
    inset: (x: 6pt, y: 3pt),
    align: (left + top, left + top, left + top),
    table.header([Mã], [Thuộc tính], [Tiêu chí kiểm chứng]),
    .._live(req.nfr).map(n => (_id(n.id), [#n.attr], [#n.text.vi])).flatten(),
  ),
)

#let _grid(rows) = grid(
  columns: (auto, 1fr), column-gutter: 4pt, row-gutter: 5pt,
  ..rows.flatten(),
)

#let _flows(flows) = _grid(flows.pairs().map(((fid, f)) => {
  let at = f.at("at", default: none)
  let text = if f.text.ends-with(".") { f.text } else { f.text + "." }
  let body = if at != none { [Ở bước #at: #text] } else { [#text] }
  ([#fid.], body)
}))

// Bảng đặc tả một ca sử dụng, sinh từ registry.
#let ucspec-of(id) = {
  let u = req-item(id)
  let who = u.actors.map(_actor).join(" hoặc ")
  let sec = u.at("secondary", default: ())
  if sec.len() > 0 { who += "; tác nhân phụ: " + sec.map(k => _lower(_actor(k))).join(", ") }
  let rows = (
    [Tác nhân chính], [#who.],
    [Tiền điều kiện], [#u.at("pre", default: "Không có.")],
    [Hậu điều kiện], [#u.at("post", default: "")],
    [Luồng chính], _grid(u.main.pairs().map(((n, s)) => ([#n.], [#s]))),
  )
  let alt = u.at("alt", default: (:))
  let exc = u.at("exc", default: (:))
  if alt.len() > 0 { rows += ([Luồng thay thế], _flows(alt)) }
  if exc.len() > 0 { rows += ([Luồng ngoại lệ], _flows(exc)) }
  let rules = u.at("br", default: ())
  let notes = u.at("notes", default: none)
  if rules.len() > 0 or notes != none {
    let parts = ()
    if rules.len() > 0 { parts.push(rules.join(", ")) }
    if notes != none { parts.push(_lower(notes)) }
    let line = parts.join("; ")
    if not line.ends-with(".") { line += "." }
    rows += ([Quy tắc liên quan], [#line])
  }
  ucspec(u.id, u.title.vi, ..rows)
}

// ---- Lược đồ ca sử dụng (UML), sinh từ registry ----------------
// Tác nhân là người đứng bên trái, hệ thống ngoài đứng bên phải.
#let _external = ("carrier", "llm", "sepay")

// Hình người kèm tên. `w: auto` cho ô tên vừa chữ, để đường nối bắt sát hình.
#let _stick(name, w: 24mm, size: 8pt) = stack(
  spacing: 3pt,
  align(center, box(width: 16pt, height: 28pt, {
    let s = 0.8pt + ink
    place(top + center, circle(radius: 4.5pt, stroke: s))
    place(top + left, line(start: (8pt, 9pt), end: (8pt, 19pt), stroke: s))
    place(top + left, line(start: (1pt, 12.5pt), end: (15pt, 12.5pt), stroke: s))
    place(top + left, line(start: (8pt, 19pt), end: (2pt, 28pt), stroke: s))
    place(top + left, line(start: (8pt, 19pt), end: (14pt, 28pt), stroke: s))
  })),
  align(center, if w == auto { text(size: size, name) } else { box(width: w, align(center, text(size: size, name))) }),
)

#let _ucs-of(key) = _live(req.uc).filter(u => u.id.split("-").at(1) == key)

// Đặt tác nhân của một bên theo trung bình hàng các ca nó nối tới,
// rồi đẩy xuống cho không chồng nhau.
#let _place-actors(keys, rows-of, gap) = {
  let ys = keys.map(k => {
    let r = rows-of.at(k)
    (k, r.sum() / r.len())
  }).sorted(key: it => it.at(1))
  let out = ()
  let last = -100
  for (k, y) in ys {
    let y2 = calc.max(y, last + gap)
    out.push((k, y2))
    last = y2
  }
  out
}

#let _actor-node(x, y, key, w: 24mm, size: 8pt) = node((x, y), _stick(_actor(key), w: w, size: size),
  stroke: none, fill: none, inset: 2pt, name: label("act-" + key))

// Một nhóm ca: khung hệ thống, các ca xếp một cột, tác nhân hai bên.
#let uc-diagram(key, caption: auto) = {
  let ucs = _ucs-of(key)
  let rows-of = (:)
  for (i, u) in ucs.enumerate() {
    for a in u.actors {
      if a == "sub" { continue }
      let r = rows-of.at(a, default: ())
      r.push(i)
      rows-of.insert(a, r)
    }
  }
  let humans = rows-of.keys().filter(k => k not in _external)
  let left = humans.slice(0, calc.min(2, humans.len()))
  let right = humans.slice(left.len()) + rows-of.keys().filter(k => k in _external)
  let nodes = ()
  for (i, u) in ucs.enumerate() {
    nodes.push(node((1, i), box(width: 56mm, align(center, text(size: 7.8pt)[*#u.id* · #u.title.vi])),
      shape: fletcher.shapes.ellipse, fill: white, stroke: 0.8pt + ink, inset: 4pt, width: 74mm, height: 13mm, name: label(u.id)))
  }
  nodes.push(node((1, -0.9), text(size: 8.5pt, weight: 700, req.groups.at(key).vi),
    stroke: none, fill: none, name: label("title-" + key)))
  nodes.push(node(enclose: ucs.map(u => label(u.id)) + (label("title-" + key),),
    // Khung hệ thống nét mảnh, không bắt đường nối để đường đi xuyên vào tới ca.
    stroke: 0.6pt + muted, fill: none, inset: 8pt, corner-radius: 0pt, snap: false))
  // Giữ chỗ hai cột tác nhân để mọi lược đồ nhóm cùng bề ngang, cùng cỡ chữ.
  nodes.push(node((0, 0), box(width: 24mm), stroke: none, fill: none))
  nodes.push(node((2, 0), box(width: 24mm), stroke: none, fill: none))
  for (k, y) in _place-actors(left, rows-of, 2.2) { nodes.push(_actor-node(0, y, k)) }
  for (k, y) in _place-actors(right, rows-of, 2.2) { nodes.push(_actor-node(2, y, k)) }
  let edges = ()
  for u in ucs {
    for a in u.actors {
      if a == "sub" { continue }
      // Nối vào đỉnh trái/phải của elip để đường không cắt ngang các ca khác.
      let side = if a in right { "east" } else { "west" }
      edges.push(edge(label("act-" + a), (name: label(u.id), anchor: side), "-", stroke: 0.7pt + ink, snap-to: (auto, none)))
    }
  }
  let cap = if caption == auto [Lược đồ ca sử dụng nhóm #_lower(req.groups.at(key).vi)] else { caption }
  fig(cap, spacing: (22mm, 2mm), ..nodes, ..edges)
}

// Lược đồ tổng quát: tác nhân, quan hệ tổng quát hóa và các nhóm ca.
#let uc-overview(caption: [Lược đồ ca sử dụng tổng quát]) = {
  // Thứ tự nhóm chọn cho ít đường cắt nhau nhất (13 chỗ, thứ tự đăng ký cho 23).
  let pref = ("DSC", "ACC", "DEAL", "MOD", "TRS", "LST")
  let all = req.groups.keys().filter(k => k != "SHR" and _ucs-of(k).len() > 0)
  let keys = pref.filter(k => k in all) + all.filter(k => k not in pref)
  let rows-of = (:)
  for (i, k) in keys.enumerate() {
    for u in _ucs-of(k) {
      for a in u.actors {
        if a == "sub" { continue }
        let r = rows-of.at(a, default: ())
        if i not in r { r.push(i) }
        rows-of.insert(a, r)
      }
    }
  }
  // Nhân viên đứng bên phải cạnh nhóm Vận hành, cùng các tác nhân ngoài hệ thống.
  let staff = ("moderator", "admin")
  let right = (_external + staff).filter(k => k in rows-of)
  let act(x, y, k) = _actor-node(x, y, k, w: auto, size: 9pt)
  let nodes = ()
  for (i, k) in keys.enumerate() {
    let n = _ucs-of(k).len()
    nodes.push(node((3, i), box(width: 40mm, align(center, text(size: 9pt)[*#req.groups.at(k).vi* \ #n ca sử dụng])),
      fill: white, stroke: 0.8pt + ink, corner-radius: 0pt, inset: 5pt, name: label("grp-" + k)))
  }
  // Người dùng đứng giữa Người mua và Người bán, lùi sang trái, để hai mũi
  // tên tổng quát hóa và các đường nối của Người dùng không đè lên nhau.
  let left = ("guest", "buyer", "user", "seller").filter(k => k in rows-of)
  for (j, k) in left.enumerate() {
    nodes.push(act(if k == "user" { 0 } else { 1 }, 0.2 + j * 1.2, k))
  }
  let ext = right.filter(k => k not in staff)
  for (k, y) in _place-actors(ext, rows-of, 1.1) { nodes.push(act(5, y, k)) }
  let st = right.filter(k => k in staff)
  for (j, k) in st.enumerate() {
    let y = rows-of.at(k).sum() / rows-of.at(k).len()
    nodes.push(act(5, y + (j - (st.len() - 1) / 2) * 1.1, k))
  }
  let edges = ()
  for (a, r) in rows-of.pairs() {
    let side = if a in right { "east" } else { "west" }
    for i in r { edges.push(edge(label("act-" + a), (name: label("grp-" + keys.at(i)), anchor: side), "-", stroke: 0.7pt + ink, snap-to: (auto, none))) }
  }
  let gen = (inherit: "solid", fill: white, stroke: 0.7pt + ink, size: 8)
  for k in ("buyer", "seller") {
    if k in rows-of { edges.push(edge(label("act-" + k), label("act-user"), stroke: 0.7pt + ink, marks: (none, gen))) }
  }
  // Cột 2 và 4 để trống, nên khoảng từ tác nhân tới nhóm gấp đôi khoảng cột.
  fig(caption, spacing: (13mm, 5mm), ..nodes, ..edges)
}
