#!/usr/bin/env python3
"""Build assets/packs/ml-core.json — the bundled Malayalam pack.

Each row: (category, malayalam, roman, english, hindi, punjabi, note)
Hindi/Punjabi may be "" for script & grammar cards.

freqRank: survival categories first, so new learners meet the most useful
words first (Mozhi Method #1). Tags link cards to real-world milestones.
Run:  python3 tools/build_pack.py
"""
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "packs" / "ml-core.json"

R = []
def A(cat, ml, pron, en, hi="", pa="", note=""):
    R.append((cat, ml, pron, en, hi, pa, note))

# ---------- vowels ----------
A("Vowel", "അ", "a", "short 'a' (as in 'about')", note="inherent vowel · ക = ka")
A("Vowel", "ആ", "ā", "long 'aa' (father)", note="sign ാ · കാ = kā")
A("Vowel", "ഇ", "i", "short 'i' (sit)", note="sign ി · കി = ki")
A("Vowel", "ഈ", "ī", "long 'ee' (see)", note="sign ീ · കീ = kī")
A("Vowel", "ഉ", "u", "short 'u' (put)", note="sign ു · കു = ku")
A("Vowel", "ഊ", "ū", "long 'oo' (moon)", note="sign ൂ · കൂ = kū")
A("Vowel", "ഋ", "r̥", "'ru' (Sanskrit words)", note="sign ൃ · കൃ = kr̥")
A("Vowel", "എ", "e", "short 'e' (egg)", note="sign െ · കെ = ke")
A("Vowel", "ഏ", "ē", "long 'ē' (café)", note="sign േ · കേ = kē")
A("Vowel", "ഐ", "ai", "'ai' (aisle)", note="sign ൈ · കൈ = kai")
A("Vowel", "ഒ", "o", "short 'o' (pot)", note="sign ൊ · കൊ = ko")
A("Vowel", "ഓ", "ō", "long 'ō' (go)", note="sign ോ · കോ = kō")
A("Vowel", "ഔ", "au", "'au' (cow)", note="sign ൗ · കൗ = kau")

# ---------- consonants ----------
for ml, pr, en, note in [
    ("ക", "ka", "velar 'k' (key)", "ex: കാപ്പി kāppi — coffee"),
    ("ഖ", "kha", "velar, aspirated 'k-h'", "ex: ദുഃഖം duḥkham — sorrow"),
    ("ഗ", "ga", "velar 'g' (go)", "ex: ഗുരു guru — teacher"),
    ("ഘ", "gha", "velar, aspirated 'g-h'", "ex: ഘടികാരം — clock"),
    ("ങ", "ṅa", "velar nasal 'ng'", "mostly in cluster ങ്ങ"),
    ("ച", "ca", "palatal 'ch' (chair)", "ex: ചായ chāya — tea"),
    ("ഛ", "chha", "palatal, aspirated 'ch-h'", "ex: ഛായ chhāya — shade"),
    ("ജ", "ja", "palatal 'j' (jug)", "ex: ജനൽ janal — window"),
    ("ഝ", "jha", "palatal, aspirated 'j-h'", "rare"),
    ("ഞ", "ña", "palatal nasal 'ny'", "ex: ഞാൻ njān — I"),
    ("ട", "ṭa", "retroflex 't' (curl tongue back)", "ex: ടാപ്പ് ṭāppu — tap"),
    ("ഠ", "ṭha", "retroflex, aspirated", "rare"),
    ("ഡ", "ḍa", "retroflex 'd'", "ex: ഡോക്ടർ ḍākṭar — doctor"),
    ("ഢ", "ḍha", "retroflex, aspirated 'd-h'", "rare"),
    ("ണ", "ṇa", "retroflex nasal 'n'", "ex: കണ്ണ് kaṇṇu — eye"),
    ("ത", "ta", "dental 't' (tongue on teeth)", "ex: തല tala — head"),
    ("ഥ", "tha", "dental, aspirated 't-h'", "ex: കഥ katha — story"),
    ("ദ", "da", "dental 'd'", "ex: ദിവസം divasam — day"),
    ("ധ", "dha", "dental, aspirated 'd-h'", "ex: ധനം dhanam — wealth"),
    ("ന", "na", "dental 'n'", "ex: നല്ല nalla — good"),
    ("പ", "pa", "labial 'p'", "ex: പാല് pālu — milk"),
    ("ഫ", "pha", "labial, aspirated 'p-h' / 'f'", "ex: ഫോൺ phōṇ — phone"),
    ("ബ", "ba", "labial 'b'", "ex: ബസ് bas — bus"),
    ("ഭ", "bha", "labial, aspirated 'b-h'", "ex: ഭക്ഷണം — food"),
    ("മ", "ma", "labial 'm'", "ex: മഴ mazha — rain"),
    ("യ", "ya", "'y' (yes)", "ex: യാത്ര yātra — journey"),
    ("ര", "ra", "soft tapped 'r'", "ex: രാത്രി rātri — night"),
    ("ല", "la", "dental 'l'", "ex: ലോകം lōkam — world"),
    ("വ", "va", "'v' / 'w'", "ex: വീട് vīṭu — house"),
    ("ശ", "śa", "'sh' (palatal)", "ex: ശരി śari — okay"),
    ("ഷ", "ṣa", "'sh' (retroflex)", "ex: ഭാഷ bhāṣa — language"),
    ("സ", "sa", "'s'", "ex: സമയം samayam — time"),
    ("ഹ", "ha", "'h'", "ex: ഹൃദയം hr̥dayam — heart"),
    ("ള", "ḷa", "retroflex 'l' (curl tongue)", "ex: വെള്ളം veḷḷam — water"),
    ("ഴ", "zha", "special retroflex glide", "ex: മഴ mazha — rain · see Sound card"),
    ("റ", "ṟa", "hard / alveolar 'r'", "ex: പറ paṟa — say"),
]:
    A("Consonant", ml, pr, en, note=note)

