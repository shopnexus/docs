// ============================================================
//  tokens.typ — font, bảng màu và helper sơ đồ (nguồn duy nhất)
//  Dùng chung cho cả 3 loại báo cáo: tuần, định kỳ, cuối.
// ============================================================
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import fletcher.shapes: diamond, pill, circle, hexagon, cylinder

// ---- Font -------------------------------------------------
#let font-body = "TeX Gyre Termes"
#let font-head = "TeX Gyre Heros"
#let font-mono = "DejaVu Sans Mono"
// Quyển nộp trường phải dùng Times New Roman (QĐ 923/QĐ-HV).
// SVN-Times New Roman đi kèm trong common/fonts/ nên không cần phông dự
// phòng; ghi thêm một phông máy không có thì Typst cảnh báo khi biên dịch.
#let font-quyen = "SVN-Times New Roman"

// ---- Bảng màu (đơn sắc học thuật) -------------------------
// Tên gọi giữ theo màu gốc để thân báo cáo không phải sửa;
// tất cả đều ánh xạ về thang xám.
#let ink      = rgb("#1A1A1A")
#let blue     = rgb("#1A1A1A")   // nhấn mạnh   -> gần đen
#let blue-l   = rgb("#FFFFFF")   // nền process -> trắng
#let blue-s   = rgb("#4D4D4D")   // viền        -> xám
#let teal     = rgb("#4D4D4D")
#let teal-l   = rgb("#FFFFFF")   // nền terminal -> trắng (sơ đồ không tô nền)
#let amber    = rgb("#4D4D4D")
#let amber-l  = rgb("#FFFFFF")   // nền decision -> trắng
#let green    = rgb("#4D4D4D")
#let green-l  = rgb("#FFFFFF")
#let red      = rgb("#4D4D4D")
#let red-l    = rgb("#FFFFFF")
#let muted    = rgb("#666666")
#let hairline = rgb("#C9C9C9")
#let soft     = rgb("#FFFFFF")
#let headfill = rgb("#ECECEC")
#let navy     = rgb("#0B2E63")   // chỉ dùng cho bìa màu

// ---- Node sơ đồ (fletcher) --------------------------------
#let nt(p, b, ..a)    = node(p, b, shape: pill, fill: teal-l, stroke: 1pt + teal, ..a)
#let np(p, b, ..a)    = node(p, b, fill: blue-l, stroke: 1pt + blue-s, ..a)
#let nd(p, b, ..a)    = node(p, b, shape: diamond, fill: amber-l, stroke: 1pt + amber, ..a)
#let ng(p, b, ..a)    = node(p, b, fill: green-l, stroke: 1pt + green, ..a)
#let nr(p, b, ..a)    = node(p, b, fill: white,
                             stroke: (paint: ink, thickness: 0.9pt, dash: "dashed"), ..a)
// Thành phần chính: cùng kiểu với np, không viền kép, không in đậm.
#let ncore(p, b, ..a) = node(p, b, fill: white, stroke: 1pt + blue-s, ..a)
#let nact(p, b, ..a)  = node(p, text(size: 8pt, b), shape: circle,
                             fill: teal-l, stroke: 1pt + teal, ..a)

// ---- Bộ ký hiệu chung ------------------------------------
// Mọi nút nền trắng, viền đơn; hình dạng mang nghĩa (theo UML):
//   np        thành phần của hệ thống (chữ nhật góc nhỏ)
//   nr        hệ thống bên ngoài (viền nét đứt)
//   nstore    kho dữ liệu (hình trụ)
//   naction   hành động trong lược đồ hoạt động (chữ nhật bo tròn)
//   nt        trạng thái trong lược đồ trạng thái (bo tròn hai đầu)
//   nd        rẽ nhánh (hình thoi); nstart, nend: điểm bắt đầu, kết thúc
#let nstore(p, b, ..a)  = node(p, b, shape: cylinder, fill: white, stroke: 1pt + blue-s, ..a)
#let naction(p, b, ..a) = node(p, b, fill: white, stroke: 1pt + blue-s, corner-radius: 9pt, ..a)
#let nstart(p, ..a) = node(p, none, shape: circle, fill: ink, stroke: none,
                           width: 9pt, height: 9pt, inset: 0pt, ..a)
