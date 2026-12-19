# 《藍瓶貢使》資料總帳 · The Blue Vase Data Ledger

**由空白到 build 42（2026-10-27）：`template.html` 的每一個資料項，逐項、逐日列出。**

內容包括：遊戲常數、六件禮物、二十七個場景（正文全文與每個選項）、六個路上事件、語氣判讀、對白與聲音、面板、參考資料、地圖，以及之後在 `index.html` 加入的資料。

資料由 `python3 tools/make_data_ledger.py` 直接解析 `template.html` 生成；同一份內容另有 `docs/data-ledger.csv`（表格）與 `docs/data-ledger.html`（網頁）。

## 目錄

| 節 | 內容 | 日期 |
|---|---|---|
| 0 | 由空白到 build 42（時間線） | 2026-10-27 起 |
| 1 | 遊戲常數與初始值 | 2026-10-27 |
| 2 | 禮物六件 | 2026-10-27 |
| 3 | 場景二十七個（全文與選項） | 2026-10-27 |
| 4 | 路上事件（七個版本） | 2026-10-27 |
| 5 | 自由作答：語氣判讀 | 2026-10-27 |
| 6 | 聲音、對白與面板 | 2026-10-27 |
| 7 | 參考資料與內嵌連結 | 2026-10-27 |
| 8 | 地圖 | 2026-10-27 |
| 9 | 之後加入的資料（`index.html`） | 2026-11-03 · 11-25 |

## 0 · 由空白到 build 42（時間線）

| 日期 | 發生什麼 | 資料 |
|---|---|---|
| **2026-10-27** 05:57 | 空白 → `template.html`（build 42）：一切由這一日建立 | 27 場 · 57 個選項 · 4 項數值 · 6 件禮物 · 6 個路上事件 · 5 組語氣詞 · 7 種反應 · 6 條參考 · 11 個面板 |
| 2026-11-03 | `index.html` 首次建置：在原型之上加入 | 2 個新場景（countinghouse、macartneyQuay）· 7 個新選項 · 7 張資料表（秘辛 6、熱點 8、點簿門檻 4、結局帶 4、數值表、語氣詞、在地對白） |
| 2026-11-25 | `index.html` 定稿 | 4,358,489 B · 29 場 · 69 個選項 |

`template.html` 內的版本標記（原文）：`build 42 · 2026-10-27 — 神父老年、哈洛中年`

## 1 · 遊戲常數與初始值（2026-10-27）

| 資料 | 值 | 說明 |
|---|---|---|
| `silver` | `500` | 紋銀，範圍 0–20000；進度條以 1200 為滿 |
| `face` | `50` | 面子，範圍 0–100 |
| `favor` | `10` | 聖眷，範圍 0–100 |
| `health` | `100` | 體力，範圍 0–100；到 0 即死（結局 dead） |
| `day` | `1` | 由第 1 日開始 |
| `DEADLINE` | `52` | 萬壽節限期：第 52 日前到熱河 |
| `silverAboard` | `1` | 上船銀兩比例（1／0.5／0） |
| `provisions` | `0` | 糧秣 0–2，影響 dmg()：0 全額、1 ×0.75、2 ×0.5 |
| `muskets` | `false` | 六桿火槍：陸路遇盜時震懾 |
| `spares` | `false` | 備帆：海路風浪減傷 |
| `route` | `null` | 北上路線：sea／canal／mule |
| `centrepiece` | `null` | 獻給皇帝的主件：vase／telescope／porcelain／airpump |
| `kowtow` | `null` | 叩頭方式：full／knee／compromise |
| `coached` | `false` | 有否受蒲若神父禮儀訓練（aud1 選項一） |

## 2 · 禮物 6 件（2026-10-27）

| # | id | 英文 | 中文 | 初始狀態 |
|---|---|---|---|---|
| 1 | `vase` | Blue Glass Vase 藍玻璃瓶 | 藍玻璃瓶 | 未送出 |
| 2 | `telescope` | Astronomical Telescope 天文望遠鏡 | 天文望遠鏡 | 未送出 |
| 3 | `clock` | London Bracket Clock 倫敦座鐘 | 倫敦座鐘 | 未送出 |
| 4 | `snuffbox` | Silver Snuffbox 銀鼻煙盒 | 銀鼻煙盒 | 未送出 |
| 5 | `porcelain` | Wedgwood Porcelain 威基伍德瓷 | 威基伍德瓷器 | 未送出 |
| 6 | `airpump` | Model Air-Pump 抽氣機模型 | 抽氣機模型 | 未送出 |

## 3 · 場景 27 個（2026-10-27）

按遊戲流程排序（由序章出發）。每場列出：標題、面板、地圖座標、旗標、正文全文（英／中）、選項（文字、提示、代價、效果、目的地），以及進場效果（onEnter）。

### 3.1 `intro` — 序 · 倫敦 · Prologue · London, 1792

設定：面板 `factory` · 可自由作答（下一場 `royalCourt`）

**English**

London, the first month of 1792 — Qianlong 57 by the other calendar.

You are John Harlow, a free merchant with a wild plan, a trunk of presents, and a vase of deep-blue English glass, the same hue as the lychee seas beyond Batavia. The great embassy of Lord Macartney is being fitted out for China; your name is not on its manifest. But a merchant may kneel where ambassadors only dream — if the Court will hear him, and the Company will pay.

This morning you wait at the gate of the Queen's House, St James's, a petition in your coat. Half a world away the album《職貢圖》already paints your countrymen: 「英吉利國夷人……國頗富，男子多蓄髮鬚，出行則加大衣，以金鑽合貯鼻煙自隨。」Now you must make the portrait true — starting from the very top.

**中文**

倫敦，一七九二年正月——另一種曆法，是乾隆五十七年。

你是約翰・哈洛，自由商人，懷著狂想、一箱禮物，與一隻英國深藍玻璃瓶——其色如巴達維亞外海的荔枝之海。馬戛爾尼勳爵的大使團正在裝備遠征中國；你的名字，不在名冊。但商人亦可以跪在大使夢想的地方——只要宮廷肯聽，公司肯出錢。

今日清晨，你在聖詹姆士宮門外等，外套之中有一份請願書。半個世界以外，《職貢圖》已畫下你的族人：「英吉利國夷人……國頗富，男子多蓄髮鬚，出行則加大衣，以金鑽合貯鼻煙自隨。」如今，你要由最高嗰度開始，將這幅畫變成真。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Present the petition at the Court of St James's | 向聖詹姆士宮呈上請願書 |  |  |  | `royalCourt` |

### 3.2 `royalCourt` — 一 · 聖詹姆士宮 · I. St James's Palace

設定：面板 `court` · 可自由作答（下一場 `eic`）

**English**

The yeomen admit you to the wainscot's end, under the chandelier, while the King takes his chocolate. George the Third, round-eyed and quick, reads your petition twice.

'China,' he says. 'Mr. Dundas fits out the fleet for Pekin this summer. You wish to ride the same wake, sir — at your own charge?'

Behind him, the Secretary of State, Mr. Dundas, smiles the smile of a man who has already decided you are furniture.

**中文**

衛士放你入去，立於牆板之末，吊燈之下；英王方進朱古力。佐治三世眼圓而敏，把請願書讀了兩遍。

「中國，」他話，「鄧達斯爵士今年夏天裝艦隊去北京。你想跟同一道航跡，先生——自費？」

他後面，內政大臣鄧達斯帶著一種笑容：早已視你為傢俬的笑容。

開口說（voice `king`）：
- China. Mr Dundas fits out the fleet for Pekin this summer. You wish to ride the same wake, sir, at your own charge?

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Request the King's own letter to the Emperor | 請求英王親筆致中國皇帝的國書 | The one document no yamen can refuse. |  | face +12, day +2 | `eic` |
| 2 | Ask Dundas to put your name on the embassy list | 請鄧達斯把你列入使團名冊 |  |  | face +4, day +3 | `eic` |
| 3 | Praise the Queen instead — the King defers to her | 轉而頌揚王后——英王最聽王后之言 |  | 20 taels | face +6, day +2 | `eic` |

選項 1 的效果動作：

```
set royalLetter = True
log: The King signed your letter to the Emperor.
```

選項 2 的效果動作：

```
if {"op": "chance", "p": 50.0}:
  add: face +8
  log: A clerk's error, whispered: your name entered the list.
if else:
  add: face -6
  log: Dundas laughed, and did not stop walking.
```

選項 3 的效果動作：

```
log: The Queen remembered the polite merchant. The King followed.
```

### 3.3 `eic` — 二 · 東印度公司 · II. East India House

設定：面板 `eic` · 可自由作答（下一場 `passage`）

**English**

East India House, Leadenhall Street. Under a ceiling where Commerce presents the Orient, nine directors in powdered wigs examine your trunk, your papers, and your nerve.

The Chairman taps the table: 'The Company has ten thousand pounds of cargo and no wish to carry a gentleman's vanity to Pekin. What do you OFFER us, Mr. Harlow?'

**中文**

東印度會館，律倫街。天花上商業之神正把東方獻上；九位粉白假髮的董事審視你的箱、你的文件、你的膽。