# ---------- chillu ----------
A("Chillu", "ൻ", "-n", "final 'n' (ends a word)", note="ex: അവൻ avan — he")
A("Chillu", "ർ", "-r", "final 'r'", note="ex: അവർ avar — they")
A("Chillu", "ൽ", "-l", "final 'l'", note="ex: വീട്ടിൽ vīṭṭil — in the house")
A("Chillu", "ൾ", "-ḷ", "final retroflex 'ḷ'", note="ex: നിങ്ങൾ niṅṅaḷ — you (pl.)")
A("Chillu", "ൺ", "-ṇ", "final retroflex 'ṇ'", note="rare in everyday words")

# ---------- conjuncts ----------
for ml, pr, en, note in [
    ("ക്ക", "kka", "k + k joined", "ex: എനിക്ക് enikku — to me"),
    ("ണ്ട", "ṇṭa", "ṇ + ṭ joined", "ex: ഉണ്ട് uṇṭu — there is"),
    ("ന്ന", "nna", "n + n joined", "ex: എന്ന് ennu — that / said"),
    ("പ്പ", "ppa", "p + p joined", "ex: കാപ്പി kāppi — coffee"),
    ("ത്ത", "tta", "t + t joined", "ex: പത്ത് pattu — ten"),
    ("ന്ത", "nta", "n + t joined", "ex: എന്ത് entu — what"),
    ("ങ്ങ", "ṅṅa", "ṅ + ṅ joined", "ex: അങ്ങനെ aṅṅane — like that"),
    ("ന്റ", "nṟa", "n + ṟ joined (very common)", "ex: എന്റെ ente — my"),
]:
    A("Conjunct", ml, pr, en, note=note)

# ---------- tricky sounds ----------
A("Sound", "ഴ", "zha", "Curl tongue back toward the roof WITHOUT touching — like 's' in 'measure'.", note="In മഴ (rain), വഴി (way), ഏഴ് (seven). Not ज़ / र / ल.")
A("Sound", "ത · ട · റ", "ta · ṭa · ṟa", "Three 't/r' types: ത on teeth (Hindi त), ട curled back (Hindi ट), റ hard ridge-r.", note="Hindi has the first two; റ (alveolar) is new.")
A("Sound", "കാപ്പി · പത്ത്", "kaap-pi · pat-tu", "Doubled letters are HELD longer and change meaning.", note="കണ്ണ് kaṇṇu (eye) vs കാണ് kāṇ (see).")
A("Sound", "കലം · കാലം", "kalam · kālam", "Vowel LENGTH changes meaning. Hold long vowels.", note="കലം = pot · കാലം = time / season.")
A("Sound", "ള · ല", "ḷa · la", "ള = retroflex L (curl tongue) · ല = plain L.", note="വെള്ളം veḷḷam (water) uses ള.")

# ---------- greetings ----------
A("Greeting", "നമസ്കാരം", "namaskāram", "hello / greetings", "नमस्ते (namaste)", "ਸਤ ਸ੍ਰੀ ਅਕਾਲ (sat srī akāl)", "formal; casual: halō")
A("Greeting", "നന്ദി", "nandi", "thank you", "धन्यवाद (dhanyavād)", "ਧੰਨਵਾਦ (dhannvād)")
A("Greeting", "ദയവായി", "dayavāyi", "please", "कृपया (kripayā)", "ਕਿਰਪਾ ਕਰਕੇ (kirpā karke)")
A("Greeting", "ക്ഷമിക്കണം", "kṣamikkaṇam", "sorry / excuse me", "माफ़ कीजिए (māf kījie)", "ਮਾਫ਼ ਕਰੋ (māf karo)")
A("Greeting", "അതെ", "ate", "yes", "हाँ (hāṁ)", "ਹਾਂ (hāṁ)")
A("Greeting", "അല്ല", "alla", "no (not so)", "नहीं (nahīṁ)", "ਨਹੀਂ (nahīṁ)", "denies identity: 'is not'")
A("Greeting", "ഇല്ല", "illa", "no / there isn't", "नहीं (nahīṁ)", "ਨਹੀਂ (nahīṁ)", "denies existence / having")
A("Greeting", "ശരി", "śari", "okay / fine", "ठीक है (ṭhīk hai)", "ਠੀਕ ਹੈ (ṭhīk hai)")
A("Greeting", "സ്വാഗതം", "svāgatham", "welcome", "स्वागत (svāgat)", "ਜੀ ਆਇਆਂ ਨੂੰ (jī āiāṁ nūṁ)")

# ---------- questions ----------
for ml, pr, en, hi, pa in [
    ("എന്ത്", "entu", "what", "क्या (kyā)", "ਕੀ (kī)"),
    ("എവിടെ", "evide", "where", "कहाँ (kahāṁ)", "ਕਿੱਥੇ (kitthe)"),
    ("എപ്പോൾ", "eppōḷ", "when", "कब (kab)", "ਕਦੋਂ (kadoṁ)"),
    ("ആര്", "āru", "who", "कौन (kaun)", "ਕੌਣ (kauṇ)"),
    ("എന്തുകൊണ്ട്", "entukoṇṭu", "why", "क्यों (kyoṁ)", "ਕਿਉਂ (kiuṁ)"),
    ("എങ്ങനെ", "eṅṅane", "how", "कैसे (kaise)", "ਕਿਵੇਂ (kiveṁ)"),
    ("എത്ര", "etra", "how much / many", "कितना (kitnā)", "ਕਿੰਨਾ (kinnā)"),
    ("ഏത്", "ētu", "which", "कौन सा (kaun sā)", "ਕਿਹੜਾ (kihṛā)"),
]:
    A("Question", ml, pr, en, hi, pa)

