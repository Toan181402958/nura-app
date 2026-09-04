import 'package:flutter/material.dart';
import '../localization/app_translations.dart';

class SleepStory {
  final String id;
  final String categoryKey;
  final Map<String, String> titles;
  final Map<String, String> subtitles;
  final Map<String, String> narrators;
  final int durationMinutes;
  final String icon;
  final List<Color> gradientColors;
  final bool isPremium;
  final String audioUrl;
  final Map<String, List<String>> paragraphsMap;

  const SleepStory({
    required this.id,
    required this.categoryKey,
    required this.titles,
    required this.subtitles,
    required this.narrators,
    required this.durationMinutes,
    required this.icon,
    required this.gradientColors,
    required this.isPremium,
    required this.audioUrl,
    required this.paragraphsMap,
  });

  String title(String lang) => titles[lang] ?? titles['en'] ?? '';
  String subtitle(String lang) => subtitles[lang] ?? subtitles['en'] ?? '';
  String narrator(String lang) => narrators[lang] ?? narrators['en'] ?? '';
  String category(String lang) =>
      AppTranslations.values[lang]?[categoryKey] ?? AppTranslations.values['en']?[categoryKey] ?? categoryKey;
  List<String> paragraphs(String lang) => paragraphsMap[lang] ?? paragraphsMap['en'] ?? [];

  String ttsLanguageCode(String lang) {
    switch (lang) {
      case 'es':
        return 'es-ES';
      case 'zh':
        return 'zh-CN';
      case 'hi':
        return 'hi-IN';
      case 'ja':
        return 'ja-JP';
      case 'ko':
        return 'ko-KR';
      case 'en':
      default:
        return 'en-US';
    }
  }
}