#let nend(p, ..a) = node(p, std.circle(radius: 3pt, fill: ink, stroke: none), shape: circle,
                         fill: white, stroke: 1pt + ink, width: 11pt, height: 11pt, inset: 0pt, ..a)

// Nhãn cỡ nhỏ trên cạnh sơ đồ. Đặt ở đây thay vì trong một chương vì cả sơ đồ
// lớp, sơ đồ kiến trúc và sơ đồ phụ thuộc đều cần đúng một cỡ chữ nhãn.
#let rel(t) = text(size: 6.6pt, t)

// ---- Băng tầng cho sơ đồ kiến trúc luận lý ------------------
// Một tầng là MỘT nút fletcher rộng cố định, bên trong xếp các con nêm thành
// lưới. Làm vậy thay vì mỗi thành phần một nút để các tầng thẳng hàng tuyệt
// đối, không tầng nào tự co giãn theo số thành phần của nó.
#let chip(b) = box(
  fill: white, stroke: 0.7pt + blue-s, radius: 3pt,
  inset: (x: 5pt, y: 3.5pt), text(size: 7.6pt, b),
)
#let band(p, ten, chips, cot: auto, ghi: none, rong: 140mm, nen: soft, ..a) = node(
  p,
  stack(
    spacing: 5.5pt,
    text(size: 9.5pt, weight: 700, ten),
    grid(
      columns: if cot == auto { chips.len() } else { cot },
      column-gutter: 5pt, row-gutter: 4pt,
      ..chips.map(chip),
    ),
    ..if ghi == none { () } else {
      (text(size: 7.2pt, fill: muted, ghi),)
    },
  ),
  width: rong, fill: nen, stroke: 1pt + ink, corner-radius: 5pt, inset: 8pt, ..a,
)

// Co/giãn nội dung cho vừa bề ngang (chống tràn, tránh thừa lề)
#let fitw(body) = layout(sz => {
  let m = measure(body)
  let s = if m.width > 0pt { calc.min(sz.width / m.width, 1.28) } else { 1.0 }
  box(scale(x: s * 100%, y: s * 100%, reflow: true, body))
})

// Sơ đồ fletcher -> figure kind: image để vào "Danh mục các hình"
#let fig(cap, ..diag) = figure(
  block(
    width: 100%, radius: 8pt, fill: soft, stroke: 1pt + hairline, inset: 7pt,
    align(center, fitw({
      set text(size: 10.5pt)
      diagram(
        node-stroke: 1pt, node-corner-radius: 4pt, node-inset: 8pt,
        edge-stroke: 1.1pt + muted, mark-scale: 80%,
        ..diag,
      )
    })),
  ),
  caption: cap,
  kind: image,
)

// ---- Sơ đồ xoay ngang, chiếm trọn một trang ---------------
  // Cạnh dài của trang thành BỀ NGANG của sơ đồ.
  // goc: 90deg xoay theo chiều kim đồng hồ; -90deg lật chiều đọc.
  #let fig-xoay(cap, goc: 90deg, chua: 10mm, co: 13pt, ..diag) = page(margin: 16mm, layout(sz => {
    let ngang = sz.height - chua   // bề ngang sơ đồ, nằm theo chiều dọc trang
    let cao   = sz.width  - chua   // bề cao sơ đồ, nằm theo chiều ngang trang
    let vien  = 16pt               // inset 7pt × 2 + viền

    // (1) Đo sơ đồ ở kích thước TỰ NHIÊN. Không bọc trong block có width:
    //     block width cố định làm `measure` trả về đúng width đó và che mất
    //     phần nội dung tràn ra ngoài — chính là lỗi tràn dọc sau khi xoay.
    let than = {
      set text(size: co)      // thay cho 10.5pt
      diagram(
        node-stroke: 1pt, node-corner-radius: 4pt, node-inset: 8pt,
        edge-stroke: 1.1pt + muted, mark-scale: 80%,
        ..diag,
      )
    }
    let m1 = measure(than)
    let s1 = calc.min((ngang - vien) / m1.width, (cao - vien) / m1.height, 1.28)

    // (2) Lắp thành figure bề ngang cố định rồi đo lại: nội dung đã nằm gọn
    //     trong khối nên số đo trung thực, tính cả chú thích hình.
    let hinh = figure(
      block(width: ngang, radius: 8pt, fill: soft, stroke: 1pt + hairline, inset: 7pt,
        align(center, box(scale(x: s1 * 100%, y: s1 * 100%, reflow: true, than)))),
      caption: cap, kind: image,
    )
    let khung = box(width: ngang, hinh)
    let s2 = calc.min(cao / measure(khung).height, 1.0)

    block(width: 100%, height: ngang * s2, spacing: 0pt,
      place(center + horizon, rotate(goc, reflow: false,
        box(scale(x: s2 * 100%, y: s2 * 100%, reflow: true, khung)))))
  }))

