class_name Lines
extends RefCounted
## The words the game supplies on its own: the tone of a free answer, who
## hears it, and what the tent or the yamen says back.  Everything here is
## copied from template.html so the two versions answer in the same voice.

# ------------------------------------------------------- who hears you ----
const HEAR := {
	"intro": {"who": "The yeoman", "whoZh": "宮門衛士"},
	"royalCourt": {"who": "The King", "whoZh": "英王", "voice": "king"},
	"eic": {"who": "The Chairman", "whoZh": "主席", "voice": "eic"},
	"passage": {"who": "The captain", "whoZh": "船長"},
	"canton": {"who": "Punqua", "whoZh": "潘啟官"},
	"viceroy": {"who": "The Viceroy", "whoZh": "總督", "voice": "viceroy"},
	"route": {"who": "The boat-master", "whoZh": "船戶"},
	"wharf1": {"who": "The boat-master", "whoZh": "船戶"},
	"wharf2": {"who": "The muleteer", "whoZh": "騾夫"},
	"wharf3": {"who": "The pilot", "whoZh": "引水"},
	"dagu": {"who": "The fort captain", "whoZh": "炮臺守將"},
	"peking": {"who": "Father Poirot", "whoZh": "蒲若神父", "voice": "peking"},
	"kowtow": {"who": "The commissioner", "whoZh": "禮部委員"},
	"chengde": {"who": "The usher", "whoZh": "贊禮官"},
	"aud1": {"who": "The Emperor", "whoZh": "乾隆皇帝", "voice": "qianlong"},
	"aud2": {"who": "The Emperor", "whoZh": "乾隆皇帝", "voice": "qianlong"},
	"aud3": {"who": "The Emperor", "whoZh": "乾隆皇帝", "voice": "qianlong"},
	"endA": {"who": "The Emperor", "whoZh": "乾隆皇帝", "voice": "qianlong"},
	"endB": {"who": "The Emperor", "whoZh": "乾隆皇帝", "voice": "qianlong"},
	"endC": {"who": "Father Poirot", "whoZh": "蒲若神父", "voice": "peking"},
	"endD": {"who": "The Board", "whoZh": "禮部"},
}

# --------------------------------------------------------- your tone ------
const TONE := {
	"humble": {
		"en": "{who} repeats your words slowly: \"{q}\".\n\n'Taken as humility,' he says. 'The next door opens on that reading, and on no other.'",
		"zh": "{whoZh}把你的話慢慢複述：「{q}」。\n\n「以此為謙。」他說。「下一道門，只按這個讀法打開。」",
		"echoEn": "Because you said \"{q}\", they treat you as a humble man. What follows is the consequence of that sentence.",
		"echoZh": "因你說了「{q}」，眾人視你為謙者。此後情節，皆由這一句接上。",
	},
	"flatter": {
		"en": "{who} lets the compliment hang: \"{q}\".\n\n'Pretty,' he says. 'We will see whether the next room believes it.'",
		"zh": "{whoZh}讓這句恭維停在半空：「{q}」。\n\n「說得漂亮。」他說。「下一間屋子信不信，尚待分曉。」",
		"echoEn": "Your praise — \"{q}\" — is what they carry into the next scene. The plot answers the compliment, not a different story.",
		"echoZh": "你的頌詞——「{q}」——被帶進下一幕。情節答的是這句恭維，不是另一個故事。",
	},
	"proud": {
		"en": "Silence. Then {who} repeats it, colder: \"{q}\".\n\n'That pride walks in ahead of you. The next scene has already heard it.'",
		"zh": "一靜。然後{whoZh}更冷地複述：「{q}」。\n\n「這點傲氣走在你前面。下一幕已經聽見了。」",
		"echoEn": "You would not unsay \"{q}\". The next scene treats you as the man who meant it.",
		"echoZh": "你不肯收回「{q}」。下一幕把你當作說得出這句話的人。",
	},
	"trade": {
		"en": "{who} has the commercial sentence written down: \"{q}\".\n\n'Then the next room is a ledger, not a salon. They will answer the trade, word for word.'",
		"zh": "{whoZh}命人把這句生意話記下來：「{q}」。\n\n「那麼下一間是帳房，不是客廳。他們會逐字答你的買賣。」",
		"echoEn": "The ledger still shows what you asked: \"{q}\". The next scene is the answer to that bargain.",
		"echoZh": "帳上還留着你所求的：「{q}」。下一幕，便是對這筆買賣的答覆。",
	},
	"threat": {
		"en": "The room stiffens. {who} does not raise his voice: \"{q}\".\n\n'Put that sentence away, or the next door closes on it.'",
		"zh": "滿座一緊。{whoZh}並不提高聲音：「{q}」。\n\n「把這句收起來，否則下一道門就為它關上。」",
		"echoEn": "They have not forgotten the threat: \"{q}\". The next scene is colder because of it.",
		"echoZh": "他們沒有忘記那句恫嚇：「{q}」。下一幕因此更冷。",
	},
	"both": {
		"en": "{who} has it copied twice — trade and threat in one breath: \"{q}\".\n\n'The next scene will have to answer both halves. You said them together.'",
		"zh": "{whoZh}把這句話抄了兩遍——買賣與恫嚇，同一口氣：「{q}」。\n\n「下一幕得同時答這兩半。是你把牠們說在一起的。」",
		"echoEn": "Both halves of \"{q}\" are still on the table. The next scene answers the bargain and the threat together.",
		"echoZh": "「{q}」的兩半還在桌上。下一幕同時答這筆買賣與這句恫嚇。",
	},
	"none": {
		"en": "{who} has the line read back, and does not smile: \"{q}\".\n\n'I am not sure what you meant. The next scene will make you mean it.'",
		"zh": "{whoZh}命人把這句話讀回來，並不笑：「{q}」。\n\n「我還不確定你想說什麼。下一幕會要你把意思說死。」",
		"echoEn": "Your words — \"{q}\" — were written down without a label. The next scene proceeds from that exact sentence.",
		"echoZh": "你的話——「{q}」——被原句記下，未加評語。下一幕就從這一句接下去。",
	},
}