主席敲敲長檯：「公司有萬鎊貨要運，無興趣運一位紳士的虛榮去北京。哈洛先生，你的獻議是？」

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Carry the Company's cargo north — their terms | 替公司押運北去之貨——照其條款 | Their silver, their rules. |  | silver +200, face -2, day +1 | `passage` |
| 2 | Fund the whole venture yourself — answer to no one | 全部自資——不受命於人 |  |  | face +10, day +1 | `passage` |
| 3 | Offer them first sight of the blue vase, after the Emperor | 獻議：皇帝之後，公司先鑑賞藍瓶 |  |  | face +5, day +1 | `passage` |

選項 1 的效果動作：

```
log: The Company advanced 200 taels against your cargo.
coin()
```

選項 2 的效果動作：

```
log: Your own purse; your own flag.
```

選項 3 的效果動作：

```
add: silver +50
log: The Board chuckled and advanced a token 50 taels.
coin()
```

### 3.4 `passage` — 三 · 遠航 · III. The Long Passage

設定：面板 `ship` · 可自由作答（下一場 `canton`）

**English**

The Long Passage: a chartered East Indiaman around the Cape, the Sea of Arabia, the narrow of Malacca. Six months compressed into one gray swell. Your cabin trunk smells of salt now; the blue vase rides wrapped in wool and prayer.

Then — at last — the green waters of the Canton estuary, Whampoa anchorage, and the flags of the Factories in sight.

**中文**

遠航：賃來的東印度大船繞好望角、過阿拉伯海、穿馬六甲。六個月壓成一片灰色的湧浪。你的艙箱如今有鹽味；藍瓶裹在羊毛與禱告裏同行。

然後——終於——珠江口的綠水，黃埔錨地，十三行的旗在望。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Keep a journal of the passage | 把航程逐日記下 |  |  | face +4, day +6 | `canton` |
| 2 | Learn trade pidgin from the Lascar sailors | 跟拉斯卡水手學洋涇濱語 |  |  | face +6, day +6 | `canton` |
| 3 | Cards with the officers — stake 100 taels | 同軍官賭牌——注一百両 |  | 100 taels |  | `canton` |

選項 1 的效果動作：

```
log: Journal: 'The sea is the honest customs officer of the world.'
```

選項 2 的效果動作：

```
log: Chin-chin, maskee — you can bargain in three tongues now.
```

選項 3 的效果動作：

```
if {"op": "chance", "p": 50.0}:
  add: silver +180
  log: The whist went your way: 180 taels.
  coin()
if else:
  log: The captain's luck held.
```

### 3.5 `canton` — 四 · 十三行 · 行市 · IV. The Thirteen Factories — Market Day

設定：面板 `factory` · 地圖 `[80, 540]` · 可自由作答（下一場 `viceroy`） · `market`

**English**

Market day in the Factory quarter. The Factories fly their colours — British, Danish, French, Dutch, Imperial — over godowns heavy with tea, raw silk and nankeen. Junks and sampans crowd the river; the Hoppo's guard counts every bale twice.

You have woolens to turn, factors to court, and a Viceroy to petition. The hongs open at dawn; the tide serves when it chooses.

**中文**

行市之日，十三行碼頭。各國商館懸旗——英、丹、法、荷、帝國——旗影之下，貨棧堆滿茶葉、生絲與南京布。江面舢板與蛋艇擁擠；粵海關差役把每件貨查量兩遍。

你手上有呢絨待售，有各國行商要周旋，有一紙呈文要遞。行商卯時開門；潮水，卻由天。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Turn a quick trade on the woolen bales | 把呢絨包快價脫手 | Two days on the quay; the market decides. |  | day +2 | `canton` |
| 2 | Dine with the Danish factor for gossip — 15 taels | 與丹國領事宴敘——十五両 |  | 15 taels | face +6, day +1 | `canton` |
| 3 | Promenade the quay — flags, junks, the city wall | 碼頭散步——看旗、看船、看城牆 |  |  | face +2, day +1 | `canton` |
| 4 | Proceed to the Viceroy's yamen with Master Punqua | 隨潘啟官赴總督衙門 |  |  | day +1 | `viceroy` |

選項 1 的效果動作：

```
if {"op": "chance", "p": 55.0}:
  add: silver +120, face +4
  log: The woolens sold briskly — 120 taels.
  coin()
if {"op": "chance", "p": 60.0}:
  add: silver +40
  log: A middling market — 40 taels after fees.
if else:
  add: silver -60, face -2
  log: The Hoppo's clerk found 'flaws' in your bales.
  coin()
```

選項 2 的效果動作：

```
log: Rumor over the claret: the Viceroy's 'poor-levey' is already in the provincial coffers.
```

選項 3 的效果動作：

```
log: A sampan woman sold you a paper of dried lychees.
```

### 3.6 `viceroy` — 五 · 總督衙門 · V. The Viceroy's Yamen

設定：面板 `yamen` · 地圖 `[80, 540]` · 可自由作答（下一場 `route`） · `yamen`

**English**

In the Hall of Diligent Governance the Viceroy of Liangguang receives you standing. He speaks Cantonese. Master Punqua stands at your elbow and puts it into pidgin for you. When you answer in English, Punqua turns it back into Cantonese for the Viceroy.

滿堂都知，本省啲窮人不喺呢度。

**中文**

勤政堂上，兩廣總督立而受謁。他講廣東話。潘啟官立在你肘側，用洋涇濱英文譯給你聽。你用英文答，潘啟官再譯成廣東話，說給總督。

滿堂都知，本省啲窮人不喺呢度。

對白（sim）：

- `yamen` — say: 天子唔使外國嘢。不過你一個人北上，危險。有護送，再幫襯下本省啲窮人，去天津條路就順。
  - en: The Emperor needs no foreign things. Alone, the road north is dangerous. An escort, and a little for the poor, and Tientsin lies smooth.
- `pun` — say: His Excellency talkee: Emperor no want-ee foreign thing. You one-piece man go north, too much danger. He give escort, you pay-ee poor man, Tientsin road number one smooth. You savee?
  - zh: 大人話：皇帝唔要外國嘢。你一個人北上，好危險。有護送，你幫襯窮人，去天津就順。明唔明？

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Pay for the province's poor — 150 taels | 捐一百五十両，由潘啟官用廣東話譯上 | Punqua will put it into Cantonese. | 150 taels | face +5, favor +8, day +4 | `route` |
| 2 | Offer the London clock instead | 改送倫敦座鐘，由潘啟官譯上 | Lose the clock; keep your silver. |  | face +8, favor +5, day +6 | `route` |
| 3 | Refuse: trade is trade, alms are alms | 拒絕。潘啟官照實譯畀總督 |  |  | face -15, favor -5, day +10 | `route` |

口譯資料：

- 選項 1 的御前對白：Harlow「I will pay one hundred and fifty taels for the province's poor.」
  - 潘啟官譯（EN）: Your Excellency, this foreigner will give one hundred and fifty taels for the poor.
  - 潘啟官譯（中）: 大人，呢個夷人話肯捐一百五十両，幫本省啲窮人。
  - 潘啟官粵語: 大人，呢個夷人話肯捐一百五十両，幫本省啲窮人。
- 選項 2 的御前對白：Harlow「I offer the London clock instead of silver.」
  - 潘啟官譯（EN）: Your Excellency, he will not pay silver. He offers the London clock.
  - 潘啟官譯（中）: 大人，佢唔俾銀，改送倫敦座鐘。
  - 潘啟官粵語: 大人，佢唔俾銀，改送倫敦座鐘。
- 選項 3 的御前對白：Harlow「Trade is trade. Alms are alms. I will not pay.」
  - 潘啟官譯（EN）: Your Excellency, he says trade is trade and alms are alms. He will not pay.
  - 潘啟官譯（中）: 大人，佢話買賣歸買賣，賑濟歸賑濟，佢唔肯俾。
  - 潘啟官粵語: 大人，佢話買賣歸買賣，賑濟歸賑濟，佢唔肯俾。

選項 1 的效果動作：

```
log: The Viceroy blessed your journey north.
```

選項 2 的效果動作：

```
gift(clock).spent = True
log: The Viceroy accepted the bracket clock 'for the province'.
```

選項 3 的效果動作：

```
log: The Viceroy was not pleased with your stubbornness.
```

### 3.7 `route` — 六 · 北上之路 · VI. Choosing the Northern Road

設定：面板 `factory` · 地圖 `[80, 540]` · 可自由作答（下一場 `wharf1`） · `road`

**English**

Petition granted: you may proceed north to present tribute, under escort. Now choose your road, for each has its price.

• The sea passage: a chartered East Indiaman from Canton up the coast to Tientsin — five days if the weather holds, deadly if it does not.

• The Grand Canal: barges, locks, and tea-houses — two weeks of safe, enervating comfort.

• The overland post road: mules, inns and toll bars — twenty days of dust and bribes.

**中文**

呈文既准：可北上進呈貢物，官為護送。擇路而行——條條有價。

• 海道：賃東印度公司大船沿海北上直趨天津——五日可至，風浪無情則五日可葬。

• 運河：糧船、閘座、茶坊——兩週的安穩與怠惰。