// Thực thể ERD (hình chữ nhật): #nent((0,0), <e-order>, [ORDER])
// `weak: true` vẽ viền đôi cho thực thể yếu.
#let nent(p, nm, title, weak: false, ..a) = node(p, text(size: 8.5pt, title),
                               fill: white, stroke: 1pt + blue-s, name: nm, corner-radius: 0pt,
                               extrude: if weak { (-2.5, 0) } else { (0,) }, ..a)

// ---- ERD theo ký hiệu Chen ------------------------------------
// Thực thể là nent, quan hệ là hình thoi ghi động từ (nrel), thuộc tính là
// elip (nattr): khóa chính gạch chân, khóa riêng phần của thực thể yếu gạch
// đứt, thuộc tính đa trị viền đôi. Bản số (min,max) ghi ở đầu cạnh sát thực
// thể: erd(<thực thể>, <quan hệ>, "0,N"). Nét đứt là liên kết logic, không
// có khóa ngoại.
#let nrel(p, nm, label, weak: false, ..a) = node(p, align(center, text(size: 7.2pt, label)),
  shape: diamond, fill: white, stroke: 0.9pt + blue-s, inset: 0pt, name: nm,
  width: 19mm, height: 9.5mm,
  extrude: if weak { (-2.5, 0) } else { (0,) }, ..a)
#let nattr(p, label, key: false, partial: false, multi: false, ..a) = node(p,
  box(inset: (x: 3.2pt, y: 1.6pt), text(size: 7pt,
    if key { underline(offset: 1.6pt, label) }
    else if partial { underline(offset: 1.6pt, stroke: (thickness: 0.5pt, dash: "dashed"), label) }
    else { label })),
  shape: fletcher.shapes.ellipse, fill: white, stroke: 0.7pt + blue-s, inset: 2pt,
  extrude: if multi { (-2, 0) } else { (0,) }, ..a)
#let card(t) = text(size: 6.8pt, "(" + t + ")")
#let erd(ent, rel, c, pos: 0% + 13pt, side: left, logic: false, ..a) = edge(ent, rel, "-",
  stroke: (paint: ink, thickness: 0.7pt, dash: if logic { "dashed" } else { none }),
  label: card(c), label-pos: pos, label-side: side, label-sep: 2pt, label-fill: false, ..a)
// Cạnh thực thể – thuộc tính, nét mảnh, không nhãn.
#let eattr(a, b, ..x) = edge(a, b, "-", stroke: 0.5pt + muted, ..x)
// Các thuộc tính quanh một thực thể hay quan hệ, mỗi thuộc tính là
// (góc, khoảng cách, tên) hoặc (góc, khoảng cách, tên, (key: true, …)).
// Góc 0deg ở bên phải, tăng ngược chiều kim đồng hồ.
#let attrs(owner, ..items) = {
  let out = ()
  for (i, it) in items.pos().enumerate() {
    let opts = if it.len() > 3 { it.at(3) } else { (:) }
    let nm = label(str(owner) + "-a" + str(i))
    out.push(nattr((rel: (it.at(0), it.at(1)), to: owner), it.at(2), name: nm, ..opts))
    out.push(eattr(owner, nm))
  }
  out
}
// Quan hệ đệ quy: hai cạnh cong từ cùng một thực thể, mỗi cạnh một vai.
#let erd2(ent, rel, c1, c2, bend: 25deg, pos: 0% + 22pt) = (
  erd(ent, rel, c1, bend: bend, pos: pos),
  erd(ent, rel, c2, bend: -bend, side: right, pos: pos),
)