# ---------- pronouns ----------
for ml, pr, en, hi, pa in [
    ("ഞാൻ", "njān", "I", "मैं (maiṁ)", "ਮੈਂ (maiṁ)"),
    ("നീ", "nī", "you (informal)", "तू (tū)", "ਤੂੰ (tūṁ)"),
    ("നിങ്ങൾ", "niṅṅaḷ", "you (formal / plural)", "आप (āp)", "ਤੁਸੀਂ (tusīṁ)"),
    ("അവൻ", "avan", "he (informal)", "वह (vah)", "ਉਹ (uh)"),
    ("അവൾ", "avaḷ", "she (informal)", "वह (vah)", "ਉਹ (uh)"),
    ("അവർ", "avar", "they / he-she (polite)", "वे (ve)", "ਉਹ (uh)"),
    ("നമ്മൾ", "nammaḷ", "we (incl. listener)", "हम (ham)", "ਅਸੀਂ (asīṁ)"),
    ("ഞങ്ങൾ", "njaṅṅaḷ", "we (excl. listener)", "हम (ham)", "ਅਸੀਂ (asīṁ)"),
    ("ഇത്", "itu", "this", "यह (yah)", "ਇਹ (ih)"),
    ("അത്", "atu", "that", "वह (vah)", "ਉਹ (uh)"),
]:
    A("Pronoun", ml, pr, en, hi, pa)

# ---------- numbers ----------
for ml, pr, en, hi, pa in [
    ("ഒന്ന്", "onnu", "1", "एक (ek)", "ਇੱਕ (ikk)"),
    ("രണ്ട്", "raṇṭu", "2", "दो (do)", "ਦੋ (do)"),
    ("മൂന്ന്", "mūnnu", "3", "तीन (tīn)", "ਤਿੰਨ (tinn)"),
    ("നാല്", "nālu", "4", "चार (chār)", "ਚਾਰ (chār)"),
    ("അഞ്ച്", "añcu", "5", "पाँच (pāṁc)", "ਪੰਜ (panj)"),
    ("ആറ്", "āṟu", "6", "छह (chah)", "ਛੇ (chhe)"),
    ("ഏഴ്", "ēzhu", "7", "सात (sāt)", "ਸੱਤ (satt)"),
    ("എട്ട്", "eṭṭu", "8", "आठ (āṭh)", "ਅੱਠ (aṭṭh)"),
    ("ഒമ്പത്", "ompatu", "9", "नौ (nau)", "ਨੌਂ (nauṁ)"),
    ("പത്ത്", "pattu", "10", "दस (das)", "ਦਸ (das)"),
    ("പതിനൊന്ന്", "patinonnu", "11", "ग्यारह (gyārah)", "ਗਿਆਰਾਂ (giārāṁ)"),
    ("പന്ത്രണ്ട്", "pantraṇṭu", "12", "बारह (bārah)", "ਬਾਰਾਂ (bārāṁ)"),
    ("പതിമൂന്ന്", "patimūnnu", "13", "तेरह (terah)", "ਤੇਰਾਂ (terāṁ)"),
    ("പതിനാല്", "patinālu", "14", "चौदह (caudah)", "ਚੌਦਾਂ (caudāṁ)"),
    ("പതിനഞ്ച്", "patinañcu", "15", "पंद्रह (pandrah)", "ਪੰਦਰਾਂ (pandrāṁ)"),
    ("പതിനാറ്", "patināṟu", "16", "सोलह (solah)", "ਸੋਲਾਂ (solāṁ)"),
    ("പതിനേഴ്", "patinēzhu", "17", "सत्रह (satrah)", "ਸਤਾਰਾਂ (satārāṁ)"),
    ("പതിനെട്ട്", "patineṭṭu", "18", "अठारह (aṭhārah)", "ਅਠਾਰਾਂ (aṭhārāṁ)"),
    ("പത്തൊമ്പത്", "pattompatu", "19", "उन्नीस (unnīs)", "ਉੱਨੀ (unnī)"),
    ("ഇരുപത്", "irupatu", "20", "बीस (bīs)", "ਵੀਹ (vīh)"),
    ("മുപ്പത്", "muppatu", "30", "तीस (tīs)", "ਤੀਹ (tīh)"),
    ("നാല്പത്", "nālpatu", "40", "चालीस (cālīs)", "ਚਾਲੀ (cālī)"),
    ("അമ്പത്", "ampatu", "50", "पचास (pacās)", "ਪੰਜਾਹ (panjāh)"),
    ("നൂറ്", "nūṟu", "100", "सौ (sau)", "ਸੌ (sau)"),
    ("ആയിരം", "āyiram", "1000", "हज़ार (hazār)", "ਹਜ਼ਾਰ (hazār)"),
]:
    A("Number", ml, pr, en, hi, pa)