• 陸驛：騾車、客棧、稅卡——二十日的風塵與打點。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | By sea to Tientsin (5 days) | 海路赴天津（五日） | Fast; storms on the Bo Hai are notorious. |  | day +5 | `wharf1` |
| 2 | By Grand Canal barge (14 days) | 運河糧船（十四日） | Safe, slow, and full of mandarins to flatter. |  | day +14 | `wharf1` |
| 3 | Overland by mule train (20 days) | 陸路騾隊（二十日） | Slow; toll bars take their cut. |  | day +20 | `wharf1` |

選項 1 的效果動作：

```
set route = sea
```

選項 2 的效果動作：

```
set route = canal
```

選項 3 的效果動作：

```
set route = mule
```

### 3.8 `wharf1` — 十四 · 錨地裝載 · XIV. Loading at the Anchorage

設定：地圖 `[95, 530]` · 可自由作答（下一場 `wharf2`） · `road` · `ship`

**English**

Below the factory stairs, chop-boats and lighters crowd the anchorage. Coolies chant as they carry your tribute cases up the gangway plank by plank; the comprador ticks each piece in his ledger with a wet thumb — 'Chop-chop, siro! Tide no wait-ee!'

Last comes the question every captain asks: how much silver travels in the ship's safe — and how much stays ashore with Master Punqua?

**中文**

商館石級之下，舢板與駁船擠滿錨地。苦力喊着號子，把貢箱沿跳板一級級抬上去；買辦以濕拇指逐件在簿上勾訖——「Chop-chop，老爺！潮水不等得！」

最後一問，是每位船長都要問的：紋銀多少上船入鐵櫃，多少留在岸上潘啟官處？

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | All of it aboard — 500 taels in the ship's safe | 全數上船——五百両入船上鐵櫃 |  |  |  | `wharf2` |
| 2 | Half aboard, half in Punqua's godown | 一半上船，一半存潘家貨倉 |  |  |  | `wharf2` |
| 3 | Bank everything with Punqua — 25 taels commission | 全數寄存潘啟官處——佣金二十五両 |  | 25 taels |  | `wharf2` |

選項 1 的效果動作：

```
set silverAboard = 1
```

選項 2 的效果動作：

```
set silverAboard = 0.5
```

選項 3 的效果動作：

```
set silverAboard = 0
log: All silver banked with the Cohong.
```

### 3.9 `wharf2` — 十五 · 糧秣 · XV. The Larder

設定：地圖 `[95, 530]` · 可自由作答（下一場 `wharf3`） · `road` · `ship`

**English**

The steward comes with his list. On the Bo Hai crossing — or on two weeks of canal — you will eat what the ship carries, and scurvy does not negotiate.

**中文**

管事拿着單子來。無論渡渤海，還是走兩週運河——船上載什麼，你便吃什麼；壞血病不與人討價還價。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Fresh greens, lime juice, live fowl — 40 taels | 鮮菜、檸檬汁、活雞——四十両 |  | 40 taels | health +5 | `wharf3` |
| 2 | Ship's biscuit and salt fish — 15 taels | 船餅與鹹魚——十五両 |  | 15 taels |  | `wharf3` |
| 3 | Trust to river markets and luck | 全凭沿岸市集與運氣 |  |  |  | `wharf3` |

選項 1 的效果動作：

```
set provisions = 2
```

選項 2 的效果動作：

```
set provisions = 1
```

選項 3 的效果動作：

```
set provisions = 0
```

### 3.10 `wharf3` — 十六 · 器械備件 · XVI. Arms and Spares

設定：地圖 `[95, 530]` · `ship`

**English**

The bosun scratches his head: 'Small room left, sir. Arms, or spare canvas — not both.'

**中文**

水手長搔頭：「艙裏地方不多了，老爺。要器械，還是要備帆——二選一。」

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Six muskets and a keg of powder — 50 taels | 六桿火槍、一桶火藥——五十両 |  | 50 taels | face +5 | `route → sea:castoffSea · canal:castoffCanal · mule:castoffMule` |
| 2 | Spare spars, canvas and cordage — 30 taels | 備桅、帆布、繩索——三十両 |  | 30 taels |  | `route → sea:castoffSea · canal:castoffCanal · mule:castoffMule` |
| 3 | Neither — silver is also ballast | 都罷了——銀子也是壓艙之物 |  |  |  | `route → sea:castoffSea · canal:castoffCanal · mule:castoffMule` |

選項 1 的效果動作：

```
set muskets = True
```

選項 2 的效果動作：

```
set spares = True
```

### 3.11 `castoffSea` — 十七 · 解纜 · XVII. Cast Off

設定：地圖 `[95, 530]` · 可自由作答（下一場 `journeyAuto`） · `road` · `ship`

**English**

The ebb takes the Indiaman down through the Bogue forts while the gunners on the walls watch in silence. The pilot earns his fee, the lighters fall away, and the masts of Canton sink behind the barrier sands.

Ahead: the open sea — five days to Tientsin.

**中文**

退潮送大船下駛，穿虎門炮臺，牆上炮手默然而視。領港收了銀，駁船散去，廣州的桅影沒入攔江沙後。

眼前是外海——至天津，五日。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Make sail | 揚帆 |  |  |  | `journeyAuto` |

### 3.12 `castoffCanal` — 十四 · 解纜 · XIV. Cast Off

設定：地圖 `[95, 530]` · 可自由作答（下一場 `journeyAuto`） · `road` · `ship`

**English**

You step aboard the canal barge among bales and birdcages. The trackers take up the tow-line; the first lock swallows and lifts you. Two weeks of tea-houses and mandarins begin.

**中文**

你登上運河糧船，置身包袱與鳥籠之間。縴夫接了長縴，頭一道船閘吞下又抬起你。兩週的茶坊與官面，自此始。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Cast off the spring line | 解纜啟閘 |  |  |  | `journeyAuto` |

### 3.13 `castoffMule` — 十七 · 首程 · XVII. The First Milestone

設定：地圖 `[80, 540]` · 可自由作答（下一場 `journeyAuto`） · `road` · `ship`

**English**

In the factory courtyard the crates are lashed to mule-back under the eye of a bored sergeant. The muleteers raise their first mile-cry; the northern dust waits down the road.

**中文**

商館院中，箱籠在一名無精打采的什長監督下捆上騾背。騾夫起了第一聲號子；北方的塵土在前路等待。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Take the first milestone | 啟程第一程 |  |  |  | `journeyAuto` |

### 3.14 `dagu` — 七 · 大沽查貢 · VII. The Dagu Roads · Imperial Commissary

設定：面板 `forts` · 地圖 `[500, 186]` · 可自由作答（下一場 `peking`）

**English**

Tientsin. Beyond the mud-flats of the Dagu, the imperial commissary Liang Ken-t'ang receives you beneath the forts' green-and-yellow banners. Every case of tribute must be entered in the rolls: what you offer the Emperor, and what the Emperor, in his boundless virtue, will reciprocate tenfold.

He gestures at your presents. 'Choose well. One piece shall be the centrepiece carried in the presence. Which is it?'

**中文**

天津。大沽泥灘之外，欽差梁肯堂在炮臺黃綠旌旗之下受你參謁。貢物件件須登冊：所進何物、皇帝以何厚賜回佃——聖德浩蕩，例賜十倍。

他指一指你的禮箱：「擇一主件，御前呈進。選什麼？」

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | The Blue Glass Vase — the colour of sea-porcelain | 藍玻璃瓶——海瓷之色 | Unique; the colour of your portrait's vase. |  | favor +14 | `peking` |
| 2 | The Astronomical Telescope — instruments of heaven | 天文望遠鏡——觀天之器 | Mandarins of the Board of Astronomy will covet it. |  | face +4, favor +10 | `peking` |
| 3 | The Wedgwood Porcelain — 'so the Emperor may compare' | 威基伍德瓷器——供聖上比較 | A dangerous joke on the potteries. |  | face +8, favor +5 | `peking` |
| 4 | The Model Air-Pump — a demonstration of science | 抽氣機模型——格致之演示 | Curious; may baffle the court. |  | favor +8 | `peking` |

選項 1 的效果動作：

```
set centrepiece = vase
log: The vase was entered in the tribute rolls as centrepiece.
```

選項 2 的效果動作：

```
set centrepiece = telescope
```

選項 3 的效果動作：

```
set centrepiece = porcelain
```

選項 4 的效果動作：

```
set centrepiece = airpump
```

### 3.15 `peking` — 八 · 京師傳譯 · VIII. Peking · The Interpreter's Lesson

設定：面板 `gate` · 地圖 `[510, 132]` · 可自由作答（下一場 `kowtow`）

**English**

The capital swallows you: nine gates, night drums, ash on the wind. Your escort lodges you by the Foreign Flour Mill, and Father Poirot — a Flemish Jesuit who paints clocks for the palace — is sent to translate for the outer bar.

He glances at the escort, then lowers his voice. 'The Earl of Macartney sits this season in the northern city with the full embassy — eighty cases of learning, and young Master Staunton, twelve years old, already translating memorials for the Board. Your name is on no such list; so your manners must do what your rank cannot.'

'Understand me,' the Father whispers over tea. 'In nine days the court removes to Ch'eng-te for the Emperor's birthday. If you would be received, you must learn the ceremony of the bow. The Board will demand the full three-kneelings-and-nine-prostrations — the kowtow. The envoy's people argued the point all summer, and a compromise was struck. Choose what your conscience and your ambition can both afford.'