const RROAD := {
	"humble": {"en": "Your words are received with polite tea-sipping and one approving grunt.", "zh": "你的話換來禮貌的呷茶之聲，與一聲嘉許的哼氣。"},
	"flatter": {"en": "Compliments are returned on the spot, doubled in the retelling.", "zh": "當場回敬恭維，轉述時又添一倍。"},
	"proud": {"en": "Eyebrows rise slowly over the teacups.", "zh": "茶碗之上，眉毛緩緩揚起。"},
	"trade": {"en": "The ledger man notes every word, twice.", "zh": "記帳先生把每個字都記下，記了兩遍。"},
	"threat": {"en": "Three men decide they have urgent business elsewhere.", "zh": "三條漢子忽然想起他處有要緊事。"},
	"both": {"en": "Your phrase is repeated in whispers down the whole table.", "zh": "你的話被壓低嗓子傳遍了整張桌子。"},
	"none": {"en": "Polite nodding. The tea is refilled.", "zh": "禮貌的點頭。茶續上了。"},
}

# ------------------------------------------------- where the words lead ----
## The bridges say why the next scene follows from this very sentence.
const BRIDGE := {
	"royalCourt": {
		"humble": {
			"en": "The King sets down his chocolate and repeats you: \"{q}\".\n\n'A modest tongue. Dundas — take him to East India House. Hear the offer, and do not make a fool of a man who knows his place.'\n\nThe next door is the Company's.",
			"zh": "英王放下朱古力，把你的話複述一遍：「{q}」。\n\n「言辭謙抑。鄧達斯——帶他去東印度會館。聽他的獻議，不必作弄一個知道自己位子的人。」\n\n下一道門，是公司的門。",
		},
		"proud": {
			"en": "The King lifts an eyebrow. \"{q}.\" 'Bold, for a man not on the list. East India House will test whether that boldness is cargo, or only noise.'",
			"zh": "英王揚眉。「{q}」。不在名冊上的人，倒敢說這種話。東印度會館會試一試，這膽氣是貨，還是空響。",
		},
		"trade": {
			"en": "\"{q},\" the King says. 'Then it is not my chocolate-table that must answer you. Leadenhall Street keeps the ledger. Go and offer them something they can count.'",
			"zh": "「{q}」。英王說。「那麼該答你的，不是我這張朱古力桌子。律倫街管帳。去，給他們一件數得出的東西。」",
		},
		"threat": {
			"en": "The yeomen stiffen. The King does not raise his voice. \"{q}.\" 'England does not threaten from my wainscot. Put that sentence away before the Company, or you will not reach China.'",
			"zh": "衛士一緊。英王並不提高聲音。「{q}」。英國不在這面牆板前恫嚇。這句話，你到公司之前收起來；否則你到不了中國。",
		},
		"both": {
			"en": "Dundas writes it twice. The King says only: \"{q}.\" 'Trade and a threat in one breath. East India House is your next room, and they will answer both.'",
			"zh": "鄧達斯把這句話記了兩遍。英王只說：「{q}」。一句話裏又是買賣又是恫嚇。下一間是東印度會館，他們兩半都要答。",
		},
		"flatter": {
			"en": "The King smiles into his cup. \"{q}.\" 'Prettily said. Flattery opens my door. It will not open the Company's. Go and mean something they can count.'",
			"zh": "英王對着杯子微笑。「{q}」。說得漂亮。恭維開得了我的門，開不了公司的門。去，說一件他們數得出的東西。",
		},
		"none": {
			"en": "The King has the line read back: \"{q}.\" 'I do not know what you meant. East India House will ask you to mean it. Go.'",
			"zh": "英王命人把這句話讀回來：「{q}」。他不蹙眉，也不笑。「我不知道你想說什麼。東印度會館會要你說清楚。去吧。」",
		},
	},
	"aud1": {
		"humble": {
			"en": "The Emperor repeats your first words, almost kindly: \"{q}\".\n\n'A small tongue. Good. Now tell me where that small kingdom sits, and what its King wants — the question follows from the sentence you just spoke.'",
			"zh": "皇帝幾乎和氣地把你的第一句話複述：「{q}」。\n\n「小聲。好。現在告訴朕，那個小國在何處，它的王想要什麼——下一問，就從你剛說的這句接出來。」",
		},
		"proud": {
			"en": "The dry chuckle stops. The Emperor says your words back to the tent: \"{q}\".\n\n'Pride, in the first breath. Then you will tell me where England is, and whether this pride is a fleet or a habit.'",
			"zh": "乾笑停了。皇帝把你的話送回帳中：「{q}」。\n\n「第一口氣便是傲。那麼你要告訴朕，英吉利在何處，這傲是一支艦隊，還是一種習慣。」",
		},
		"trade": {
			"en": "The secretary's brush is already moving. The Emperor says: \"{q}\".\n\n'So the first word was merchandise. The next question is still England — where it lies, and what the merchandise is for.'",
			"zh": "書吏的筆已經在動。皇帝說：「{q}」。\n\n「第一句便是貨。下一問仍是英吉利——它在何處，這貨又是為了什麼。」",
		},
		"threat": {
			"en": "The peacock feathers tremble. The Emperor does not look away. \"{q}\".\n\n'You bring a threat into a birthday tent. Answer the next question carefully: where is England, and what does your King want, that he sends such a sentence?'",
			"zh": "孔雀翎微顫。皇帝並不移開目光。「{q}」。\n\n「你把恫嚇帶進萬壽的帳。下一問要小心答：英吉利在何處，你王遣這樣一句話來，究竟何求？」",
		},
		"both": {
			"en": "He has it written twice. \"{q}\".\n\n'Trade and steel in one mouthful. The next question will separate them: where is England, and which half did your King intend?'",
			"zh": "他命人記了兩遍。「{q}」。\n\n「買賣與刀兵，同一口。下一問會把牠們拆開：英吉利在何處，你王要的是哪一半？」",
		},
		"flatter": {
			"en": "A small smile. \"{q}\".\n\n'You praise first. Everyone does. The next question is not praise. Where is England, and what does the praise conceal?'",
			"zh": "微微一笑。「{q}」。\n\n「你先頌。人人都先頌。下一問不是頌。英吉利在何處，這頌詞底下藏着什麼？」",
		},
		"none": {
			"en": "He turns the fan once. \"{q}\".\n\n'I did not hear a meaning. You will supply one. The next question is England — answer it with the same mouth.'",
			"zh": "他轉了一下扇子。「{q}」。\n\n「朕沒有聽見意思。你來補上。下一問是英吉利——用同一張口答。」",
		},
	},
	"aud2": {
		"en": "The Emperor holds your answer up to the tent, so that forty mandarins hear the same sentence: \"{q}\".\n\n'Enough geography. The cushion is coming. What you just said will sit beside the vase when you lift it.'",
		"zh": "皇帝把你的答案舉到帳中，讓四十位大臣聽見同一句：「{q}」。\n\n「地理夠了。座墊要上來了。你剛剛這句話，會坐在藍瓶旁邊，等你把它捧起。」",
	},
	"aud3": {
		"en": "The Emperor looks from the vase to your mouth. \"{q}\".\n\n'The object and the sentence arrive together. The verdict will name both.'",
		"zh": "皇帝的目光從瓶子移到你的嘴。「{q}」。\n\n「器物與這句話一齊到了。聖裁會同時點牠們的名。」",
	},
	"viceroy": {
		"en": "The Viceroy answers in Cantonese, so the hall can hear which sentence he is answering: \"{q}\".\n\n{line}",
		"zh": "{line}",
	},
}