final List<SleepStory> sampleSleepStories = [
  const SleepStory(
    id: "aurora_train",
    categoryKey: "cat_journey_stories",
    durationMinutes: 35,
    icon: "🚂",
    gradientColors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
    isPremium: true,
    audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/thunder.mp3",
    titles: {
      'en': "Night Train to Aurora",
      'es': "Tren Nocturno a la Aurora",
      'zh': "极光夜行列车",
      'hi': "अरोरा की रात की ट्रेन",
      'ja': "オーロラ行き夜行列車",
      'ko': "오로라행 야간열차",
    },
    subtitles: {
      'en': "A scenic railway journey across snowy tundras and glowing polar lights",
      'es': "Un viaje en tren por tundras nevadas y auroras boreales",
      'zh': "穿越白雪皑皑的冻原，领略绚烂北极光的神奇旅程",
      'hi': "बर्फ से ढके टुंड्रा और चमकती ध्रुवीय रोशनी की सुंदर यात्रा",
      'ja': "雪原と幻想的なオーロラを巡る静かな列車の旅",
      'ko': "눈 덮인 툰드라와 신비로운 오로라를 가로지르는 기차 여행",
    },
    narrators: {
      'en': "Narrated by Sarah Jenkins",
      'es': "Narrado por Sofía Herrera",
      'zh': "林婉清 朗读",
      'hi': "अनन्या शर्मा द्वारा वाचन",
      'ja': "ナレーション：葵",
      'ko': "낭독: 민서",
    },
    paragraphsMap: {
      'en': [
        "The rhythmic clatter of the train wheels gently rolls along the snow-covered tracks. Outside your cabin window, the Nordic night settles in infinite, tranquil quietude.",
        "You lean back into the deep velvet armchair. Warm amber lamplight fills the compartment with a soft glow, as midnight breezes rustle peacefully through frost-dusted pines.",
        "Across the dark expanse of the celestial dome, vibrant emerald ribbons of the northern lights begin their gentle, flowing dance. The magical luminescence shimmers across the windowpane.",
        "Closing your eyes, you feel the gentle, rocking cradle of the locomotive. Every tension of the day melts away into the still night, leaving only profound serenity...",
      ],
      'es': [
        "El rítmico traqueteo de las ruedas del tren avanza suavemente por las vías nevadas. Fuera de tu ventanilla, la noche nórdica se sumerge en una quietud infinita.",
        "Te recuestas en el sillón de terciopelo. Una cálida luz ámbar ilumina el compartimento, mientras la brisa de medianoche susurra entre los pinos escarchados.",
        "Sobre la cúpula celestial, cintas esmeralda de la aurora boreal danzan con elegancia. El resplandor mágico ilumina suavemente el cristal.",
        "Al cerrar los ojos, sientes el balanceo sereno del tren. Toda la tensión del día se disuelve en la noche tranquila, dejando una paz profunda...",
      ],
      'zh': [
        "列车车轮在覆满白雪的轨道上发出富有韵律的轻响。车窗外，北欧的夜空沉浸在无边无际的静谧中。",
        "你靠进柔软的天鹅绒扶手椅里，温暖的琥珀色灯光洒满车厢，深夜的微风轻拂过挂着白霜的松树林。",
        "在幽深的天幕上，翠绿色的极光如丝带般轻盈起舞。那梦幻般的光芒在车窗玻璃上静静流淌。",
        "缓缓闭上双眼，感受着列车平稳惬意的摇曳。白日的喧嚣随风飘散，只留下无尽的安宁与甜美梦乡……",
      ],
      'hi': [
        "ट्रेन के पहियों की लयबद्ध खड़खड़ाहट बर्फ से ढकी पटरियों पर धीरे-धीरे चलती है। आपकी खिड़की के बाहर, रात अनंत शांति में डूब जाती है।",
        "आप मखमली आर्मचेयर पर आराम से बैठते हैं। हल्की सुनहरी रोशनी डिब्बे में गर्माहट भर देती है, जैसे देवदार के पेड़ों से ठंडी हवा बह रही हो।",
        "आसमान में, हरे रंग की उत्तरी रोशनी धीरे-धीरे नृत्य करने लगती है। यह जादुई चमक खिड़की के कांच पर बिखर जाती है।",
        "अपनी आँखें बंद करते हुए, आप ट्रेन के झूले जैसे कंपन को महसूस करते हैं। दिन का सारा तनाव शांत रात में पिघल जाता है...",
      ],
      'ja': [
        "雪に覆われた線路の上を、列車の車輪がリズミカルに優しく響きます。車窓の外には、静かで果てしない北欧の夜が広がっています。",
        "柔らかなビロードの椅子に深く身を沈めます。暖かな琥珀色のランプの光がコンパートメントを優しく包み込みます。",
        "暗い夜空には、エメラルド色に輝くオーロラの帯が、優雅に舞い始めます。神秘的な光が窓ガラスを照らします。",
        "目を閉じると、列車の心地よい揺りかごのような揺れが全身を包み、今日の疲れが静かに溶けていきます……",
      ],
      'ko': [
        "눈 덮인 철길 위로 기차 바퀴가 규칙적이고 부드러운 소리를 내며 나아갑니다. 창밖으로는 북유럽의 밤이 고요함 속에 펼쳐집니다.",
        "포근한 벨벳 안락의자에 편안히 기대어 앉습니다. 따스한 호박색 조명이 객실을 부드럽게 채워줍니다.",
        "어두운 밤하늘 위로 에메랄드빛 오로라가 부드러운 춤을 추기 시작합니다. 신비로운 빛이 창문에 은은하게 스며듭니다.",
        "눈을 감으면 기차의 편안한 흔들림이 온몸을 감싸며, 하루의 모든 피로가 깊은 평온 속으로 녹아내립니다...",
      ],
    },
  ),
  const SleepStory(
    id: "vermont_cabin",
    categoryKey: "cat_nature_stories",
    durationMinutes: 25,
    icon: "🏡",
    gradientColors: [Color(0xFF311B92), Color(0xFF4A148C), Color(0xFF880E4F)],
    isPremium: false,
    audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/fireplace.mp3",
    titles: {
      'en': "Rainy Cabin in Vermont",
      'es': "Cabaña Lluviosa en Vermont",
      'zh': "佛蒙特雨夜林间木屋",
      'hi': "वरमोंट में बारिश वाला केबिन",
      'ja': "バーモントの雨の山小屋",
      'ko': "버몬트의 비 내리는 오두막",
    },
    subtitles: {
      'en': "Scent of pine, soft rain on cedar shingles & a comforting fireplace",
      'es': "Aroma a pino, lluvia suave en el tejado y una acogedora chimenea",
      'zh': "松木芬芳、屋檐淅沥细雨与噼啪作响的温暖壁炉",
      'hi': "चीड़ की खुशबू, छत पर हल्की बारिश और आरामदायक अंगीठी",
      'ja': "松の香り、屋根を打つ優しい雨音と温かな暖炉の火",
      'ko': "솔향기, 지붕에 떨어지는 부드러운 빗소리와 아늑한 벽난로",
    },
    narrators: {
      'en': "Narrated by Arthur Cole",
      'es': "Narrado por Mateo Ruiz",
      'zh': "程远 朗读",
      'hi': "रोहित वर्मा द्वारा वाचन",
      'ja': "ナレーション：健太",
      'ko': "낭독: 준호",
    },
    paragraphsMap: {
      'en': [
        "A soothing autumn rain descends gently upon the pine forests of Vermont. The rhythmic drops tap softly against the wooden roof, forming nature's most soothing lullaby.",
        "Inside the cozy cabin, embers crackle peacefully in the stone hearth. The fragrant aroma of dry cedar and herbal warmth fills every corner of the room.",
        "Wrapped in a soft, plush blanket, you watch steam swirl from a warm cup of chamomile tea. The chaos of the world fades into quiet, comforting stillness.",
        "The gentle warmth and the rhythmic sound of rainfall lull your eyelids heavy. Slowly and peacefully, you drift into deep, restorative rest...",
      ],
      'es': [
        "Una suave lluvia otoñal desciende sobre los bosques de Vermont. Las gotas golpean el techo de madera, creando una relajante canción de cuna natural.",
        "Dentro de la cabaña, las brasas crepitan en la chimenea de piedra. El aroma a cedro y hierbas llena cada rincón de la estancia.",
        "Envuelto en una cálida manta, observas el vapor subir de una taza de manzanilla. El ruido del mundo desaparece en una tranquila quietud.",
        "El calor suave y el murmullo de la lluvia hacen que tus párpados pesen. Despacio y en calma, te sumerges en un sueño reparador...",
      ],
      'zh': [
        "一场柔和的秋雨静静洒落佛蒙特的松林间。淅淅沥沥的雨滴轻敲着木质屋顶，奏出大自然最动听的摇篮曲。",
        "温馨的木屋里，石砌壁炉中的木柴噼啪作响，散发出干雪松与草本的怡人芳香。",
        "裹着柔软蓬松的毛毯，手捧一杯热气腾腾的洋甘菊茶，世间的喧嚣早已化为无声的宁静。",
        "炉火的暖意与雨声的韵律让眼帘逐渐沉重。慢慢地，你安然滑入深沉甜美的梦乡……",
      ],
      'hi': [
        "वरमोंट के देवदार के जंगलों पर सुखद बारिश धीरे-धीरे गिर रही है। लकड़ी की छत पर बारिश की बूंदें एक शांत लोरी बनाती हैं।",
        "केबिन के अंदर, पत्थर की अंगीठी में अंगारे धीरे-धीरे सुलग रहे हैं। देवदार की महक कमरे के हर कोने में भर जाती है।",
        "गर्म कंबल में लिपटे हुए, आप हर्बल चाय से उठती भाप को देखते हैं। दुनिया का शोर शांत हो जाता है।",
        "बारिश की सुखद ध्वनि आपकी पलकों को भारी कर देती है। आप धीरे-धीरे गहरी नींद में चले जाते हैं...",
      ],
      'ja': [
        "バーモントの森に、心地よい秋の雨が静かに降り注ぎます。木の屋根を打つ雨粒が、自然の優しい子守唄を奏でています。",
        "暖炉の中では薪がパチパチと穏やかな音を立て、杉の香りとハーブの温もりが部屋中に広がります。",
        "柔らかなブランケットにくるまり、温かいカモミールティーの湯気を見つめると、心がじんわりと落ち着いていきます。",
        "心地よい暖かさと雨音のリズムに誘われて、まぶたが自然と重くなり、深い休息へと導かれていきます……",
      ],
      'ko': [
        "버몬트의 울창한 숲 위로 잔잔한 가을비가 내립니다. 나무 지붕을 두드리는 빗방울 소리가 자연의 자장가가 되어줍니다.",
        "오두막 안 벽난로에서는 장작이 타닥타닥 타오르며, 그윽한 나무 향과 온기가 방 안을 가득 채웁니다.",
        "부드러운 담요를 덮고 따뜻한 캐모마일 차의 김을 바라보며, 세상의 모든 번잡함이 멀어집니다.",
        "아늑한 온기와 빗소리의 리듬에 눈꺼풀이 무거워지며, 편안하고 깊은 수면으로 빠져듭니다...",
      ],
    },
  ),
  const SleepStory(
    id: "starlight_voyage",
    categoryKey: "cat_cosmic_stories",
    durationMinutes: 40,
    icon: "🌌",
    gradientColors: [Color(0xFF2E1065), Color(0xFF581C87), Color(0xFF7E22CE)],
    isPremium: true,
    audioUrl: "https://raw.githubusercontent.com/YoyoZhang24/RelaX50/main/audios/cosmo.mp3",
    titles: {
      'en': "Voyage Across the Milky Way",
      'es': "Viaje por la Vía Láctea",
      'zh': "银河星际漫游",
      'hi': "मिल्की वे की यात्रा",
      'ja': "天の川の星空航海",
      'ko': "은하수를 건너는 우주 여행",
    },
    subtitles: {
      'en': "Floating in zero gravity, starlight nebulae & celestial cosmic tones",
      'es': "Flotando en gravedad cero, nebulosas y tonos cósmicos",
      'zh': "失重漂浮于星云之间，聆听宇宙和谐的舒缓之声",
      'hi': "शून्य गुरुत्वाकर्षण, सितारों की निहारिका और ब्रह्मांडीय स्वर",
      'ja': "無重力に漂い、星雲と宇宙のハーモニーに包まれる旅",
      'ko': "무중력 상태에서 떠다니며 별빛 성운과 우주의 소리를 듣는 시간",
    },
    narrators: {
      'en': "Narrated by Clara Oswald",
      'es': "Narrado por Elena Vega",
      'zh': "沈清瑶 朗读",
      'hi': "प्रिया राव द्वारा वाचन",
      'ja': "ナレーション：さくら",
      'ko': "낭독: 지은",
    },
    paragraphsMap: {
      'en': [
        "A peaceful spacecraft glides weightlessly through the endless velvet depths of the cosmos. Distant constellations sparkle like precious diamonds.",
        "In total weightlessness, every muscle in your body completely relaxes. All pressure and tension dissolve into boundless freedom.",
        "Gentle harmonic frequencies hum through space, soothing every fiber of your being. Distant galaxies glow warmly in shades of violet and starlight.",
        "You sink deeper and deeper into tranquil stillness, floating peacefully across the vast, welcoming universe...",
      ],
      'es': [
        "Una nave espacial se desliza ingrávida a través de las profundidades aterciopeladas del cosmos. Las constelaciones brillan como diamantes.",
        "En la ingravidez total, cada músculo de tu cuerpo se relaja por completo. Toda la tensión se desvanece en libertad absoluta.",
        "Suaves frecuencias armónicas resuenan en el espacio, calmando cada parte de tu ser mientras las galaxias brillan en tonos violetas.",
        "Te sumerges más y más en una quietud infinita, flotando en paz a través del inmenso universo...",
      ],
      'zh': [
        "一艘宁静的飞船在宇宙如丝绒般深邃的空间里无声滑行。远处的星宿宛如璀璨的钻石闪闪发光。",
        "在完全失重的状态下，你的每一寸肌肉都彻底放松，所有的压力与疲倦都消散在无垠的自由之中。",
        "柔和的宇宙频率在虚空中回荡，抚慰着身心。遥远的星系散发着紫罗兰般的温暖光辉。",
        "你越来越深地沉入安宁之中，在浩瀚而包容的宇宙中静静漂浮，进入梦乡……",
      ],
      'hi': [
        "एक शांत अंतरिक्ष यान ब्रह्मांड की गहराइयों में तैरता है। दूर के नक्षत्र हीरों की तरह चमकते हैं।",
        "शून्य गुरुत्वाकर्षण में, आपका शरीर पूरी तरह से तनावमुक्त हो जाता है। सारा तनाव गायब हो जाता है।",
        "अंतरिक्ष में कोमल स्वर गूंजते हैं, जो मन को गहरी शांति देते हैं। दूर की आकाशगंगाएँ सुंदर रंगों में चमकती हैं।",
        "आप ब्रह्मांड में शांति से तैरते हुए गहरी और शांत नींद में डूब जाते हैं...",
      ],
      'ja': [
        "静かな宇宙船が、漆黒のビロードのような宇宙の深淵を無重力で滑るように進みます。遠くの星座がダイヤモンドのように輝いています。",
        "完全な無重力の中で、体のすべての筋肉が完全に弛緩します。あらゆる緊張が無限の自由へと溶けていきます。",
        "心地よい宇宙のハーモニーが響き渡り、全身を癒やします。星雲が幻想的な紫色の光を放っています。",
        "あなたは深く穏やかな静寂へと沈み込み、広大な宇宙の中を優雅に漂いながら眠りにつきます……",
      ],
      'ko': [
        "고요한 우주선이 끝없는 밤하늘의 심연을 무중력으로 부드럽게 유영합니다. 먼 별자리들이 보석처럼 반짝입니다.",
        "완전한 무중력 속에서 몸의 모든 근육이 완전히 이완됩니다. 하루의 모든 긴장이 자유 속으로 사라집니다.",
        "우주의 조화로운 소리가 은은하게 울려 퍼지며 마음을 달래줍니다. 저 멀리 성운들이 보랏빛으로 따스하게 빛납니다.",
        "광활하고 포근한 우주를 유영하며, 더없이 깊고 평온한 안식 속으로 빠져듭니다...",
      ],
    },
  ),
  const SleepStory(
    id: "kyoto_walk",
    categoryKey: "cat_culture_stories",
    durationMinutes: 22,
    icon: "⛩️",
    gradientColors: [Color(0xFF450A0A), Color(0xFF7F1D1D), Color(0xFF991B1B)],
    isPremium: false,
    audioUrl: "https://raw.githubusercontent.com/twtrubiks/moonseal/main/public/audio/wind.mp3",
    titles: {
      'en': "Stone Pathways of Kyoto",
      'es': "Caminos de Piedra en Kioto",
      'zh': "京都石阶晚风",
      'hi': "क्योटो के पत्थर के रास्ते",
      'ja': "京都・嵐山の石畳の小道",
      'ko': "교토의 돌담길 산책",
    },
    subtitles: {
      'en': "Distant temple bells, gentle spring drizzle & serene Zen gardens",
      'es': "Campanas de templos lejanos, llovizna suave y jardines zen",
      'zh': "悠扬古寺钟声、春夜微雨与清幽禅意庭院",
      'hi': "मंदिर की घंटियाँ, हल्की बारिश और शांत ज़ेन उद्यान",
      'ja': "遠くの寺の鐘、優しい春雨と静寂な禅の庭園",
      'ko': "은은한 풍경 소리, 봄비와 고요한 정원의 밤",
    },
    narrators: {
      'en': "Narrated by Elena Thorne",
      'es': "Narrado por Lucía Morales",
      'zh': "苏桐 朗读",
      'hi': "मीरा नायर द्वारा वाचन",
      'ja': "ナレーション：花音",
      'ko': "낭독: 서연",
    },
    paragraphsMap: {
      'en': [
        "A soft spring drizzle gently blesses the ancient stone paths of Arashiyama in Kyoto.",
        "In the distance, the deep resonance of a temple bell echoes through the evening mist, dissolving all lingering worries.",
        "Red maple branches sway gently beside crystal-clear streams. The delicate scent of green matcha blends harmoniously with earth after rain.",
        "Surrender every thought, welcome the profound serenity of this historic sanctuary, and rest peacefully...",
      ],
      'es': [
        "Una suave llovizna de primavera acaricia los antiguos senderos de piedra de Arashiyama en Kioto.",
        "A lo lejos, el tañido profundo de la campana de un templo resuena en la niebla, disipando cualquier inquietud.",
        "Las ramas de arce se mecen junto a arroyos cristalinos. El aroma a té verde matcha se mezcla con la tierra húmeda.",
        "Deja ir cada pensamiento, abraza la serenidad de este santuario histórico y descansa en paz...",
      ],
      'zh': [
        "绵绵春雨轻柔地洒在京都岚山古老的青石小径上。",
        "远方古刹的暮钟悠扬回响，穿透薄雾，将心中的杂念悄然化解。",
        "红枫枝条在清冽的溪流边轻曳，淡淡的抹茶清香与雨后泥土的气息交织融洽。",
        "放下所有思绪，迎接这片古老圣地的深邃安宁，安然入眠……",
      ],
      'hi': [
        "क्योटो के अराशियामा के प्राचीन पत्थर के रास्तों पर हल्की वसंत की बारिश हो रही है।",
        "दूर से मंदिर की घंटी की गूंज शाम के कोहरे में सुनाई देती है, जिससे सभी चिंताएं दूर हो जाती हैं।",
        "साफ पानी की धारा के पास मेपल की पत्तियां हिल रही हैं। चाय की खुशबू बारिश के साथ घुलमिल जाती है।",
        "सभी विचारों को छोड़ दें और गहरी शांति में विश्राम करें...",
      ],
      'ja': [
        "京都・嵐山の古い石畳の小道に、春の優しい雨がしっとりと降っています。",
        "遠くの寺院から響く鐘の音が夕霧の中に広がり、日々の悩みを静かに洗い流してくれます。",
        "清らかな小川のほとりで紅葉の枝が優しく揺れ、抹茶の香りが雨上がりの土の香りと調和します。",
        "すべての想いを手放し、古都の深い静けさに身を委ねて、心ゆくまでおやすみください……",
      ],
      'ko': [
        "교토 아라시야마의 고즈넉한 돌담길 위로 부드러운 봄비가 촉촉이 내립니다.",
        "멀리서 들려오는 사찰의 종소리가 저녁 안개를 타고 울려 퍼지며, 마음속 걱정을 씻어내 줍니다.",
        "맑은 시냇가 옆으로 단풍나무 잎이 살랑이고, 은은한 녹차 향기가 빗방울과 어우러집니다.",
        "모든 생각을 내려놓고 이 고요한 쉼터의 평온함을 받아들이며 편안히 잠에 듭니다...",
      ],
    },
  ),
];