# ---------- family ----------
for ml, pr, en, hi, pa in [
    ("അമ്മ", "amma", "mother", "माँ (māṁ)", "ਮਾਂ (māṁ)"),
    ("അച്ഛൻ", "achchan", "father", "पिता (pitā)", "ਪਿਤਾ (pitā)"),
    ("ചേട്ടൻ", "chēṭṭan", "elder brother", "बड़ा भाई (baṛā bhāī)", "ਵੱਡਾ ਭਰਾ (vaḍḍā bharā)"),
    ("അനിയൻ", "aniyan", "younger brother", "छोटा भाई (choṭā bhāī)", "ਛੋਟਾ ਭਰਾ (choṭā bharā)"),
    ("ചേച്ചി", "chēchchi", "elder sister", "बड़ी बहन (baṛī bahan)", "ਵੱਡੀ ਭੈਣ (vaḍḍī bhaiṇ)"),
    ("അനിയത്തി", "aniyatti", "younger sister", "छोटी बहन (choṭī bahan)", "ਛੋਟੀ ਭੈਣ (choṭī bhaiṇ)"),
    ("സഹോദരൻ", "sahōdaran", "brother (general)", "भाई (bhāī)", "ਭਰਾ (bharā)"),
    ("സഹോദരി", "sahōdari", "sister (general)", "बहन (bahan)", "ਭੈਣ (bhaiṇ)"),
    ("മകൻ", "makan", "son", "बेटा (beṭā)", "ਪੁੱਤਰ (puttar)"),
    ("മകൾ", "makaḷ", "daughter", "बेटी (beṭī)", "ਧੀ (dhī)"),
    ("ഭർത്താവ്", "bharttāvu", "husband", "पति (pati)", "ਪਤੀ (patī)"),
    ("ഭാര്യ", "bhārya", "wife", "पत्नी (patnī)", "ਪਤਨੀ (patnī)"),
    ("കുടുംബം", "kuṭumbam", "family", "परिवार (parivār)", "ਪਰਿਵਾਰ (parivār)"),
]:
    A("Family", ml, pr, en, hi, pa)

# ---------- food ----------
for ml, pr, en, hi, pa in [
    ("വെള്ളം", "veḷḷam", "water", "पानी (pānī)", "ਪਾਣੀ (pāṇī)"),
    ("ചോറ്", "chōṟu", "cooked rice", "चावल (cāval)", "ਚੌਲ (caul)"),
    ("അരി", "ari", "raw rice", "चावल (cāval)", "ਚੌਲ (caul)"),
    ("ചായ", "chāya", "tea", "चाय (cāy)", "ਚਾਹ (cāh)"),
    ("കാപ്പി", "kāppi", "coffee", "कॉफ़ी (kŏfī)", "ਕੌਫ਼ੀ (kŏfī)"),
    ("പാല്", "pālu", "milk", "दूध (dūdh)", "ਦੁੱਧ (duddh)"),
    ("ഭക്ഷണം", "bhakṣaṇam", "food", "खाना (khānā)", "ਖਾਣਾ (khāṇā)"),
    ("മീൻ", "mīn", "fish", "मछली (machlī)", "ਮੱਛੀ (machhī)"),
    ("പച്ചക്കറി", "pachchakkaṟi", "vegetable", "सब्ज़ी (sabzī)", "ਸਬਜ਼ੀ (sabzī)"),
    ("മുട്ട", "muṭṭa", "egg", "अंडा (aṇḍā)", "ਆਂਡਾ (āṇḍā)"),
    ("ഇറച്ചി", "iṟachchi", "meat", "मांस (māṁs)", "ਮਾਸ (mās)"),
    ("ദോശ", "dōśa", "dosa (rice crêpe)", "डोसा (ḍosā)", "ਡੋਸਾ (ḍosā)"),
    ("പുട്ട്", "puṭṭu", "puttu (steamed rice cake)", "पुट्टू (puṭṭū)", "ਪੁੱਟੂ (puṭṭū)"),
    ("സാമ്പാർ", "sāmbār", "sambar (lentil stew)", "सांभर (sāmbhar)", "ਸਾਂਬਰ (sāmbar)"),
]:
    A("Food", ml, pr, en, hi, pa)

# ---------- verbs ----------
for ml, pr, en, hi, pa, note in [
    ("പോകുക", "pōkuka", "to go", "जाना (jānā)", "ਜਾਣਾ (jāṇā)", "pōkunnu · pōyi · pōkum"),
    ("വരുക", "varuka", "to come", "आना (ānā)", "ਆਉਣਾ (āuṇā)", "varunnu · vannu · varum"),
    ("കഴിക്കുക", "kazhikkuka", "to eat", "खाना (khānā)", "ਖਾਣਾ (khāṇā)", "kazhikkunnu · kazhichu"),
    ("കുടിക്കുക", "kuṭikkuka", "to drink", "पीना (pīnā)", "ਪੀਣਾ (pīṇā)", ""),
    ("ചെയ്യുക", "cheyyuka", "to do", "करना (karnā)", "ਕਰਨਾ (karnā)", "cheyyunnu · cheytu"),
    ("വേണം", "vēṇam", "want / need", "चाहिए (cāhie)", "ਚਾਹੀਦਾ (cāhīdā)", "neg: വേണ്ട vēṇḍa"),
    ("തരുക", "taruka", "to give (to me)", "देना (denā)", "ਦੇਣਾ (deṇā)", ""),
    ("എടുക്കുക", "eṭukkuka", "to take", "लेना (lenā)", "ਲੈਣਾ (laiṇā)", ""),
    ("കാണുക", "kāṇuka", "to see", "देखना (dekhnā)", "ਦੇਖਣਾ (dekhṇā)", ""),
    ("അറിയുക", "aṟiyuka", "to know", "जानना (jānnā)", "ਜਾਣਨਾ (jāṇnā)", "aṟiyilla = don't know"),
    ("പറയുക", "paṟayuka", "to speak / say", "बोलना (bolnā)", "ਬੋਲਣਾ (bolṇā)", ""),
    ("ഉറങ്ങുക", "uṟaṅṅuka", "to sleep", "सोना (sonā)", "ਸੌਣਾ (sauṇā)", ""),
    ("ഇരിക്കുക", "irikkuka", "to sit", "बैठना (baiṭhnā)", "ਬੈਠਣਾ (baiṭhṇā)", ""),
    ("നിൽക്കുക", "nilkkuka", "to stand / stop", "खड़ा होना (khaṛā honā)", "ਖੜਨਾ (khaṛnā)", ""),
    ("ഇഷ്ടം", "iṣṭam", "liking (I like)", "पसंद (pasand)", "ਪਸੰਦ (pasand)", "enikku iṣṭam = I like"),
]:
    A("Verb", ml, pr, en, hi, pa, note)