## The Viceroy's Cantonese for each reading of your words.
const VICEROY := {
	"humble": "總督用廣東話慢慢重複你句：「{q}」。\n\n「咁就啱。識得讓，北上就順。護送我安排。」",
	"proud": "總督面色一沉，用廣東話丟返句你：「{q}」。\n\n「喺我衙門講呢啲？你再傲，條路我唔保。」",
	"trade": "總督叫書吏把你句生意話記低：「{q}」。\n\n「做生意就做生意。捐少少，我先批你北上。」",
	"threat": "滿堂一靜。總督唔提高聲，廣東話好慢：「{q}」。\n\n「嚇我？你收聲。否則你出唔到廣州。」",
	"both": "總督叫人記兩遍，廣東話：「{q}」。\n\n「又話買賣，又帶兇。兩樣我都聽到。下一幕你自己揀。」",
	"flatter": "總督笑一笑，廣東話：「{q}」。\n\n「嘴巴甜。甜唔當銀。北上之前，你仲要俾到數。」",
	"none": "總督皺眉，叫通事讀返你句：「{q}」。\n\n「我聽唔明你想點。講清楚，先有護送。」",
}

# ------------------------------------------------- the tent hears back ----
const HEARD := {
	"humble": {"say": "朕聽見了。謙，朕認得。", "zh": "朕聽見了。謙，朕認得。", "en": "I heard him. Humility — I know it.", "gloss": "He says he heard you. He takes it for humility."},
	"flatter": {"say": "頌詞朕聽過很多。下一句要實。", "zh": "頌詞朕聽過很多。下一句要實。", "en": "I have heard much praise. The next sentence must be solid.", "gloss": "He has heard enough praise. The next sentence must be solid."},
	"proud": {"say": "傲。第一口氣便是傲。", "zh": "傲。第一口氣便是傲。", "en": "Pride. The first breath was pride.", "gloss": "He says the first breath was pride."},
	"trade": {"say": "第一句便是貨。朕記下了。", "zh": "第一句便是貨。朕記下了。", "en": "The first word was merchandise. I have noted it.", "gloss": "He says the first word was merchandise, and he has noted it."},
	"threat": {"say": "恫嚇，帶進萬壽的帳。好大的膽。", "zh": "恫嚇，帶進萬壽的帳。好大的膽。", "en": "A threat, in a birthday tent. Bold.", "gloss": "He says you brought a threat into a birthday tent."},
	"both": {"say": "買賣與刀兵，同一口。朕都聽見了。", "zh": "買賣與刀兵，同一口。朕都聽見了。", "en": "Trade and steel in one mouth. I heard both.", "gloss": "He heard both the bargain and the threat."},
	"none": {"say": "朕沒有聽見意思。讓他補上。", "zh": "朕沒有聽見意思。讓他補上。", "en": "I did not hear a meaning. Let him supply one.", "gloss": "He did not hear a meaning. He wants you to supply one."},
}