**中文**

京師將你一口吞下：九門、暮鼓、風裏的爐灰。護送委員把你安置在西洋面粉廠旁，通政外藩的差事落在蒲若神父身上——一位為內廷畫鐘的佛蘭德斯耶穌會士。

他瞥一眼護送委員，壓低聲音：「馬戛爾尼伯爵此季正駐北城，全使團八十大箱的學問，還有年方十二的斯當東世兄——已在替禮部譯章奏。你的名字不在那樣的名冊上；那麼，你的舉止須替你的職分掙面子。」

「你須明白，」神父就着茶低聲說，「九日之後，聖駕移駕熱河，為萬壽聖節。若要得見天顏，須先習拜跪之儀。禮部必索三跪九叩。使團的人為此爭了整夏，終有折衷。你須揀一個良心與雄心都出得起的價。」

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Engage Father Poirot for days of etiquette coaching — 50 taels | 延蒲若神父習儀三日——五十両 | Elegance is rehearsed, not improvised. | 50 taels | face +12, day +3 | `kowtow` |
| 2 | Trust your natural bearing | 全凭本色 | 信你天生的風儀。 |  |  | `kowtow` |

選項 1 的效果動作：

```
set coached = True
log: Father Poirot drilled you in court ceremony.
```

### 3.16 `kowtow` — 九 · 叩頭之爭 · IX. The Question of the Kowtow

設定：面板 `gate` · 地圖 `[510, 132]` · 可自由作答（下一場 `chengde`）

**English**

The Board of Rites sends a deputy to hear your answer. He places three cushions on the floor and watches you the way a hawk watches a field-mouse.

'Macartney's people argued this through the summer,' he observes, dry as a register-book. 'The compromise came at last: kneel as you would before your own King — and no more.'

'The Emperor is the Pole and the Axis. All under heaven bow. Will you bow as all men bow?'

**中文**

禮部委員前來聽你回話。他在地上安置三個拜墊，目光鷹隼一般釘在你身上。

「馬戛爾尼使團的人，為此爭了整整一夏，」他乾巴巴地說，如翻一冊檔簿。「終有折衷：如見本國之君而跪——僅此而已。」

「皇帝者，天樞地軸也。普天之下，莫不拱手。爾亦如眾人之拜乎？」

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Perform the full kowtow — three kneelings, nine prostrations | 行三跪九叩全禮 | All that Heaven asks… and your King will read it in the dispatches. |  | face -25, favor +22 | `chengde` |
| 2 | Kneel on one knee, as before your own sovereign | 單膝下跪——如見本國君主 | The proud answer of the Macartney precedent. |  | face +18, favor +2 | `chengde` |
| 3 | Kneel on both knees as to your own king — no prostrations | 雙膝跪而不叩——折衷成禮 | The compromise: obeisance without abasement. |  | face +4, favor +12 | `chengde` |

選項 1 的效果動作：

```
set kowtow = full
log: You performed the full kowtow at the Board of Rites.
```

選項 2 的效果動作：

```
set kowtow = knee
log: You knelt on one knee, as to your own King.
```

選項 3 的效果動作：

```
set kowtow = compromise
log: The compromise was written into the protocol.
```

### 3.17 `chengde` — 十 · 熱河避暑山莊 · X. Ch'eng-te · The Mountain Resort

設定：面板 `hill` · 地圖 `[625, 80]` · 可自由作答（下一場 `aud1`） · `gong` · 有進場效果 onEnter

進場效果：

```
if {"op": "cmp", "field": "day", "cmp": "<=", "value": "DEADLINE"}:
  add: face +5, favor +10
  log: You reached Ch'eng-te before the birthday — in good time.
if else:
  add: favor -15
  log: You arrived late; the audience was hurried.
```

**English**

You ride north with the court's own banners for nine days through the hunting hills to the summer palace at Ch'eng-te, where the Emperor hunts and the lamas pray. The Park of the Mountain Estate is beyond anything in Kent: lacquer bridges, a painted hillside of temples, the sound of a thousand robes.

Below in the garden, the embassy's great planetarium is being assembled in forty crates for the birthday; your own tribute cases stand in the outer court beside it — smaller, but dusted with the same yellow.

An usher in a peacock-feather hat leads you through courtyards to the great banquet tent among the Ten Thousand Trees, where the birthday audience is held. Your centrepiece is carried behind you on a yellow cushion.

**中文**

你隨聖駕旌旗北行九日，穿行獵場崗巒，抵熱河行宮——皇帝於此秋獮，喇嘛於此誦經。山莊之勝，非肯特郡所能想見：漆橋臥波，梵宇緣山，萬衣窸窣之聲隨風。

山下園中，使團的天文館正以四十箱為萬壽裝架；你的貢箱就列在外院，與之同沐黃塵——箱小些，灰塵一樣。

戴孔雀翎的贊禮官引你穿過層層院落，至萬樹園大御帳——萬壽聖節御前受謁之處。你的主件貢品，黃綾墊座，隨在你後。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Enter the tent | 入御帳 |  |  |  | `aud1` |

### 3.18 `aud1` — 十一 · 御前初對 · XI. The Audience · First Words

設定：面板 `tent` · 地圖 `[625, 80]` · 可自由作答（下一場 `aud2`） · `tent`

**English**

Inside, under silk the colour of dawn, sits the Qianlong Emperor — eighty-one years old, small, bright-eyed, wheezing faintly with age, wearing a plain yellow robe that makes the jade sceptre at his belt look cheap. Around the tent, forty mandarins kneel like a field of grey stone.

The Emperor looks at you a long moment.

'So you are the Englishman the painting promised. Rise in my presence — I am told your knees are not trained for ours.'

A dry chuckle moves through the mandarins. Father Poirot stands at your elbow. You speak English. He puts it into Mandarin for the Emperor — in his own foreign accent.

**中文**

帳內，曙光色的繭綢之下，坐着乾隆皇帝——八十一歲，身量不高，目光爍然，微微喘着老人的氣，一襲素黃袍，使腰間玉如意都顯得俗氣。帳外四十位大臣跪如灰石之田。

皇帝凝視你良久。

「你便是畫上那英吉利人。平身——朕聞你之膝，不曾習過朕的規矩。」

大臣間起一陣乾笑。蒲若神父立在你肘側。你說英文。他用帶外國口音的普通話，譯給乾隆皇帝聽。

對白（sim）：

- `harlow` — say: Your Majesty. I am John Harlow, a merchant of London. I ask leave to present a gift.
  - zh: 陛下。我是約翰・哈洛，倫敦商人。請准呈上禮物。
- `priest` — say: Huang shang. Zhe ge ren jiao Yuehan Ha Luo. Lundun shang ren. Ta qing zhun, cheng shang li wu.
  - en: Your Majesty. This man is John Harlow, a London merchant. He asks leave to present a gift.
  - zh: 皇上。這個人叫約翰・哈洛，倫敦商人。他請准呈上禮物。
- `emperor` — say: 你便是畫上那英吉利人。平身。朕聞你之膝，不曾習過朕的規矩。
  - en: So you are the Englishman the painting promised. Rise. Your knees were not trained for ours.
- `gloss` — say: He says you are the Englishman from the painting. Rise. Your knees, he says, were never trained to his rule.
  - zh: 他說：你就是畫上那個英吉利人。平身。你的膝不曾習過他的規矩。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Thank him in English; let Poirot put it into Mandarin | 用英文稱謝，由蒲若譯成普通話 | The priest's accent goes with the thanks. |  | face +2, favor +10 | `aud2` |
| 2 | Say only: Harlow, of London, merchant | 只說：哈洛，倫敦商人 | Simplicity cannot be faulted. |  | face +6, favor +4 | `aud2` |
| 3 | Ask that your King's letter be read now | 請即宣讀英王國書 | Impatience is a kind of ambition. |  | face +10, favor -4 | `aud2` |

口譯資料：

- 選項 1 的御前對白：Harlow「I thank Your Majesty for receiving me. The grace is more than a merchant deserves.」
  - 蒲若譯（EN）: Your Majesty. He thanks you for receiving him. He says the grace is more than a merchant deserves.
  - 蒲若譯（中）: 皇上。他感謝皇上接見他。他說，這恩典比一個商人該得的多。
  - 蒲若拼音: Huang shang. Ta gan xie huang shang jie jian ta. Zhe en dian bi yi ge shang ren gai de de duo.
- 選項 2 的御前對白：Harlow「Harlow, of London. A merchant.」
  - 蒲若譯（EN）: Your Majesty. He says his name is Harlow, of London, a merchant.
  - 蒲若譯（中）: 皇上。他說他叫哈洛，倫敦人，一個商人。
  - 蒲若拼音: Huang shang. Ta shuo ta jiao Ha Luo. Lundun ren. Yi ge shang ren.
- 選項 3 的御前對白：Harlow「I bring a letter from my King. I ask that it be read now.」
  - 蒲若譯（EN）: Your Majesty. He brings a letter from his king, and asks that it be read now.
  - 蒲若譯（中）: 皇上。他帶來他國王的一封信。他請現在就讀。
  - 蒲若拼音: Huang shang. Ta dai lai ta guo wang de yi feng xin. Ta qing xian zai jiu du.

