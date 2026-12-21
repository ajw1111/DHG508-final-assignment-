# The data tables that `template.html` was missing

## `HOTSPOTS`

- **A girl watches you from the window over the stall, counting the coins in her hand. When you look up she goes inside, and does not come back. In London, a face seen twice is a business.** 
- **The pedlar turns his trays of rat-traps over with a professional's boredom. 'Two for a penny, sir — and the Emperor's palace buys a hundred.' He has never been to China. He has priced it.** 
- **The dog in the road is the only creature in the print who is not selling anything. He has read the street and he agrees with it: go north, and keep your hat on.** 
- **Nine directors, and every one of them looking at the same thing: your trunk. They are not deciding whether to help you. They are deciding which of them will be blamed if you are seen on the Indiaman.** 
- **A dray with a nailed-down lid, waiting for a hand that will pay. Everything you own is in carts like this one, and every cart needs a name on a paper.** 
- **The Hindostan is Macartney's flagship, and she is riding at anchor with the embassy's crates on her deck. Every plank of her is a decision somebody in London made about you.** 
- **Eighty-one years old, and the eyes are quick. This is the face the whole of your two years of travel has been pointed at — and it is smaller and more tired than the portraits let on.** 
- **A cushion waits where the Viceroy does not sit. The room has been arranged for a visitor who has not come, and everybody in the hall knows it is not for you.** 

## `SECRETS`

- **Make the Emperor speak first** · 讓皇帝先開口
- **Bow, but do not strike your head** · 跪而不叩首
- **Say a true thing to the ambassador** · 同馬戛爾尼講一句真話
- **Speak Cantonese to a Cantonese man** · 同廣東人講一次廣東話
- **Carry something that is not a gift** · 帶一件不是禮物的東西上船
- **Read the plate before you answer** · 先看畫，再答話

## `LEDGER_THRESHOLDS`

- `favor` — [{"v": 20, "en": "a clerk remembers your name", "zh": "一個書吏記得你個名"}, {"v": 40, "en": "the court will hear you alone", "zh": "朝廷願意單獨聽你講"}, {"v": 70, "en": "the Emperor asks for you by name", "zh": "皇帝會點
- `face` — [{"v": 20, "en": "the hong merchants will deal with you", "zh": "公行肯同你做生意"}, {"v": 45, "en": "a mandarin will hear you to the end", "zh": "有官員肯聽你講完"}, {"v": 70, "en": "the Father Superior counts you a
- `health` — [{"v": 60, "en": "you can still walk the road north", "zh": "你仲行得動北上的路"}, {"v": 30, "en": "the road begins to take its toll", "zh": "路開始要你付代價"}]
- `silver` — [{"v": 1000, "en": "you can buy passage, larder and fees", "zh": "你買得起船腳、糧秣同雜費"}, {"v": 2500, "en": "you can make a hong merchant your creditor", "zh": "你可以叫公行做你債主"}, {"v": 5000, "el": true, "en": "yo

## `ENDING_BANDS`

- **** · 皇帝另眼相看
- **** · 溫旨而已，舊例不改
- **** · 神父事後的感想
- **** · 一道聖裁，僅此而已

## `STATS`

- **聖眷 · Imperial Favor** · 皇帝與朝廷對你的眷顧。聖裁之時，權重為其他一切之兩倍——也是銀兩買不到的東西。謙恭、耐心與禮物能加；狂傲與威脅則減。
- **面子 · Face** · 你在公行、書吏與通譯面前的聲望。面子開的門，銀兩未必開得動；沒有面子的商人，沒有人替他說話。舉止得體與贈禮可增；動氣失言則減。
- **銀兩 · Silver** · 盤纏：船腳、糧秣、禮物與雜費——起手五百両。付不起的選項，點之前已變灰。關吏、伙房、引水人與大海各自要錢；錨地的巨浪還要帶走你留在船上的一成。
- **體力 · Health** · 你的身體：海上的壞血病、大沽的寒風、熱河的高地。傷身的選項，按鈕上會寫明。鮮菜、檸檬汁與安眠都要用銀兩買；體力歸零，行程便止於此處。

## `TONE_WORDS`

- `humble` — ["humble", "humbly", "bow", "bowed", "kneel", "submit", "modest", "servant", "beg", "gracious", "respectfully", "謹", "卑", "恭", "敬", "伏", "叩", "求", "仰", "卑辭"]
- `flatter` — ["flatter", "flattering", "praise", "honour", "honor", "glorious", "magnificent", "admire", "gracious", "恭維", "頌", "仰", "聖", "禮", "賀", "謹", "敬"]
- `proud` — ["proud", "equal", "equally", "refuse", "refused", "insist", "insisted", "demand", "brazen", "rightful", "傲", "平", "等", "不", "不肯", "驕", "理", "辯", "強"]
- `trade` — ["trade", "trading", "goods", "market", "profit", "cargo", "price", "sell", "buy", "merchant", "factory", "cotton", "tea", "silk", "clocks", "telescope", "貿", "貨", "市", "利", "銀", "價", "買", "賣", "絲", "
- `threat` — ["threat", "threaten", "war", "gun", "cannon", "force", "seize", "army", "fight", "burn", "威", "兵", "砲", "強", "奪", "攻", "火", "刀"]
- `none` — []

## `LOCAL_LINES`

- `royalCourt` — {"humble": {"say": "A merchant who asks leave to speak is rarer than he thinks. Speak, Mr Harlow, and tell us what you have come for.", "en": "A merchant who asks leave to speak is rarer than he think
- `viceroy` — {"humble": {"say": "你講得體面。坐低，慢慢講。", "en": "You speak well. Sit down, and take your time.", "interpreter": "大人話：你講得體面，叫你坐低，慢慢講。", "interpreterEn": "His Excellency says you speak well; he tells you to s
- `aud1` — {"humble": {"say": "跪着說話，倒也老實。", "en": "He says that speaking from his knees is at least honest.", "interpreter": "Huang shang, ta gui zhe shuo hua, dao ye lao shi.", "interpreterEn": "Your Majesty, h