# ---------- time ----------
for ml, pr, en, hi, pa in [
    ("ഇന്ന്", "innu", "today", "आज (āj)", "ਅੱਜ (ajj)"),
    ("നാളെ", "nāḷe", "tomorrow", "कल (kal)", "ਕੱਲ੍ਹ (kallh)"),
    ("ഇന്നലെ", "innale", "yesterday", "कल (kal)", "ਕੱਲ੍ਹ (kallh)"),
    ("ഇപ്പോൾ", "ippōḷ", "now", "अभी (abhī)", "ਹੁਣ (huṇ)"),
    ("ദിവസം", "divasam", "day", "दिन (din)", "ਦਿਨ (din)"),
    ("രാത്രി", "rātri", "night", "रात (rāt)", "ਰਾਤ (rāt)"),
    ("രാവിലെ", "rāvile", "morning", "सुबह (subah)", "ਸਵੇਰ (saver)"),
    ("വൈകുന്നേരം", "vaikunnēram", "evening", "शाम (śām)", "ਸ਼ਾਮ (śām)"),
    ("ഞായറാഴ്ച", "njāyaṟāzhcha", "Sunday", "रविवार (ravivār)", "ਐਤਵਾਰ (aitvār)"),
    ("തിങ്കളാഴ്ച", "tiṅkaḷāzhcha", "Monday", "सोमवार (somvār)", "ਸੋਮਵਾਰ (somvār)"),
    ("ചൊവ്വാഴ്ച", "chovvāzhcha", "Tuesday", "मंगलवार (maṅgalvār)", "ਮੰਗਲਵਾਰ (maṅgalvār)"),
    ("ബുധനാഴ്ച", "budhanāzhcha", "Wednesday", "बुधवार (budhvār)", "ਬੁੱਧਵਾਰ (buddhvār)"),
    ("വ്യാഴാഴ്ച", "vyāzhāzhcha", "Thursday", "गुरुवार (guruvār)", "ਵੀਰਵਾਰ (vīrvār)"),
    ("വെള്ളിയാഴ്ച", "veḷḷiyāzhcha", "Friday", "शुक्रवार (śukravār)", "ਸ਼ੁੱਕਰਵਾਰ (śukkarvār)"),
    ("ശനിയാഴ്ച", "śaniyāzhcha", "Saturday", "शनिवार (śanivār)", "ਸ਼ਨੀਵਾਰ (śanīvār)"),
]:
    A("Time", ml, pr, en, hi, pa)

# ---------- adjectives ----------
for ml, pr, en, hi, pa in [
    ("നല്ല", "nalla", "good", "अच्छा (acchā)", "ਚੰਗਾ (caṅgā)"),
    ("ചീത്ത", "chītta", "bad", "बुरा (burā)", "ਮਾੜਾ (māṛā)"),
    ("വലിയ", "valiya", "big", "बड़ा (baṛā)", "ਵੱਡਾ (vaḍḍā)"),
    ("ചെറിയ", "cheṟiya", "small", "छोटा (choṭā)", "ਛੋਟਾ (choṭā)"),
    ("ചൂട്", "chūṭu", "hot / heat", "गरम (garam)", "ਗਰਮ (garam)"),
    ("തണുപ്പ്", "taṇuppu", "cold", "ठंडा (ṭhaṇḍā)", "ਠੰਡਾ (ṭhaṇḍā)"),
    ("പുതിയ", "putiya", "new", "नया (nayā)", "ਨਵਾਂ (navāṁ)"),
    ("പഴയ", "pazhaya", "old", "पुराना (purānā)", "ਪੁਰਾਣਾ (purāṇā)"),
    ("വേഗം", "vēgam", "fast", "तेज़ (tez)", "ਤੇਜ਼ (tez)"),
    ("പതുക്കെ", "patukke", "slow / slowly", "धीमा (dhīmā)", "ਹੌਲੀ (haulī)"),
    ("സുന്ദരം", "sundaram", "beautiful", "सुंदर (sundar)", "ਸੋਹਣਾ (sohṇā)"),
    ("കൂടുതൽ", "kūdutal", "more", "ज़्यादा (zyādā)", "ਜ਼ਿਆਦਾ (ziādā)"),
    ("കുറവ്", "kuṟavu", "less", "कम (kam)", "ਘੱਟ (ghaṭṭ)"),
]:
    A("Adjective", ml, pr, en, hi, pa)