// ---- Vùng ngữ cảnh cho BẢN ĐỒ NGỮ CẢNH GIỚI HẠN ----------
// Mỗi vùng là một ngữ cảnh giới hạn: ngăn trên ghi tên ngữ cảnh, ngăn dưới liệt kê
// các aggregate mà nó làm chủ. Aggregate là cụm dữ liệu phải nhất quán với nhau trong
// cùng một giao dịch, nên ranh giới aggregate cũng chính là ranh giới nhất quán mạnh.
#let nvung(p, nm, ten, ..agg) = node(
  p,
  align(left, stack(
    dir: ttb, spacing: 3.4pt,
    text(weight: 700, size: 8.2pt, ten),
    line(length: 100%, stroke: 0.5pt + hairline),
    ..agg.pos().map(a => text(size: 7pt, a)),
  )),
  shape: rect, fill: blue-l, stroke: (paint: ink, thickness: 1pt, dash: "dashed"),
  inset: 6pt, corner-radius: 4pt, name: nm,
)

// ---- Ô bảng cho SƠ ĐỒ CƠ SỞ DỮ LIỆU (database diagram) ----
// Khác `nent` của sơ đồ ERD: ô hình chữ nhật chia 2 ngăn, ngăn trên là tên bảng,
// ngăn dưới liệt kê khoá chính, khoá ngoại kèm hành vi tham chiếu và ràng buộc duy
// nhất. Đây là thứ phân biệt sơ đồ cơ sở dữ liệu với sơ đồ thực thể quan hệ: ERD nói
// hệ thống có những khái niệm gì, còn sơ đồ này nói chúng được lưu ra sao.
#let nbang(p, nm, ten, ..dong) = node(
  p,
  align(left, stack(
    dir: ttb, spacing: 3.2pt,
    text(weight: 700, size: 7.6pt, raw(ten)),
    line(length: 100%, stroke: 0.5pt + hairline),
    ..dong.pos().map(d => text(size: 6.4pt, d)),
  )),
  shape: rect, fill: white, stroke: 0.9pt + blue-s, inset: 4.5pt, name: nm,
)

// ---- Sơ đồ trình tự (sequence diagram) --------------------
// Đường sinh (lifeline) dạng nét đứt cho n đối tượng đặt ở hàng y = 0
#let lifelines(n, y0: 0.4, y1: 10) = range(n).map(i =>
  edge((i, y0), (i, y1), stroke: (paint: hairline, dash: "dashed")))
// UML: lời gọi là nét liền đầu tam giác đặc, trả về là nét đứt đầu mở,
// việc một đối tượng tự làm là thông điệp tự gọi vòng về chính đường sinh.
#let _mlbl(l) = box(fill: white, inset: (x: 2pt, y: 1pt), text(size: 8pt, l))
#let msg(a, b, y, lbl) = edge((a, y), (b, y), "-|>", _mlbl(lbl))
#let rmsg(a, b, y, lbl) = edge((a, y), (b, y), "->", stroke: (dash: "dashed"), _mlbl(lbl))
#let selfmsg(a, y, lbl) = edge((a, y - 0.22), (a + 0.16, y - 0.22), (a + 0.16, y + 0.22), (a, y + 0.22),
  "-|>", align(left, text(size: 8pt, lbl)), label-pos: 0.5, label-side: left,
  label-anchor: "west", label-sep: 3pt, label-fill: false)
// Cũ, chỉ các báo cáo định kỳ còn dùng; báo cáo cuối dùng selfmsg.
#let step(a, y, lbl) = ng((a, y), text(size: 7pt, lbl))
#let durable(a, y, lbl) = nt((a, y), text(size: 7pt, lbl))

