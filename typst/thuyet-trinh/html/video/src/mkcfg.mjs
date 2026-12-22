// mkcfg.mjs <state> <raw> <out> > cfg.json: Demo 1's compose config with the pair's names.
import fs from 'node:fs';
const [stf, raw, out] = process.argv.slice(2); const st = JSON.parse(fs.readFileSync(stf));
console.log(JSON.stringify({ raw, out, layout: 'dual', labels: { buyer: ['Người mua', st.buyer.name], seller: ['Người bán', st.seller.name] },
  demo: 'Demo 1 · Luồng giao dịch COD', title: ['Demo 1', 'Luồng giao dịch COD'],
  steps: ['Người mua trả giá, chọn nơi giao COD', 'Người bán đồng ý, giá thành đơn COD', 'Người bán tạo vận đơn GHN', 'Hãng báo đã giao, người mua xác nhận', 'Hai bên đánh giá nhau'],
  footnote: 'Quay trên môi trường dev, tài khoản thử nghiệm' }));