選項 1 的效果動作：

```
if {"op": "raw", "expr": "!state.coached"}:
  add: favor -6
  log: Poirot's Mandarin stumbled — the Emperor noticed the accent.
```

### 3.19 `aud2` — 十二 · 聖問 · XII. The Emperor's Question

設定：面板 `tent` · 地圖 `[625, 80]` · 可自由作答（下一場 `aud3`） · `tent`

**English**

The Emperor gestures, and a pearl-eyed secretary reads aloud your petition: trade beyond Canton; a store-house at Chusan; a resident factor at Peking.

The Emperor turns to you. Poirot will put your English into Mandarin before it reaches the throne.

**中文**

皇帝一抬手，戴珠頂的起居注官朗聲誦你的稟帖：開粵關以外諸港；於舟山設棧；京師常駐商館。

皇帝轉向你。你仍說英文；蒲若先用他的口音，把話譯進御座。

對白（sim）：

- `emperor` — say: 英吉利。英吉利在何處？可近諸藩島國？你王欲於天朝何求？
  - en: England. Where is England? Is it near the tributary islands? What does your king want?
- `gloss` — say: He asks where England is, and what your king wants of his throne.
  - zh: 他問英吉利在何處，又問你的國王向天朝求什麼。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Describe England's fleets, looms and instruments with pride | 用英文誇言船堅砲利，由蒲若譯上 |  |  | face +12, favor -6 | `aud3` |
| 2 | Answer humbly: a small island that admires the Empire | 用英文謙對：蕞爾島國，仰慕天朝 |  |  | face -4, favor +12 | `aud3` |
| 3 | Speak plainly of equal trade | 用英文直言等價互市 |  |  | face +8, favor -4 | `aud3` |

口譯資料：

- 選項 1 的御前對白：Harlow「England has fleets, looms, and instruments. We are not a small people.」
  - 蒲若譯（EN）: Your Majesty. He says England has fleets, looms, and instruments. He says they are not a small people.
  - 蒲若譯（中）: 皇上。他說英國有船隊，有織機，有儀器。他說他們不是小國的人。
  - 蒲若拼音: Huang shang. Ta shuo Yingguo you chuan dui, you zhi ji, you yi qi. Ta shuo ta men bu shi xiao guo de ren.
- 選項 2 的御前對白：Harlow「England is a small island. We admire the Celestial Empire.」
  - 蒲若譯（EN）: Your Majesty. He says England is a small island. They admire the Celestial Empire.
  - 蒲若譯（中）: 皇上。他說英國是一個小島。他們仰慕天朝。
  - 蒲若拼音: Huang shang. Ta shuo Yingguo shi yi ge xiao dao. Ta men yang mu tian chao.
- 選項 3 的御前對白：Harlow「Trade, Majesty. Equal trade, in the ports of both coasts.」
  - 蒲若譯（EN）: Your Majesty. He says he came for trade. The same trade, in the ports of both coasts.
  - 蒲若譯（中）: 皇上。他說他來是為了貿易。兩邊口岸，一樣的買賣。
  - 蒲若拼音: Huang shang. Ta shuo ta lai shi wei le mao yi. Liang bian kou an, yi yang de mai mai.

### 3.20 `aud3` — 十三 · 進呈藍瓶 · XIII. The Presentation of the Vase

設定：面板 `tent` · 地圖 `[625, 80]` · 可自由作答（下一場 `ending`） · `tent`

**English**

The usher brings forward the yellow cushion. The tent falls silent.

Now the moment the whole journey was built around. Speak English. Poirot will carry it to the throne in his accent.

**中文**

贊禮官捧上黃綾座墊。御帳之內，落針可聞。

你說英文。蒲若用他的口音，把這一句送上御座。

對白（sim）：

- `emperor` — say: 把主件捧上來。朕要看。
  - en: Bring the centrepiece up. I will see it.
- `gloss` — say: He wants the gift brought up. He will look at it himself.
  - zh: 他要主件捧上來。他要親自看。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Kneel and raise the vase above your head | 跪捧貢品，雙手過頂 | The ceremonial maximum, without prostration. |  | face -4, favor +12 | `ending` |
| 2 | Stand and hand the vase directly | 立而親手奉上，直視天顏 | An Englishman's courtesy, untranslatable here. |  | face +14, favor -6 | `ending` |
| 3 | Set the vase down and explain its craft | 置瓶於御座之前，詳陳其製 | Let the object speak. |  | face +4, favor +6 | `ending` |

口譯資料：

- 選項 1 的御前對白：Harlow「I kneel, and lift this gift above my head with both hands.」
  - 蒲若譯（EN）: Your Majesty. He kneels, and lifts the gift above his head with both hands.
  - 蒲若譯（中）: 皇上。他跪下，用兩隻手把禮物舉過頭頂。
  - 蒲若拼音: Huang shang. Ta gui xia. Yong liang zhi shou ba li wu ju guo tou ding.
- 選項 2 的御前對白：Harlow「I remain standing, and place the gift in Your Majesty's hands.」
  - 蒲若譯（EN）: Your Majesty. He does not kneel. He places the gift in your hands.
  - 蒲若譯（中）: 皇上。他不跪。他把禮物放進皇上的手裏。
  - 蒲若拼音: Huang shang. Ta bu gui. Ta ba li wu fang jin huang shang de shou li.
- 選項 3 的御前對白：Harlow「I set the vase before the throne, and I will explain how it was made.」
  - 蒲若譯（EN）: Your Majesty. He sets the vase before the throne, and will explain how it was made.
  - 蒲若譯（中）: 皇上。他把瓶子放在御座前面。他要解釋這瓶子是怎樣做的。
  - 蒲若拼音: Huang shang. Ta ba ping zi fang zai yu zuo qian mian. Ta yao jie shi zhe ping zi shi zen yang zuo de.

選項 3 的效果動作：

```
if {"op": "cmp", "field": "centrepiece", "cmp": "===", "value": "vase"}:
  add: favor +6
  log: The Emperor turned the blue vase in his hands, delighted by the colour.
```

### 3.21 `ending` — 天命 · Epilogue · 結局

設定：面板 `tent` · 有進場效果 onEnter

進場效果：

```
raw: var onTime = state.day<=DEADLINE
raw: var score = state.favor*2 + state.face + (onTime?10:-25)
raw: var node
if {"op": "raw", "expr": "score>=185"}:
  raw: node="endA"
if {"op": "raw", "expr": "score>=140"}:
  raw: node="endB"
if {"op": "raw", "expr": "score>=95"}:
  raw: node="endC"
if else:
  raw: node="endD"
```

**English**

The court waits. The Emperor draws breath to pronounce — upon your gifts, your King, and your face.

**中文**

御帳之內，萬目以待。皇帝吸一口氣——為你的禮物、你的國王、你的面子，下聖裁。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Hear the Emperor's verdict | 恭聽聖裁 |  |  |  | `expr: NODES.ending._next;` |

### 3.22 `endA` — 結局 · 藍瓶動聖顏 · Ending — The Vase Pleases the Dragon Throne

設定：面板 `tent` · 地圖 `[625, 80]` · 可自由作答（下一場 `restart`） · `road` · `gong`

**English**

The Qianlong Emperor holds the blue glass vase to the tent-lamp, tilts it, and watches the colour swim like a living sea. He sets it down at last — closer to his hand than any gift on the lacquer tables.

'Tell your King,' he says, 'that I know a unique thing when it is offered with a steady hand. Your store-house at Chusan, your resident factor at Peking, your opened ports — these I do not grant. The Celestial Empire lacks nothing, and trade is the Hoppo's business, as it has always been. But your vase… your vase I keep where I can see it. Your King shall have my friendly edict, and you my particular regard.'

You are escorted down the Mountain Estate with a jade sceptre for your King and ten cases of imperial gifts — and not one concession in the ledger.

In Canton, Master Punqua weeps into his tea. The portrait of the 英吉利國夷人 in the tribute album gains a second inscription: received with warmth.

**中文**

乾隆皇帝把藍玻璃瓶舉到帳燈之下，傾側轉動，看那顏色游動如活海。良久，方才放下——比漆案上任何一件貢品，都更近他的手。

「歸語爾王，」他說，「穩手持來之物，朕識得。舟山設棧、京師駐館、添通口岸——皆所不許。天朝無所不有，互市乃關部之事，一切循舊。惟此瓶……朕留於案頭，日日得見。爾王得朕溫旨，爾得朕之特眷。」

你下山莊而出，攜玉如意歸奉爾王，御賜十箱——而帳冊之上，一項也未添。

廣州，潘啟官以茶掩淚。貢冊上英吉利國夷人一頁，添了第二行小註：御前溫顏。

**Historical note · 史註**：Historical note: even the best real moment of 14 September 1793 moved no ledger — courtesy, gifts, a jade sceptre, and every request refused. The warm regard of the Emperor was the ceiling of what an eighteenth-century envoy could win; this ending is exactly that ceiling. The Canton System stood until the Opium War (1839–42).

**史註（中）**：史註：1793年9月14日御前最得體的時刻，也未曾改動帳冊半分——溫言、厚賜、玉如意，所請一概被拒。十八世紀使節所能贏得的上限，只是皇帝一時的歡心；此局便是那上限。一口通商之制，維持至鴉片戰爭（1839–42）。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Return to the beginning | 從頭再來 |  |  |  | `restart` |