// Sơ đồ trình tự vẽ bằng chronos (ký hiệu UML như PlantUML). Khung alt/opt/loop: nền rất nhạt, viền xám mảnh; đường sinh và thanh kích hoạt
// xám để mũi tên thông điệp là nét đậm nhất. Nhãn điều kiện (seq-if) có nền riêng
// để thanh kích hoạt không cắt chữ.
#import "@preview/chronos:0.3.0"
#import "@preview/cetz:0.4.2" as seq-cetz
#let seq-head = luma(240)
#let seq-bg = luma(247)
#let seq-bar = (fill: luma(232), stroke: luma(120) + 0.6pt)
#let seq-par(name, title, sub: none) = chronos._par(
  name, color: seq-head,
  display-name: if sub == none { title } else { [#title \ #text(size: 7.5pt)[#sub]] },
  line-stroke: (dash: "dashed", paint: luma(165), thickness: 0.5pt),
)
#let seq-if(it) = box(fill: seq-bg, inset: (x: 1.5pt, y: 0.5pt), it)
#let seqfig(cap, body) = figure(
  block(width: 100%, radius: 8pt, fill: soft, stroke: 1pt + hairline, inset: 7pt, {
    set text(size: 9pt)
    let style = seq-cetz.draw.set-style(
      rect: (fill: luma(0).transparentize(97%), stroke: luma(140) + 0.6pt),
      line: (stroke: luma(140) + 0.6pt),
    )
    chronos.diagram(width: 100%, (..style,) + body)
  }),
  caption: cap,
  kind: image,
)

