# Website screenshots for chapter 5

`capture-web-screenshots.mjs` drives Chromium with Playwright. It signs in to a running ShopNexus, walks through each flow and saves the pictures to `docs/typst/common/assets/web/`.

## Run it again

The script finds the Playwright already in `website/node_modules`. To run it without `website/`:

```sh
cd docs/scripts
npm i -D @playwright/test
npx playwright install chromium
```

Pass the sign-in details on the command line, and never write them to a file in the repo:

```sh
cd docs/scripts
SHOPNEXUS_BUYER_EMAIL='...' SHOPNEXUS_BUYER_PASSWORD='...' \
SHOPNEXUS_SELLER_EMAIL='...' SHOPNEXUS_SELLER_PASSWORD='...' \
SHOPNEXUS_ADMIN_USERNAME='...' SHOPNEXUS_ADMIN_PASSWORD='...' \
node capture-web-screenshots.mjs
```

`.env.example` lists every variable. Without `SHOPNEXUS_BASE_URL` the script uses `https://shopnexus.hopto.org`.

| Flag | What it does |
| --- | --- |
| `--list` | prints the steps and their picture files |
| `--only=tim-kiem,thanh-toan` | runs only some steps |
| `--headed` | opens the browser so you can watch |
| `--out=/some/path` | changes where the pictures go |

Run one step to take one picture again:

```sh
SHOPNEXUS_BUYER_EMAIL='...' SHOPNEXUS_BUYER_PASSWORD='...' \
  node capture-web-screenshots.mjs --only=theo-doi-don
```

## Steps and their pictures

| Step key | File | Signed in as |
| --- | --- | --- |
| `trang-chu` | `web-00-trang-chu.png` | buyer |
| `tim-kiem` | `web-01-tim-kiem.png` | buyer |
| `chi-tiet-san-pham` | `web-02-chi-tiet-san-pham.png` | buyer |
| `thuong-luong` | `web-03-thuong-luong.png` | buyer |
| `thanh-toan` | `web-04-thanh-toan.png` | buyer |
| `theo-doi-don` | `web-05-theo-doi-don.png` | buyer |
| `hoan-tien` | `web-06-hoan-tien.png` | seller |
| `hang-doi-phieu` | `web-07-hang-doi-phieu.png` | admin |

## How the pictures are taken

- The viewport is always **1440px** wide; its height follows each page's content.
- `deviceScaleFactor: 2`, so the pictures are 2880px wide.
- Each picture is the viewport (`fullPage: false`), except `web-04-thanh-toan.png`. The checkout is longer than one screen, so it needs the full page to show the carriers, the payment methods and the totals.
- Before each picture the script waits for the network to be idle, for `document.fonts.ready` and for every `<img>` to decode, so no grey placeholder or text icon shows. It also hides the Next.js dev "Issues" badge.

## Data the `thuong-luong` step makes

An offer card exists only while an offer is open. The step looks in the inbox first. When there is no open offer, it sends one from the buyer's account (690.000 ₫ on listing `lst_6kydfg4dp6gxz`) and then takes the picture. The script made that data, so say so in the figure's caption if it matters to the reader.

The `thanh-toan` step makes a draft order on each run: it taps "Mua ngay" and stops before "Đặt hàng". A draft is not an order and takes no payment.

## Fixed IDs

The listing, order and refund IDs are in the `FIXTURES` constant at the top of the script. Change them there when the server's test data changes.

---

# Typst lint

`lint-typst.sh` runs `tinymist lint` on every `.typ` file in `typst/` (except `tmp/` and `out/`), with the same `--root typst` and `--font-path typst/common/fonts` as the build.

```sh
cd docs
./scripts/lint-typst.sh                     # everything
./scripts/lint-typst.sh typst/common/*.typ  # some files
VERBOSE=1 ./scripts/lint-typst.sh           # keep tinymist's own log
```

It exits 0 when clean and 1 when a file has an error. It needs `tinymist` 0.15 or newer, the first with a `lint` command: `sudo pacman -S tinymist` or `cargo install --locked tinymist`.

The lint reads each file on its own, so it finds unknown variables and functions, repeated arguments and bad syntax in single chapters too. It does not replace a build: errors in layout, such as a missing picture or an overflowing page, show only in `typst compile`.