const YAMEN := {
	"humble": {"say": "咁就啱。識得讓，北上就順。", "zh": "咁就啱。識得讓，北上就順。", "pidgin": "He say: you humble, number one. North road can do."},
	"flatter": {"say": "嘴巴甜。甜唔當銀。", "zh": "嘴巴甜。甜唔當銀。", "pidgin": "He say mouth sweet. Sweet no same silver."},
	"proud": {"say": "喺我衙門講呢啲？你再傲，條路我唔保。", "zh": "喺我衙門講呢啲？你再傲，條路我唔保。", "pidgin": "He say: you too proud in my yamen. Road he no guarantee."},
	"trade": {"say": "做生意就做生意。捐少少，我先批你北上。", "zh": "做生意就做生意。捐少少，我先批你北上。", "pidgin": "He say: trade is trade. You pay-ee little, then he chop north road."},
	"threat": {"say": "嚇我？你收聲。否則你出唔到廣州。", "zh": "嚇我？你收聲。否則你出唔到廣州。", "pidgin": "He say: you threaten him? Shut mouth, or no leave Canton."},
	"both": {"say": "又話買賣，又帶兇。兩樣我都聽到。", "zh": "又話買賣，又帶兇。兩樣我都聽到。", "pidgin": "He hear-ee trade, also hear-ee threat. Two piece he savee."},
	"none": {"say": "我聽唔明你想點。講清楚，先有護送。", "zh": "我聽唔明你想點。講清楚，先有護送。", "pidgin": "He no savee what you want. You talkee clear, then have escort."},
}