# ---------- places ----------
for ml, pr, en, hi, pa in [
    ("വീട്", "vīṭu", "house / home", "घर (ghar)", "ਘਰ (ghar)"),
    ("കട", "kaṭa", "shop", "दुकान (dukān)", "ਦੁਕਾਨ (dukān)"),
    ("റോഡ്", "rōḍ", "road", "सड़क (saṛak)", "ਸੜਕ (saṛak)"),
    ("ആശുപത്രി", "āśupatri", "hospital", "अस्पताल (aspatāl)", "ਹਸਪਤਾਲ (haspatāl)"),
    ("സ്കൂൾ", "skūḷ", "school", "स्कूल (skūl)", "ਸਕੂਲ (sakūl)"),
    ("സ്റ്റേഷൻ", "sṭēṣan", "station", "स्टेशन (sṭeśan)", "ਸਟੇਸ਼ਨ (saṭeśan)"),
    ("മാർക്കറ്റ്", "mārkeṭ", "market", "बाज़ार (bāzār)", "ਬਜ਼ਾਰ (bazār)"),
    ("ഇടത്", "iṭatu", "left", "बायाँ (bāyāṁ)", "ਖੱਬੇ (khabbe)"),
    ("വലത്", "valatu", "right", "दायाँ (dāyāṁ)", "ਸੱਜੇ (sajje)"),
    ("അടുത്ത്", "aṭuttu", "near", "पास (pās)", "ਨੇੜੇ (neṛe)"),
    ("ദൂരെ", "dūre", "far", "दूर (dūr)", "ਦੂਰ (dūr)"),
    ("ഇവിടെ", "ivide", "here", "यहाँ (yahāṁ)", "ਇੱਥੇ (itthe)"),
    ("അവിടെ", "avide", "there", "वहाँ (vahāṁ)", "ਉੱਥੇ (utthe)"),
    ("നേരെ", "nēre", "straight", "सीधा (sīdhā)", "ਸਿੱਧਾ (siddhā)"),
]:
    A("Place", ml, pr, en, hi, pa)

# ---------- body ----------
for ml, pr, en, hi, pa in [
    ("തല", "tala", "head", "सिर (sir)", "ਸਿਰ (sir)"),
    ("കണ്ണ്", "kaṇṇu", "eye", "आँख (āṁkh)", "ਅੱਖ (akkh)"),
    ("മൂക്ക്", "mūkku", "nose", "नाक (nāk)", "ਨੱਕ (nakk)"),
    ("വായ്", "vāy", "mouth", "मुँह (muṁh)", "ਮੂੰਹ (mūṁh)"),
    ("ചെവി", "chevi", "ear", "कान (kān)", "ਕੰਨ (kann)"),
    ("കൈ", "kai", "hand", "हाथ (hāth)", "ਹੱਥ (hatth)"),
    ("കാല്", "kālu", "leg / foot", "पैर (pair)", "ਲੱਤ / ਪੈਰ (latt / pair)"),
    ("വയറ്", "vayaṟu", "stomach", "पेट (peṭ)", "ਪੇਟ (peṭ)"),
    ("മുടി", "muṭi", "hair", "बाल (bāl)", "ਵਾਲ (vāl)"),
    ("പല്ല്", "pallu", "tooth", "दाँत (dāṁt)", "ਦੰਦ (dand)"),
]:
    A("Body", ml, pr, en, hi, pa)

# ---------- shopping ----------
A("Shopping", "ഇത് എത്രയാണ്?", "itu etrayāṇu?", "How much is this?", "यह कितने का है? (yah kitne kā hai?)", "ਇਹ ਕਿੰਨੇ ਦਾ ਹੈ? (ih kinne dā hai?)", "casual: ഇത് എത്രയാ?")
A("Shopping", "വിലകൂടുതലാണ്", "vila kūdutalāṇu", "(It's) too expensive", "बहुत महँगा है (bahut mahaṅgā hai)", "ਬਹੁਤ ਮਹਿੰਗਾ ਹੈ (bahut mahiṅgā hai)")
A("Shopping", "എനിക്ക് ഇത് വേണം", "enikku itu vēṇam", "I want this", "मुझे यह चाहिए (mujhe yah cāhie)", "ਮੈਨੂੰ ਇਹ ਚਾਹੀਦਾ ਹੈ (mainūṁ ih cāhīdā hai)")
A("Shopping", "എനിക്ക് തരൂ", "enikku tarū", "Give me", "मुझे दीजिए (mujhe dījie)", "ਮੈਨੂੰ ਦਿਓ (mainūṁ dio)")
A("Shopping", "വില കുറയ്ക്കാമോ?", "vila kuṟaykkāmō?", "Can you reduce the price?", "दाम कम कीजिए (dām kam kījie)", "ਕੀਮਤ ਘਟਾਓ (kīmat ghaṭāo)")
A("Shopping", "പണം", "paṇam", "money", "पैसा (paisā)", "ਪੈਸਾ (paisā)")