### 3.23 `endB` — 結局 · 玉如意 · Ending — The Jade Sceptre and the Polite Refusal

設定：面板 `tent` · 地圖 `[625, 80]` · 可自由作答（下一場 `restart`） · `road` · `gong`

**English**

The Emperor receives you with perfect, glacial courtesy. He examines your presents with genuine curiosity — measures the telescope's tube with his fingers, asks the price of the clock — then has each of your petitions read aloud, and declines each with a single motion of his fan.

'Trade is the business of the Hoppo and the Cohong. Envoys are the business of the Li Fan Yuan. Your King's letter shall be answered with kindness. All shall be arranged as it has always been arranged.'

You are granted a private tour of the gardens, a jade sceptre 'to remind your sovereign of the moon's regard for the sea', and a dinner of forty dishes you barely taste.

The dispatch home will be bitter. But you knelt on one knee before the Son of Heaven and rose unharmed — few Englishmen of this century will say the same.

**中文**

皇帝以完美而冰冷的禮數接待你。他好奇地細看你的貢品——手指量一量望遠鏡的鏡筒，問一問座鐘的價值——然後命人把你的請求逐一誦讀，逐一以一柄扇子的輕搖否定。

「互市者，關部與公行之事。使節者，理藩院之事。爾王之書，當以溫旨答之。一切循舊例而行。」

你得了御園私遊一場、玉如意一柄——「使爾王知明月之於滄海」——並四十道菜的御宴，你幾乎沒有嚐出滋味。

回國的文報必然苦澀。但你曾在天子御前單膝下跪，而全身而退——本世紀的英國人，說得出這句話的沒有幾個。

**Historical note · 史註**：Historical note: this is the true outcome of the Macartney Embassy, September 1793. Qianlong's famous edict to King George III declared that the Celestial Empire 'possesses all things in prolific abundance' and lacked nothing from outside. When Lord Amherst came in 1816 and refused even the one-knee compromise, his embassy was turned away without an audience at all.

**史註（中）**：史註：這是馬戛爾尼使團（1793年9月）的真實結局。乾隆致英王喬治三世敕書有云：天朝「物產豐盈，無所不有」，不假外求。至1816年阿美士德使團來華，連單膝折衷亦拒，遂未得召見，便被禮送出境。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Return to the beginning | 從頭再來 |  |  |  | `restart` |

### 3.24 `endC` — 結局 · 禮送出境 · Ending — Dismissed with Courtesy

設定：面板 `tent` · 地圖 `[625, 80]` · 可自由作答（下一場 `restart`） · `road` · `gong`

**English**

Your gifts are accepted, logged, and — you learn from a smiling clerk — allocated to the imperial pantry and the household department. Your petitions are not so much refused as not heard: the secretary reads your letter, coughs, and calls for the next tribute mission from Tungking.

The usher keeps his peacock-feather hat bright and his face blanker. You are given two boxes of candied fruit and shown to the road.

At the gate of the Mountain Estate, Father Poirot murmurs: 'You spent your silver on yourself, and your face on the wrong people. The Emperor noticed, because the Emperor notices everything. Go home, merchant. You have failed politely.'

**中文**

你的禮物照單全收、逐一入冊——一個含笑的書吏告訴你，已撥歸御茶膳房與內務府。你的請求與其說被拒絕，不如說沒被聽見：誦讀官唸完你的信，咳嗽一聲，便傳下一國的貢使。

贊禮官的孔雀翎依舊鮮亮，臉依舊空白。得了蜜餞兩匣，送你上路。

山莊門外，蒲若神父低聲道：「你的銀子花在自己身上，面子花錯了人家。皇帝看見了——皇帝什麼都看見。回家去吧，商人。你輸得很有禮貌。」

**Historical note · 史註**：Historical note: tribute missions to Ch'eng-te were theatre as much as diplomacy — gifts, seating, and timing were read as the whole message. Arrive late, spend poorly, bow badly: gone. Even Amherst, arriving with proper rank in 1816, was dismissed at the gate — the court's dispatch said only that the envoy had fallen ill.

**史註（中）**：史註：熱河朝貢是外交，也是一場戲——禮品、座次、時辰，皆是全文。遲到、破費無度、失儀，皆足以出局。1816年阿美士德以正使之尊而來，仍於門外被遣——朝廷文報只說，正使病了。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Return to the beginning | 從頭再來 |  |  |  | `restart` |

### 3.25 `endD` — 結局 · 失面之夷 · Ending — The Barbarian Who Lost Face

設定：面板 `tent` · 地圖 `[625, 80]` · 可自由作答（下一場 `restart`） · `road` · `gong`

**English**

You are not beaten, starved or imprisoned. Nothing so dramatic. You are simply not received.

On the birthday morning, the yellow cushion travels to the tent without you. A Mandarin of the Board explains, with many beautiful words, that the court was 'moved by your journey' and hopes you will 'rest well in Tientsin for the winter'.

You sail home through the Bo Hai storms knowing exactly which choice, which bribe, and which word of Chinese it was that undid you. There is a portrait of an Englishman in the tribute album now — painted from a courtier's memory, and it is not flattering.

The blue vase is never seen again.

**中文**

你沒有捱打，沒有挨餓，也沒有下獄。沒有那麼戲劇性。你只是——沒有被召見。

萬壽聖節的清晨，黃綾座墊照例入帳，你不在其後。禮部官員以極優美的措辭轉達：天朝感念爾國跋涉之誠，望爾「在天津安度冬令」。

你經渤海風浪返航，心裏清楚是哪一個選擇、哪一筆賄賂、哪一句官話斷送了一切。貢冊上如今有一幅英吉利人畫像——出自某位廷臣的記憶，並不體面。

藍瓶自此無人再見。

**Historical note · 史註**：Historical note: the 職貢圖 (Tribute Album) fixed 'the Englishman' for Qing readers as a type: 富 (rich), 蓄髮鬚 (bearded), fond of snuff and wine. Empires read people through albums; the game's failure ending is how an empire forgets you.

**史註（中）**：史註：《職貢圖》為清代讀者把「英吉利人」定格為一種類型：富、蓄鬚、好鼻煙與酒。帝國以圖譜讀人；此局之敗，便是帝國如何遺忘你。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Return to the beginning | 從頭再來 |  |  |  | `restart` |

### 3.26 `dead` — 結局 · 客死途中 · Ending — Buried Under the Willows

設定：面板 `roadCanal` · 地圖 `[420, 240]` · 可自由作答（下一場 `restart`） · `road` · `gong`

**English**

The road north takes the last of you: fever on the canal barges, or the Dagu wind, or the surgeon's knife gone wrong at an inn outside Tungchow.

The Cohong sends your trunk home through three pairs of dishonest hands. The blue glass vase survives — glass always survives — and sits in a London parlour, empty, going slowly out of fashion.

A junior clerk of the Viceroy's yamen writes in the register, with a small brush and total indifference: 英吉利夷人一名，病故，遺物入官 — 'One English barbarian, died of illness, effects confiscated to the state.'

**中文**

北上的路收走了你最後一點氣力：運河糧船上的熱病，或大沽的海風，或通州城外客棧裏走偏了的一刀。

公行把你那口箱子輾轉三手不義之手送回英倫。藍玻璃瓶無恙——玻璃總是無恙的——擺在倫敦客廳，空着，慢慢過時。

總督衙門一名小書吏，以蠅頭小楷、全然無動於衷地在冊子上寫：英吉利夷人一名，病故，遺物入官。

**Historical note · 史註**：Historical note: the Grand Canal and northern roads killed travelers of all nations in the eighteenth century. For Europeans in China, distance was the deadliest customs barrier of all.

**史註（中）**：史註：十八世紀，運河與北道吞噬各國行旅。對在華歐人而言，路途本身，便是最兇險的一道海關。

| # | 選項 English | 中文 | 提示 | 代價 | 效果 diff | 目的地 |
|---|---|---|---|---|---|---|
| 1 | Return to the beginning | 從頭再來 |  |  |  | `restart` |

### 3.27 `restart` —  · 

設定：有進場效果 onEnter

進場效果：

```
raw: resetGame()
```

場景共 27 個、選項共 57 個。

## 4 · 路上事件 6 個（2026-10-27）

（盜匪事件按 `muskets` 有兩個版本，故下表共 7 個版本。）

由 `template.html` 的 `EVENTS` 與 `journey()` 定義；海路 1 個事件，運河與陸路各 2 個。

### `On the Road · Inspection` · 路上 · 驗訖（sea／canal／mule）

**English**

At a river station, customs soldiers open every case. A corporal discovers the silver snuffbox and holds it up to the light like a magistrate holding evidence.

'Tribute is for the Emperor,' he says, weighing the box in his palm.

**中文**

河站之上，關兵開箱逐一驗看。一名什長搜出銀鼻煙盒，高舉向光，如官老爺高舉證物。

「貢物乃呈御之物，」他說，掌心掂量着那盒子。