// ---- Khung tổ hợp (combined fragment) của sơ đồ trình tự ---
// UML dùng khung này để thể hiện nhánh có điều kiện: `alt` cho hai nhánh loại trừ
// nhau, `opt` cho nhánh có thể không chạy, `loop` cho vòng lặp. Nhãn loại khung nằm
// ở góc trên bên trái, điều kiện của mỗi nhánh đặt trong ngoặc vuông.
//   khung  bao quanh vùng từ đường sinh a tới b, giữa hai mốc y1 và y2
//   dkien  ghi điều kiện của một nhánh, đặt ngay dưới mép trên hoặc dưới vạch ngăn
//   ngan   vạch nét đứt ngăn hai nhánh của khung alt
#let khung(loai, a, b, y1, y2) = (
  node(enclose: ((a, y1), (b, y2)), inset: 13pt, stroke: 0.7pt + muted,
       fill: none, corner-radius: 0pt),
  node((a, y1), box(fill: white, inset: (x: 3pt, y: 1pt),
       text(size: 8pt, weight: 700, loai)), stroke: none, fill: none),
)
#let dkien(a, y, dk) = node((a, y), box(fill: white, inset: (x: 2.5pt, y: 1pt),
  text(size: 8pt, style: "normal")[\[#dk\]]), stroke: none, fill: none)
#let ngan(a, b, y) = edge((a, y), (b, y), "-",
  stroke: (paint: muted, dash: "dashed", thickness: 0.6pt))

// ---- Bảng đặc tả ca sử dụng (fully dressed, UML) ----------
// Dùng: #ucspec("UC-DEAL-03", "Yêu cầu giao COD", [Tác nhân chính], [User], ...)
#let ucspec(ma, ten, ..rows) = {
  let r = rows.pos()
  let cells = ()
  for i in range(0, r.len(), step: 2) {
    cells.push(strong(r.at(i)))
    cells.push(r.at(i + 1))
  }
  figure(
    kind: table,
    caption: [Đặc tả ca sử dụng #ma: #ten],
    table(
      columns: (0.34fr, 1fr),
      align: (left + top, left + top),
      fill: (x, y) => if y == 0 { headfill } else if x == 0 { rgb("#F7F7F7") } else { white },
      table.header([Mã ca sử dụng], [#ma: #ten]),
      ..cells,
    ),
  )
}

// ---- Bảng đặc tả ca kiểm thử (test case, fully dressed) ---
// Cùng khuôn với ucspec: chương kiểm thử có nhiều ca đặc tả đầy đủ nên bảng
// phải giống nhau tuyệt đối, không để mỗi ca một bề rộng cột.
#let tcspec(ma, ten, ..rows) = {
  let r = rows.pos()
  let cells = ()
  for i in range(0, r.len(), step: 2) {
    cells.push(strong(r.at(i)))
    cells.push(r.at(i + 1))
  }
  figure(
    kind: table,
    caption: [Đặc tả ca kiểm thử #ma: #ten],
    table(
      columns: (0.3fr, 1fr),
      align: (left + top, left + top),
      fill: (x, y) => if y == 0 { headfill } else if x == 0 { rgb("#F7F7F7") } else { white },
      table.header([Mã ca kiểm thử], [#ma: #ten]),
      ..cells,
    ),
  )
}

// Khối ghi chú: viền mảnh
#let note(body) = block(
  width: 100%, inset: (x: 11pt, y: 8pt), radius: 0pt,
  fill: rgb("#F6F6F6"), stroke: 0.5pt + rgb("#9A9A9A"),
)[#text(size: 10pt, body)]

// Khung wireframe
#let wireframe(title, width: 100%, body) = block(
  width: width, stroke: 1.2pt + ink, inset: 10pt, radius: 4pt, fill: white,
  {
    set text(size: 9.5pt)   // giữ bố cục compact, không lệ thuộc cỡ chữ thân
    stack(spacing: 8pt,
      align(center, text(weight: 700, size: 10pt, title)),
      line(length: 100%, stroke: 0.5pt + hairline),
      body,
    )
  },
)

// Tiêu đề mục lớn không đánh số (front/back matter)
#let sechead(title, outlined: true) = heading(level: 1, numbering: none, outlined: outlined)[#title]

// Ảnh trong common/assets: dùng chung đường dẫn, khỏi phải nhớ ../..
// Truyền đường dẫn tương đối tính từ thư mục assets, KÈM phần mở rộng.
#let assets(name, ..a) = image("assets/" + name, ..a)

// Dãy ảnh chụp màn hình di động. Ảnh gốc 386×813 điểm ảnh, tức rất hẹp và rất
// cao, nên một ảnh đứng riêng giữa trang A4 chỉ dùng được một phần tư bề ngang.
// Xếp chúng thành một dãy ngang, cùng chiều cao, mỗi ảnh mang một nhãn con.
#let anh-mobile(cap, tep, nhan: (), cao: 11.4cm) = figure(
  align(center, stack(
    dir: ltr, spacing: 7mm,
    ..tep.enumerate().map(((i, t)) => stack(
      spacing: 4pt,
      image("assets/mobile/" + t, height: cao),
      text(size: 8pt, fill: muted, {
        "(" + str.from-unicode(97 + i) + ")"
        if i < nhan.len() { " " + nhan.at(i) }
      }),
    )),
  )),
  caption: cap,
  kind: image,
)


// Chỗ chờ ảnh chụp màn hình sản phẩm đã chạy. Vẫn là một figure kind: image nên nó
// chiếm đúng vị trí và số hiệu hình thật, chỉ còn việc thay nội dung khối khi có ảnh.
// huong-dan mô tả cần chụp màn hình nào, ở trạng thái nào, để người chụp không phải đoán.
#let anh-cho(cap, huong-dan, cao: 5.4cm) = figure(
  block(
    width: 100%, height: cao, radius: 8pt, fill: rgb("#F2F2F2"),
    stroke: (paint: muted, thickness: 1pt, dash: "dashed"), inset: 12pt,
    align(center + horizon, {
      set text(size: 10pt, fill: rgb("#444444"))
      stack(
        spacing: 7pt,
        text(weight: 700, size: 10.5pt, [CHỖ CHỜ ẢNH CHỤP MÀN HÌNH]),
        huong-dan,
      )
    }),
  ),
  caption: cap,
  kind: image,
)

 // khung nhóm lược đồ + nhãn nhóm
  #let ngroup(members) = node(
    enclose: members, fill: none, inset: 9pt, corner-radius: 3pt,
    stroke: (paint: luma(65%), thickness: 0.6pt, dash: "dashed"),
    snap: false, layer: -1,
  )
  #let gtitle(pos, body) = node(pos, text(size: 8pt, fill: luma(45%), body), stroke: none, snap: false)
  #let wlabel = e => box(e.label, inset: .25em, radius: .2em, fill: white)