# ---------- travel ----------
A("Travel", "[സ്ഥലം] എവിടെയാണ്?", "[…] evideyāṇu?", "Where is [place]? — universal pattern", "[स्थान] कहाँ है?", "[ਥਾਂ] ਕਿੱਥੇ ਹੈ?", "add any noun: കട എവിടെയാണ്?")
A("Travel", "ബസ് സ്റ്റാൻഡ് എവിടെയാണ്?", "bas sṭāṇḍ evideyāṇu?", "Where is the bus stand?", "बस अड्डा कहाँ है? (bas aḍḍā kahāṁ hai?)", "ਬੱਸ ਅੱਡਾ ਕਿੱਥੇ ਹੈ? (bass aḍḍā kitthe hai?)")
A("Travel", "എനിക്ക് ___ പോകണം", "enikku ___ pōkaṇam", "I want to go to ___", "मुझे ___ जाना है (mujhe ___ jānā hai)", "ਮੈਨੂੰ ___ ਜਾਣਾ ਹੈ (mainūṁ ___ jāṇā hai)")
A("Travel", "ഇവിടെ നിർത്തൂ", "ivide nirthū", "Stop here", "यहाँ रोकिए (yahāṁ rokie)", "ਇੱਥੇ ਰੋਕੋ (itthe roko)")
A("Travel", "എത്ര ദൂരം?", "etra dūram?", "How far?", "कितनी दूर? (kitnī dūr?)", "ਕਿੰਨੀ ਦੂਰ? (kinnī dūr?)")
A("Travel", "ടോയ്‌ലറ്റ് എവിടെയാണ്?", "ṭoilaṭ evideyāṇu?", "Where is the toilet?", "शौचालय कहाँ है? (śaucālay kahāṁ hai?)", "ਪਖਾਨਾ ਕਿੱਥੇ ਹੈ? (pakhānā kitthe hai?)")

# ---------- sentences ----------
A("Sentence", "നിങ്ങളുടെ പേര് എന്താണ്?", "niṅṅaḷuṭe pēru entāṇu?", "What is your name?", "आपका नाम क्या है? (āpkā nām kyā hai?)", "ਤੁਹਾਡਾ ਨਾਂ ਕੀ ਹੈ? (tuhāḍā nāṁ kī hai?)")
A("Sentence", "എന്റെ പേര് ___ ആണ്", "ente pēru ___ āṇu", "My name is ___", "मेरा नाम ___ है (merā nām ___ hai)", "ਮੇਰਾ ਨਾਂ ___ ਹੈ (merā nāṁ ___ hai)")
A("Sentence", "എനിക്ക് മനസ്സിലായില്ല", "enikku manassilāyilla", "I don't understand", "मुझे समझ नहीं आया (mujhe samajh nahīṁ āyā)", "ਮੈਨੂੰ ਸਮਝ ਨਹੀਂ ਆਇਆ (mainūṁ samajh nahīṁ āiā)")
A("Sentence", "എനിക്ക് മലയാളം അറിയില്ല", "enikku malayāḷam aṟiyilla", "I don't know Malayalam", "मुझे मलयालम नहीं आती (mujhe malayālam nahīṁ ātī)", "ਮੈਨੂੰ ਮਲਿਆਲਮ ਨਹੀਂ ਆਉਂਦੀ (mainūṁ maliālam nahīṁ āundī)")
A("Sentence", "ദയവായി പതുക്കെ പറയൂ", "dayavāyi patukke paṟayū", "Please speak slowly", "कृपया धीरे बोलिए (kripayā dhīre bolie)", "ਕਿਰਪਾ ਕਰਕੇ ਹੌਲੀ ਬੋਲੋ (kirpā karke haulī bolo)")
A("Sentence", "നിങ്ങൾ എവിടെ നിന്നാണ്?", "niṅṅaḷ evide ninnāṇu?", "Where are you from?", "आप कहाँ से हैं? (āp kahāṁ se haiṁ?)", "ਤੁਸੀਂ ਕਿੱਥੋਂ ਹੋ? (tusīṁ kitthoṁ ho?)")
A("Sentence", "സുഖമാണോ?", "sukhamāṇō?", "How are you?", "कैसे हैं? (kaise haiṁ?)", "ਕਿਵੇਂ ਹੋ? (kiveṁ ho?)", "lit. 'Are you well?'")
A("Sentence", "എനിക്ക് സുഖമാണ്", "enikku sukhamāṇu", "I am fine", "मैं ठीक हूँ (maiṁ ṭhīk hūṁ)", "ਮੈਂ ਠੀਕ ਹਾਂ (maiṁ ṭhīk hāṁ)")

# ---------- grammar (optional, last) ----------
for ml, pr, en, note in [
    ("ഞാൻ ഭക്ഷണം കഴിച്ചു", "njān bhakṣaṇam kazhichu", "Word order = Subject–Object–Verb. Lit: 'I food ate.'", "Same order as Hindi / Punjabi."),
    ("പോകുന്നു", "pōkunnu", "PRESENT = stem + -ഉന്നു (-unnu). Same form for every person!", "വരുന്നു = come / coming."),
    ("പോയി", "pōyi", "PAST = stem + -ഇ / -ഉ (stem often changes).", "വന്നു vannu = came · കഴിച്ചു = ate."),
    ("പോകും", "pōkum", "FUTURE = stem + -ഉം (-um).", "വരും varum = will come."),
    ("പോകുന്നില്ല", "pōkunnilla", "NEGATIVE verb = add -ഇല്ല (-illa).", "വന്നില്ല = did not come."),
    ("വരുമോ?", "varumō?", "YES/NO question = add -ഓ (-ō) to the word.", "ശരിയാണോ? = Is it right?"),
    ("വീട്ടിൽ", "vīṭṭil", "'in / at' = suffix -ഇൽ (-il). Endings glue on (no prepositions).", "-ലേക്ക് = to · -ൽ നിന്ന് = from."),
    ("എനിക്ക്", "enikku", "'to / for me' = dative -ന് / -ക്ക്. Used for want, like, have.", "എനിക്ക് വേണം = I want."),
    ("പുസ്തകങ്ങൾ", "pustakaṅṅaḷ", "PLURAL = -കൾ (things) or -മാർ (people).", "അമ്മമാർ = mothers."),
    ("എന്റെ", "ente", "POSSESSION = genitive ending.", "നിന്റെ = your · നമ്മുടെ = our · അവന്റെ = his."),
    ("ഞാൻ ജോൺ ആണ്", "njān jōṇ āṇu", "'to be' (identity) = ആണ് (āṇu). Negative = അല്ല (alla).", "'I am John.'"),
    ("വെള്ളം ഉണ്ട്", "veḷḷam uṇṭu", "'there is / have' = ഉണ്ട് (uṇṭu). Negative = ഇല്ല (illa).", "എനിക്ക് … ഉണ്ട് = I have …"),
    ("എനിക്ക് വെള്ളം വേണം", "enikku veḷḷam vēṇam", "'want' = dative + വേണം. Negative = വേണ്ട.", "'I want water.'"),
    ("നല്ല കുട്ടി", "nalla kuṭṭi", "Adjective comes BEFORE the noun and never changes form.", "No 'a/the'; ഒരു = a / one."),
]:
    A("Grammar", ml, pr, en, note=note)