| # | 選項 | 中文 | 代價 | 效果 |
|---|---|---|---|---|
| 1 | Explain it is listed in the imperial rolls already | 出示貢冊：此物已經在冊 |  | face +6 |
| 2 | 'Consult the Emperor's own generosity' — 60 taels | 「請他體仰聖上寬仁」——六十両 | 60 taels |  |
| 3 | Let him keep it | 由他拿去 |  |  |

### `On the Road · Dinner` · 路上 · 應酬（sea／canal／mule）

**English**

A deputy from the Board of Revenue invites you to dinner: forty dishes, two wines, and three hours of questions about the English Parliament answered in careful parables.

He leaves meaningfully early. The bill, of course, is yours.

**中文**

戶部一位員外郎設宴相邀：四十道菜，兩種酒，三個時辰關於英倫議院的問題——你以謹慎的譬喻一一作答。

他早早地、意味深長地離席。帳，自然歸你。

| # | 選項 | 中文 | 代價 | 效果 |
|---|---|---|---|---|
| 1 | Pay gladly — the acquaintance is worth it | 欣然付帳——交情值得 | 40 taels | face +12 |
| 2 | Cough, plead poverty, eat the Peking duck anyway | 咳嗽，哭窮，烤鴨照吃 |  | face -8 |

### `On the Passage` · 海上 · 風浪（sea）

**English**

The Indiaman climbs the swell off the Shandong headlands. The Bo Hai lives up to its reputation: green water, grey sky, and a helmsman who sings to the Sea-Mother at the top of his voice.

The vase-case shifts in the hold. You must decide what a trader is for.

**中文**

大船越山東海岬，登臨怒濤。渤海果名不虛傳：綠水、灰天，舵工扯着嗓子向海神娘娘唱願。

瓶箱在艙底移動。你須掂一掂，商人是為何物所設。

| # | 選項 | 中文 | 代價 | 效果 |
|---|---|---|---|---|
| 1 | Lash the cargo and take the deck till dawn | 親縛貨箱，守艙到天明 |  | face +8, health -18 |
| 2 | Pay sailors hazard pay — 60 taels | 付水手險銀——六十両 | 60 taels | health -4 |

### `On the Road · The Wall` · 路上 · 望長城（sea／canal／mule）

**English**

Past Tungchow the land folds up, and for one afternoon the Great Wall runs beside the road — grey, endless, and utterly indifferent to your business.

Even your muleteers are silent. Some things the Celestial Empire does not explain to strangers.

**中文**

過通州，地勢拔起，有一個下午，長城與官道並行——灰色、無盡，對你的買賣漠不關心。

連你的騾夫也噤聲。有些事物，天朝不向外人解釋。

| # | 選項 | 中文 | 代價 | 效果 |
|---|---|---|---|---|
| 1 | Stand and look until the light goes | 駐馬而觀，直至暮色四合 |  | face +6, favor +2 |

### `On the Road · Fever` · 路上 · 瘴（sea／canal／mule）

**English**

The damp of the canal country finds the crack in your health that the salt wind left. One morning the cabin wall moves in a way walls should not.

A physician offers willow bark and a bill.

**中文**

水鄉的濕氣，鑽進海風給你留下的裂縫。某日清晨，艙壁晃動，晃得不合牆的本分。

一位醫師送來柳皮藥——和一張帳單。

| # | 選項 | 中文 | 代價 | 效果 |
|---|---|---|---|---|
| 1 | Engage the physician properly — 50 taels | 延醫按方服藥——五十両 | 50 taels | health +22 |
| 2 | Ride it out on tea and stubbornness | 以茶與倔強硬扛 |  | health -26 |

### `On the Road` · 路上 · 盜（canal／mule）

**English**

Locks and toll-bars thicken north of the Yangtze. At a canal-side tea-house, three quiet men join your table, and one compliments your trunk in a way that leaves little to the imagination.

'The road is long,' says their elder, 'and the magistrate far.'

**中文**

過長江而北，閘座稅卡漸密。運河茶棚之下，三個安靜的漢子在你桌旁坐下，其中一位贊你的箱籠，贊得極不客氣。

「路長，」為首者說，「官遠。」

| # | 選項 | 中文 | 代價 | 效果 |
|---|---|---|---|---|
| 1 | Pay the 'road maintenance fee' — 80 taels | 奉上「修路銀」——八十両 | 80 taels |  |
| 2 | Refuse and keep your hand near the sword-cane | 不付——手按杖劍靜坐 |  | face +10, health -22 |

### `On the Road` · 路上 · 盜（canal／mule）

**English**

Locks and toll-bars thicken north of the Yangtze. At a canal-side tea-house, three quiet men join your table, and one compliments your trunk in a way that leaves little to the imagination.

Their elder's gaze finds the musket cases in your baggage, and stops there.

**中文**

過長江而北，閘座稅卡漸密。運河茶棚之下，三個安靜的漢子在你桌旁坐下，其中一位贊你的箱籠，贊得極不客氣。

為首者的目光，落在你行囊中火槍的箱子上——便停在了那裏。

| # | 選項 | 中文 | 代價 | 效果 |
|---|---|---|---|---|
| 1 | Rest the muskets along the rail, muzzles down | 火槍沿欄架好，槍口向下 |  | face +8 |

## 5 · 自由作答：語氣判讀（2026-10-27）

### 5.1 關鍵詞 `KW`（5 組）

- **humble**（23 個）：humble、modest、admire、kneel、kowtow、tribute、gift、beg、gracious、honour、honor、respect、learn、謙、恭、敬、叩、拜、貢、禮、欽慕、請安、恩
- **flatter**（19 個）：wise、wisdom、magnificent、splendid、celestial、heavenly、dragon、prosper、glory、beautiful、long live、聖明、天朝、皇上、萬歲、盛世、威儀、天恩、宏偉
- **proud**（21 個）：king、kingdom、empire、navy、fleet、powerful、greatest、science、industry、invention、loom、strong、國王、王國、帝國、海軍、艦、船堅、強大、格致、機杼
- **trade**（24 個）：trade、commerce、port、market、merchandise、goods、customs、duty、tariff、profit、store、factory、equal、貿易、通商、商、港、市、貨、稅、銀、互市、等價、棧
- **threat**（15 個）：war、force、threaten、guns、cannon、soldiers、invade、armada、bombard、兵、武、戰、砲、炮、征

### 5.2 反應 `REACT`（7 種）

| 語氣 | English | 中文 | 數值效果 |
|---|---|---|---|
| humble | The interpreter bows: 'Well put, sir.' The Emperor's fan pauses a moment. | 通譯躬身：「說得好。」皇帝的扇子停了一停。 | face +2, favor +4 |
| flatter | A ripple of approval among the mandarins; the Emperor permits himself a small smile. | 大臣間一陣輕微的讚歎；皇帝微露笑意。 | face +1, favor +3 |
| proud | Silence. The Emperor turns the fan once, slowly. | 帳內一靜。皇帝慢慢轉了一下扇子。 | face +8, favor -4 |
| trade | The secretary's brush races; a clerk coughs softly at the word 'equal'. | 書吏疾書；聽到「等價」二字，一個書辦輕輕咳嗽。 | face +6, favor -2 |
| threat | The usher takes half a step forward; the peacock feathers tremble. | 贊禮官上前半步，孔雀翎微顫。 | face -5, favor -10 |
| both | The mandarins write that phrase down twice. | 大臣們把這句話記了兩遍。 | face +6, favor -8 |
| none | Polite nodding. Something is written down. | 禮貌的點頭。有人記了些什麼。 | face +2, favor +1 |

### 5.3 路上作答的反應 `RROAD`（7 種）

- **humble** — EN: Your words are received with polite tea-sipping and one approving grunt. ／ 中: 你的話換來禮貌的呷茶之聲，與一聲嘉許的哼氣。
- **flatter** — EN: Compliments are returned on the spot, doubled in the retelling. ／ 中: 當場回敬恭維，轉述時又添一倍。
- **proud** — EN: Eyebrows rise slowly over the teacups. ／ 中: 茶碗之上，眉毛緩緩揚起。
- **trade** — EN: The ledger man notes every word, twice. ／ 中: 記帳先生把每個字都記下，記了兩遍。
- **threat** — EN: Three men decide they have urgent business elsewhere. ／ 中: 三條漢子忽然想起他處有要緊事。
- **both** — EN: Your phrase is repeated in whispers down the whole table. ／ 中: 你的話被壓低嗓子傳遍了整張桌子。
- **none** — EN: Polite nodding. The tea is refilled. ／ 中: 禮貌的點頭。茶續上了。

（另有動態語氣文字：TONE／BRIDGE／VICEROY／HEARD／YAMEN 等表，寫在 `template.html` 的函數內，不在本清單重複；已於 Godot 版 `lines.gd` 逐字搬運。）

## 6 · 聲音、對白與面板（2026-10-27）

### 6.1 `SPEAK`（5 把聲音）

- **king** — prefs `['en-GB', 'en-US', 'en']`
  - China. Mr Dundas fits out the fleet for Pekin this summer. You wish to ride the same wake, sir, at your own charge?
- **qianlong** — prefs `['zh-CN', 'zh-TW', 'zh-HK', 'zh']`
  - 你便是畫上那英吉利人。平身。朕聞你之膝，不曾習過朕的規矩。
