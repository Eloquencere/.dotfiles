---
name: Costco Warehouse Stock Check
description: Check whether Costco warehouse items are in stock at specific nearby warehouses using the user's Google Keep buy list item numbers and Costco's Customer Service virtual assistant (Warehouse Live Inventory chat). Use when asked to check Costco stock, run the Costco buy list, verify whether Raleigh/Apex/Durham/Garner has an item, or handle items written like "Name (#item-number)" under "Costco - Raleigh (#645), Apex (#1206), Durham (#249)".
---

# Costco Warehouse Stock Check

Use the user's real Brave browser (`brave-personal`, already logged into Costco.com
and Google Keep) and Costco's **Customer Service chat → Warehouse Live Inventory**
tool. This is the non-phone way to get in-warehouse stock; Costco does not offer
email support.

## 1. Read the buy list from Google Keep

Open `https://keep.google.com/#home` in `brave-personal` and open the **House Supplies**
list. The user's costco section looks like:

```
Costco - Raleigh (#645), Apex (#1206), Durham (#249)
  Noga Yogurt (#531860)
  Kirkland signature whey (#1780375)
  Quaker Oats (#446586)
  Roti (#1194573)
  Tortilla (#2099901, #1300504)
```

Rules:
- The parent line `Costco - <City> (#<warehouse-id>), ...` lists the **warehouses to check**.
  Extract warehouse names and IDs. Do not add/remove warehouses unless asked.
  Known local IDs: Garner `1587`, Raleigh `645`, Apex `1206`, Durham `249`.
- **Only check and report items written with an item number**, in the format
  `Name (#number)` or `Name (#number1, #number2)`. These are the items the user is unsure
  about. Multiple comma-separated numbers are separate SKUs — check each.
- **Plain items with no number** (e.g. `Sweet potato chips`, `Roti` written without
  `(#...)`) are known staples the user expects to be there. Do **not** look them up or
  report on them unless the user explicitly asks.
- Ignore non-Costco sections (Walmart, Amazon, Indian store, Future).
- Google Keep's dialog uses nested list items; the dialog's text content is scrollable and
  `[role="dialog"]` may disappear after clicking outside. Either read from the screenshot
  or parse the visible list text and confirm numbers with the user if ambiguous.

Known product-name hints (chat name search works better than bare item-number search):
- `#531860` Noga Dahi Whole Milk Indian Style Yogurt 5 lb — search `Noga` or `Dahi`
- `#2084130` Noga Dahi Yogurt Variety Pack 12 ct — search `Noga` or `Dahi`
- `#1780375` Kirkland Signature Whey Protein, Creamy Chocolate 5.4 lb — search `Kirkland whey` / `whey protein`
- `#446586` Quaker Oats Old Fashioned Rolled Oats 10 lb — search `Quaker Oats`
- `#1194573` Roti Fresh Organic Uncooked Roti-Chapati 36 ct — search `uncooked roti` / `Roti Chapati`
- `#2099901` Tortilla Fresca Organic Avocado Oil Uncooked 36 ct — search `Tortilla Fresca`
- `#1300504` Las Fortunitas Organic 8" Flour Tortillas 38 ct — search `Las Fortunitas Organic Flour Tortillas`

## 2. Open Costco chat and start a session

Tools: `browse` namespace (in code mode via `execute`), browser `brave-personal`.
Open tabs with `group: "costco"` and close that group when done.

1. `navigate` to `https://customerservice.costco.com/`.
2. The chat is in iframe `#chatInlay` (title `Live Chat`). Click its `Chat Us` link
   (it may already be minimized).
3. Fill the pre-chat form inside the iframe. IDs:
   - `launch-form-first-name|input` → `Srirangarajan`
   - `launch-form-last-name|input` → `T M`
   - `launch-form-email|input` → `sriranga.jaguar@gmail.com`
   - `custom-field-memberid|input` → `112052855533`
   - `launch-form-subject|input` → the request, ≤ 240 chars
   Click **Start Chat**.

Reliable setter (React/Apex ignores simple assignment):
```js
((id,val)=>{const d=document.querySelector('#chatInlay').contentDocument;const el=d.getElementById(id);
 const win=el.ownerDocument.defaultView; const proto=el.tagName==='TEXTAREA'?win.HTMLTextAreaElement.prototype:win.HTMLInputElement.prototype;
 Object.getOwnPropertyDescriptor(proto,'value').set.call(el,val);
 el.dispatchEvent(new Event('input',{bubbles:true})); el.dispatchEvent(new Event('change',{bubbles:true})); el.dispatchEvent(new Event('blur',{bubbles:true}));})('id','value')
```