# --------------------------------------------- Poirot and Punqua translate ----
const PRIEST_ZH := {
	"humble": "他的意思是謙。", "flatter": "他的意思是頌。", "proud": "他的意思是傲。",
	"trade": "他的意思是要通商。", "threat": "他的話帶着恫嚇。",
	"both": "他又要通商，又帶恫嚇。", "none": "他的意思，我還不十分確定。",
}
const PRIEST_EN := {
	"humble": "He means to be humble.", "flatter": "He means to praise.", "proud": "He means to be proud.",
	"trade": "He wants trade.", "threat": "There is a threat in it.",
	"both": "He wants trade, and he threatens.", "none": "I am not yet sure what he means.",
}
const PRIEST_PY := {
	"humble": "Ta de yi si shi qian.", "flatter": "Ta de yi si shi song.", "proud": "Ta de yi si shi ao.",
	"trade": "Ta yao tong shang.", "threat": "Ta de hua dai tong he.",
	"both": "Ta yao tong shang, ye dai tong he.", "none": "Ta de yi si, wo hai bu shi fen que ding.",
}

const PUN_YUE := {
	"humble": "大人，呢個夷人話得好謙。", "flatter": "大人，呢個夷人喺度頌你。",
	"proud": "大人，呢個夷人好傲。", "trade": "大人，佢想同我哋做生意。",
	"threat": "大人，佢句話帶惡。", "both": "大人，佢又想做生意，又帶惡。",
	"none": "大人，佢講咗一句，我未聽得晒明。",
}
const PUN_PIDGIN := {
	"humble": "He talkee humble. Number one polite.", "flatter": "He praise-ee you. Mouth too sweet.",
	"proud": "He too proud. No savee place.", "trade": "He want-ee trade. Buy-sell business.",
	"threat": "He talkee bad. Have threat inside.", "both": "He want-ee trade, also have threat.",
	"none": "He talkee one sentence. I no quite savee.",
}

# ------------------------------------------- what your sentence is made of ----
const KW := {
	"humble": ["humble", "modest", "admire", "kneel", "kowtow", "tribute", "gift", "beg", "gracious",
		"honour", "honor", "respect", "learn", "謙", "恭", "敬", "叩", "拜", "貢", "禮", "欽慕", "請安", "恩"],
	"flatter": ["wise", "wisdom", "magnificent", "splendid", "celestial", "heavenly", "dragon", "prosper",
		"glory", "beautiful", "long live", "聖明", "天朝", "皇上", "萬歲", "盛世", "威儀", "天恩", "宏偉"],
	"proud": ["king", "kingdom", "empire", "navy", "fleet", "powerful", "greatest", "science", "industry",
		"invention", "loom", "strong", "國王", "王國", "帝國", "海軍", "艦", "船堅", "強大", "格致", "機杼"],
	"trade": ["trade", "commerce", "port", "market", "merchandise", "goods", "customs", "duty", "tariff",
		"profit", "store", "factory", "equal", "貿易", "通商", "商", "港", "市", "貨", "稅", "銀", "互市", "等價", "棧"],
	"threat": ["war", "force", "threaten", "guns", "cannon", "soldiers", "invade", "armada", "bombard",
		"兵", "武", "戰", "砲", "炮", "征"],
}

## A person answering in their own words: (text, tone) -> the sentence.
static func fill(template_text: String, q: String, who: String = "", who_zh: String = "", line: String = "") -> String:
	return template_text.replace("{q}", q).replace("{whoZh}", who_zh).replace("{who}", who).replace("{line}", line)