- **eic** — prefs `['en-GB', 'en-US', 'en']`
  - The Company has ten thousand pounds of cargo. What do you offer us, Mr Harlow?
- **viceroy** — prefs `['yue', 'zh-HK', 'yue-HK']`
  - 夷人喺度求見。帶佢入去。
  - 天子唔使外國嘢。不過你一個人北上，危險。有護送，再幫襯下本省啲窮人，去天津就順。
- **peking** — prefs `['en-GB', 'en-US', 'en']`
  - The Board will demand the kowtow. Choose what your conscience can afford.

### 6.2 `SIMVOICE`（7 個角色）

| 角色 | who | whoZh | rate | pitch |
|---|---|---|---|---|
| harlow | Harlow · middle-aged man | 哈洛 · 中年男人 | 0.94 | 0.92 |
| emperor | Qianlong · Mandarin | 乾隆 · 普通話 | 0.84 | 0.76 |
| priest | Poirot · old man | 蒲若 · 老年男人 | 0.76 | 0.72 |
| gloss | Poirot, aside · old man | 蒲若低聲 · 老年男人 | 0.8 | 0.74 |
| yamen | Viceroy · Cantonese | 總督 · 廣東話 | 0.9 | 0.86 |
| pun | Punqua · pidgin English | 潘啟官 · 洋涇濱英文 | 0.86 | 1.08 |
| punYue | Punqua · Cantonese to the Viceroy | 潘啟官 · 廣東話譯給總督 | 0.92 | 1.05 |

### 6.3 `HEAR`（21 場：哪位角色聽見你的話）

- `intro` — The yeoman · 宮門衛士
- `royalCourt` — The King · 英王 · voice=king
- `eic` — The Chairman · 主席 · voice=eic
- `passage` — The captain · 船長
- `canton` — Punqua · 潘啟官
- `viceroy` — The Viceroy · 總督 · voice=viceroy
- `route` — The boat-master · 船戶
- `wharf1` — The boat-master · 船戶
- `wharf2` — The muleteer · 騾夫
- `wharf3` — The pilot · 引水
- `dagu` — The fort captain · 炮臺守將
- `peking` — Father Poirot · 蒲若神父 · voice=peking
- `kowtow` — The commissioner · 禮部委員
- `chengde` — The usher · 贊禮官
- `aud1` — The Emperor · 乾隆皇帝 · voice=qianlong
- `aud2` — The Emperor · 乾隆皇帝 · voice=qianlong
- `aud3` — The Emperor · 乾隆皇帝 · voice=qianlong
- `endA` — The Emperor · 乾隆皇帝 · voice=qianlong
- `endB` — The Emperor · 乾隆皇帝 · voice=qianlong
- `endC` — Father Poirot · 蒲若神父 · voice=peking
- `endD` — The Board · 禮部

### 6.4 面板 `PANELKEY`（11 個）

- `pCourt` → `court`
- `pEIC` → `eic`
- `pShip` → `ship`
- `pFactory` → `factory`
- `pYamen` → `yamen`
- `pForts` → `forts`
- `pGate` → `gate`
- `pHill` → `hill`
- `pTent` → `tent`
- `pRoadC` → `roadCanal`
- `pRoadM` → `roadMule`

## 7 · 參考資料與內嵌連結（2026-10-27）

### `REFS.en`（6 條）

- **Pidgin English 洋涇濱英語** (`pidgin`) — The creole of the Canton trade — from 'business' itself. Chin-chin (greetings), maskee (never mind), makee (to make/do), catchee (to have/get), talkee (to speak), chop-chop (quickly). Spoken on both s…
- **The Macartney Embassy 馬戛爾尼使團 (1793)** (`macartney`) — George, Lord Macartney — the first British embassy to China, sent by George III with gifts (a planetarium, telescopes, clocks, Wedgwood) and requests: more ports, a store-house at Chusan, a resident m…
- **The Amherst Embassy 阿美士德使團 (1816)** (`amherst`) — William Pitt, Lord Amherst — the second embassy. He refused even the one-knee compromise; the court declared the envoy 'ill' and turned the mission away before any audience. The road home led, twenty-…
- **The Canton System 一口通商 (1757–1842)** (`cantonsys`) — All Western trade confined to the single port of Canton, conducted only through licensed Cohong merchants under the Hoppo's eye. Foreigners lived in the Thirteen Factories, the strip outside the walls…
- **The Cohong 公行 · Howqua 伍浩官** (`cohong`) — The guild of monopoly merchants who answered for every foreign ship, debt and sailor. Howqua (Wu Ping-chien) was the richest merchant of the age. Master Punqua of this story is an echo of that world, …
- **The 職貢圖 · Tribute Album** (`zhitu`) — Qing painted albums of 'tribute-bearing peoples' — the empire's visual catalogue of the world, made under the Qianlong court. The Englishman in our portrait: 「英吉利國夷人……國頗富，男子多蓄髮鬚，出行則加大衣，以金鑽合貯鼻煙自隨。」 ric…

### `REFS.zh`（6 條）

- **洋涇濱英語 · Pidgin English** (`pidgin`) — 廣州貿易的混合語——語源正是 business（生意）一詞。chin-chin（請安）、maskee（不礙事）、makee（做）、catchee（有、得）、talkee（講）、chop-chop（快快）。櫃檯兩邊都講，兩邊都不甚誠實地聽懂。…
- **馬戛爾尼使團 · The Macartney Embassy（1793）** (`macartney`) — 喬治・馬戛爾尼勳爵——英國首次遣華使團，奉英王喬治三世之命，攜行星儀、望遠鏡、座鐘、威基伍德瓷器等禮，求添口岸、舟山設棧、京師駐使。乾隆五十八年九月十四日於熱河御前受謁；叩頭之爭以折衷了結——單膝下跪，如見本國之君。所請諸事，一概被拒。…
- **阿美士德使團 · The Amherst Embassy（1816）** (`amherst`) — 威廉・皮特，阿美士德勳爵——第二次遣華使團。連單膝折衷亦拒不行禮；朝廷稱「正使病矣」，未及召見便禮送出境。其歸路，二十四年後直通鴉片戰爭。…
- **一口通商 · The Canton System（1757–1842）** (`cantonsys`) — 西洋商務盡限於廣州一口，行商必由公行，貨稅必過粵海關。夷人止居城外十三行商館一線——不得入城，亦不得入中國。…
- **公行 · 伍浩官 · The Cohong & Howqua** (`cohong`) — 包攬保結、代納貨稅、擔保夷船債務的專利行商行會。浩官（伍秉鑑）為當世首富。本故事之潘啟官，乃取其世之影，非畫其人。…
- **《職貢圖》 · The Tribute Album** (`zhitu`) — 乾隆朝所繪「職貢」各國人物冊——帝國以圖像編目天下。本畫像之英吉利國夷人：「……國頗富，男子多蓄髮鬚，出行則加大衣，以金鑽合貯鼻煙自隨。」富、蓄鬚、好鼻煙與酒。…

### `REFLINKS`（內嵌連結詞）

- en `pidgin`: Pidgin English、pidgin、Chin-chin、maskee、makee、chop-chop、catchee、look-see
- en `macartney`: Lord Macartney、Macartney's people、Macartney
- en `amherst`: Lord Amherst、Amherst
- en `cantonsys`: Canton System
- en `cohong`: the Cohong、Cohong
- en `zhitu`: 職貢圖
- zh `pidgin`: 洋涇濱英語、Chin-chin、Chop-chop、maskee、makee、chop-chop
- zh `macartney`: 馬戛爾尼使團、馬戛爾尼勳爵、馬戛爾尼伯爵、馬戛爾尼
- zh `amherst`: 阿美士德使團、阿美士德
- zh `cantonsys`: 一口通商
- zh `cohong`: 公行
- zh `zhitu`: 《職貢圖》、職貢圖

## 8 · 地圖（2026-10-27）

- 三條路線：`sea`、`canal`、`mule`（SVG 路徑 `#routeSea`、`#routeCanal`、`#routeMule`）
- 九個城市點：廣州、黃埔、虎門、廈門、舟山、吳淞、大沽、北京、熱河
- 十個文字標籤（九城＋長城外）
- 圖層：海、陸、上（sea／coast／river／canal／wall／route／imperial）
- 「3D」按鈕切換傾斜檢視（`setMap3d`）

## 9 · 之後加入的資料（`index.html`，非 `template.html` 原有）

| 日期 | 資料 | 數量 |
|---|---|---|
| 2026-11-03 | 兩個新場景：`countinghouse`（The Counting-House）、`macartneyQuay`（The Ambassador's Word） | 2 場 · +5 個選擇 |
| 2026-11-03 | 場景修訂：`aud1`、`canton`、`dagu`、`kowtow`、`royalCourt`、`wharf1` | +7 個選擇，新增 `simIf`、`companions` |
| 2026-11-03 | 資料表：`HOTSPOTS`（8）、`SECRETS`（6）、`LEDGER_THRESHOLDS`（4）、`ENDING_BANDS`（4）、`STATS`（4）、`TONE_WORDS`（6）、`LOCAL_LINES`（3） | 7 張表 |
| 2026-11-25 | `index.html` 定稿 | 4,358,489 B |

以上資料已匯出到 `recovered/lost-data.json`，並以 `template.recovered.html` 補回原型。