## 3. Drive the Virtual Assistant (be patient, no spamming)

- After starting, the Virtual Assistant posts a Product Availability message with a
  **Warehouse Live Inventory** button. Click it (use the last matching visible button in
  the iframe; old hidden copies remain in DOM).
- Login prompt: click **Login to your Costco.com account**. It may briefly open/close a
  tab; the existing Costco.com session usually signs in and the chat continues. Wait for
  the VA to ask for a city/state.
- Send messages with the iframe textarea:
  selector `iframe[title="Live Chat"] >> frame >> textarea`, clear with Ctrl+A/Backspace,
  type (`delay: 20`), press Enter. Wait 4–5 s and read the tail of the chat before next step.
- Send city/state (e.g. `Raleigh, NC`). VA lists `Shop at <City>` buttons (a 10-warehouse
  filmstrip, duplicate buttons in DOM). Click the matching `Shop at <City>` button via eval
  on the last matching button, since some copies are off-screen.
- Send the product name (preferred) or item number. Reading results:
  - `Here's what I found in stock at <City> for "...":` → product name, price, `In stock at
    <City>` / `Low stock at <City>`, department, `Item #<number>`.
  - `I'm sorry, there are no items at <City> matching your search for '...'` → not in stock
    / not carried (tool hides out-of-stock items).
  - Searching a bare item number sometimes returns no match even when the product is in
    stock. Search by descriptive brand/product name and verify the returned `Item #`.
- Next product: click **Search for another item** (last matching button), then send next name.
- Next warehouse: click **Search at another warehouse** → click `Shop at <City>` for a
  listed city, or **Find a warehouse in another area** → send city/state → click `Shop at
  <City>`.
- If a stray typed reply triggers a dead-end (`Sorry, that choice is no longer available`,
  `Recalls and Product notices`, `oops... trouble`), recover by sending `Warehouse Live
  Inventory` → click `Inventory Availability` → city/state → warehouse.
- Do not type while the VA is waiting on a button choice; click the button instead.

### When chat is temporarily closed
The `#chatInlay` Chat Us panel sometimes shows: "Due to high volume, our live chat
is temporarily closed..." If that happens, don't retry in a loop — tell the user chat
is unavailable and either try again later or use fallbacks (note they are weaker):
Costco app warehouse inventory, calling the warehouse, or Same-Day/Instacart search as a
rough approximation only (Same-Day inventory can differ from in-warehouse stock).

## 4. Report results

- Give a table: warehouses as rows/columns and **only the numbered items** (`Name (#number)`)
  with status (`In stock`, `Low stock`, `Not in stock / no match`) and price if returned.
  Never include unnumbered staple items in the report.
- Include timestamp/date and the warehouses checked.
- Note that Warehouse Live Inventory can lag up to ~30 minutes and hides out-of-stock
  items. “No match” means not currently showing in stock/carried.
- When done, close only the tabs you opened: `tabs` action `close`, group `costco`
  (and `keep` if you opened it with that group).

## Quick JS helpers (inside `execute`)

Read chat tail:
```js
const r=await tools.browse.eval({tab, expression:"(()=>{const d=document.querySelector('#chatInlay').contentDocument; return d.body.innerText.slice(-1200);})()"});
```

Click a button by exact text (last copy = visible/current one):
```js
await tools.browse.eval({tab, expression:"(()=>{const d=document.querySelector('#chatInlay').contentDocument; const bs=[...d.querySelectorAll('button')].filter(b=>b.innerText.trim()==='Search for another item'); if(!bs.length) return 'none'; bs[bs.length-1].click(); return 'clicked';})()"});
```

Send a chat message through the UI (preferred over setting the textarea directly):
```js
const sel='iframe[title="Live Chat"] >> frame >> textarea';
await tools.browse.click({tab, selector:sel});
await tools.browse.press({tab, key:'Control+A'}); await tools.browse.press({tab, key:'Backspace'});
await tools.browse.type({tab, selector:sel, text:msg, delay:20, submit:true});
await tools.browse.wait_for({tab, ms:4500, timeout:9000}); // then read chat tail
```