# ---------- ranking, tags, audio mode ----------
# Lower base = taught earlier. Survival first, script woven in early, grammar last.
BASE = {
    "Greeting": 0, "Sentence": 100, "Question": 200, "Pronoun": 300, "Number": 400,
    "Food": 500, "Shopping": 600, "Travel": 700, "Verb": 800, "Place": 900,
    "Family": 1000, "Time": 1100, "Adjective": 1200, "Body": 1300,
    "Vowel": 150, "Consonant": 1400, "Chillu": 1500, "Conjunct": 1600, "Sound": 1700,
    "Grammar": 9000,
}
MILESTONE = {
    "Greeting": ["milestone:greet"], "Pronoun": ["milestone:greet"],
    "Number": ["milestone:numbers"], "Food": ["milestone:food"],
    "Shopping": ["milestone:shop", "milestone:numbers"], "Travel": ["milestone:travel"],
    "Place": ["milestone:travel"], "Family": ["milestone:family"],
    "Question": ["milestone:chat"], "Sentence": ["milestone:chat"], "Time": ["milestone:chat"],
    "Vowel": ["milestone:read"], "Consonant": ["milestone:read"],
    "Chillu": ["milestone:read"], "Conjunct": ["milestone:read"],
}
SURVIVAL = {"Greeting", "Sentence", "Question", "Pronoun", "Number", "Food", "Shopping", "Travel"}
EXAMPLES = {
    "നമസ്കാരം": [{"ml": "ചേച്ചി, നമസ്കാരം!", "en": "Hello, sister!"}],
    "നന്ദി": [{"ml": "വളരെ നന്ദി!", "en": "Thank you very much!"}],
    "വെള്ളം": [{"ml": "എനിക്ക് വെള്ളം വേണം", "en": "I want water"}],
    "ചായ": [{"ml": "ഒരു ചായ വേണം", "en": "One tea, please"}],
    "എവിടെ": [{"ml": "കട എവിടെ?", "en": "Where is the shop?"}],
    "എത്ര": [{"ml": "ഇത് എത്രയാ?", "en": "How much is this?"}],
    "ശരി": [{"ml": "ശരി, നന്ദി!", "en": "Okay, thanks!"}],
    "വേണം": [{"ml": "എനിക്ക് ചോറ് വേണം", "en": "I want rice"}],
    "ഇവിടെ": [{"ml": "ഇവിടെ നിർത്തൂ", "en": "Stop here"}],
    "വീട്": [{"ml": "എന്റെ വീട് അടുത്താണ്", "en": "My house is near"}],
}

def audio_mode(cat):
    if cat == "Grammar":
        return "ignores"
    return "enhances"  # every card is fully usable silently; audio only helps

cards = []
counters = {}
for i, (cat, ml, pron, en, hi, pa, note) in enumerate(R, start=1):
    counters[cat] = counters.get(cat, 0) + 1
    meanings = {"en": en}
    if hi:
        meanings["hi"] = hi
    if pa:
        meanings["pa"] = pa
    tags = list(MILESTONE.get(cat, []))
    if cat in SURVIVAL:
        tags.append("survival")
    card = {
        "id": i,
        "freqRank": BASE.get(cat, 5000) + counters[cat],
        "category": cat,
        "front": ml,
        "roman": pron,
        "meanings": meanings,
        "audio": f"ml/audio/{i:04d}.wav",
        "audioMode": audio_mode(cat),
        "difficulty": 1 if cat in SURVIVAL else (3 if cat == "Grammar" else 2),
        "tags": tags,
    }
    if note:
        card["note"] = note
    if ml in EXAMPLES:
        card["examples"] = EXAMPLES[ml]
    cards.append(card)

pack = {
    "pack": {
        "id": "ml-core",
        "name": "Malayalam · Core",
        "targetLang": "ml",
        "script": "Malayalam",
        "baseLangs": ["en", "hi", "pa"],
        "version": "1.0.0",
        "cardCount": len(cards),
        "sizeMB": 0.0,
        "audioIncluded": False,
        "license": "CC-BY-SA-4.0",
    },
    "cards": cards,
}
OUT.parent.mkdir(parents=True, exist_ok=True)
text = json.dumps(pack, ensure_ascii=False, indent=1)
pack["pack"]["sizeMB"] = round(len(text.encode("utf-8")) / 1_000_000, 2)
OUT.write_text(json.dumps(pack, ensure_ascii=False, indent=1), encoding="utf-8")
print(f"wrote {OUT.relative_to(ROOT)}: {len(cards)} cards, {pack['pack']['sizeMB']} MB")
by = {}
for c in cards:
    by[c["category"]] = by.get(c["category"], 0) + 1
print("  " + ", ".join(f"{k} {v}" for k, v in by.items()))
