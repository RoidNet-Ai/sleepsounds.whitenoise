"""Store art for Google Play (1080x1920 x8 per language), Apple (1320x2868 x10),
Apple header (3840x1646) and search (3840x2560) images, and the Play feature graphic.
Built from real app renders in test/captures (1170x2532 @3x = 390x844 dp).
Policy: no price/ranking words, no download CTAs, headline text kept small in area.

RUN IT IN TWO STEPS, CAPTURES FIRST.

  1. The captures are build output, not source, and they are not in the tree. Plain
     `flutter test` fails all 19 tests with "test/captures/<name>.png is missing".
     Write them deliberately, from the app root:

         SHOT_WRITE=1 flutter test test/screenshot_test.dart

     That writes 71 captures across six languages (en, ar, de, tr, es, fr) in about
     20 seconds, and prints "store frames: 71/71" with the language list.

  2. Then compose. By default this refreshes only the staging directories
     (store/play, store/apple). To write the paths the listings actually read -
     fastlane/metadata/android/<locale>/images/phoneScreenshots/ and
     metadata/ios/screenshots/<locale>/ - say so explicitly:

         SHIPPED=1 python3 store/make_frames.py

     The shipped write is opt-in because it replaces the art a live listing would
     publish: the same script, one flag apart, is the difference between refreshing
     a working directory and changing what shoppers see on the next upload.
     SHIPPED=1 also writes store/art_manifest.txt, the sha256 of every graphic the
     store uploads, in the format test/art_manifest_test.dart reads - so the check
     that guards the art and the thing that draws it cannot disagree about what
     ships, and a later run can say which file changed rather than that the set did.

THE INTENDED SET AND THE LIVE SET.

This file defines the store set: one frame order, the same screens in the same
sequence in every language, so a shopper in German sees the same story as one in
English. The order is the one the S table below is written in - sounds, rain, white
noise, mixes, sleep timer, night clock, favorites, bedtime reminder - and it is the
order all six live App Store sets are in: tr's ten panels come out of this file byte
for byte, and de, es and fr carry the copy store_copy.json was transcribed from, index
for index.

THE ORDER WAS THE DEFECT, AND IT WAS THIS FILE'S. For one commit this section walked a
PLAY_ORDER of its own - sounds, white noise, sleep timer, mixes, rain - so the shipped
write put frame 5's copy on frame 2's screen in five of the six locales. The words
matched and the phone card did not, and that residual was written up here as "the
hand-made sets carry a different screen order". They do not: measured on the caption
band, shipped panel i against composed panel j, the old order matched en and ar at
1,4,6,7,8,9,10 and missed 2,3,5; the S order matches all ten in all six locales. de, es
and fr looked aligned under either order only because their copy was transcribed per
panel, which is exactly how a wrong screen hides behind right words.

WHAT THE LIVE SETS ARE, MEASURED 26 Dec 2026:

  store   path                                                  size       frames
  Play    fastlane/metadata/android/<locale>/images/phoneScreenshots/  1170x2532  8 en,ar - 6 de,tr,es,fr
  Apple   metadata/ios/screenshots/<locale>/NN_APP_IPHONE_69.png       1320x2868  10

The Play set is raw captures, not composed panels: no headline, no card, the app's own
screen edge to edge, from a build older than the current one. This file composes
1080x1920 panels for Play, so a swap changes that listing's geometry as well as its
art. Deliberately: 1080x1920 is 9:16, and the live 1170x2532 is 2.16:1, past the 2:1
cap Google states for screenshots ("the maximum dimension of your screenshot can't be
more than twice as long as the minimum dimension"), so those files cannot be re-uploaded
as they are. The Play names follow the frame's subject, so a swap renames three of them
in the six-frame locales (02_nature, 03_mixer, 05_water become 02_water, 03_nature,
05_mixer); this run prints any name in those directories that it did not write, so the
commit that swaps the art deletes it in the same commit.

The App Store sets are composed panels, and five of the six are older than the app:
their cards show the home screen without the play disc and a four-tab bar, and their
white-noise frame says 35 sounds where the app's own German strings say 39. tr's set is
current. So en, ar, de, es and fr still differ from this file's output in the card,
because the app moved on and those panels did not; the swap is what brings them up to
date. Until then the live sets are as shipped and this file is the definition.
"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os
G='test/captures/'
def cap(name):
    """A capture is build output, not source, so say what produces it when it is gone."""
    p=G+name
    if not os.path.exists(p):
        raise SystemExit("missing capture: "+p+
                         "\nthe captures are build output, not source: run\n"
                         "  flutter test --tags screenshots test/screenshot_test.dart\n"
                         "in the app root first, then run this again")
    return p
# The capture set this compositor reads: the capture test's own plan - 6
# languages x 10 screens, 6 stats cards, 5 singles. Named rather than counted, so
# a short set says which frames are absent instead of 66 != 71. The capture test
# asserts the same plan against what it produced; this is the other end of it,
# the reader that would otherwise draw a frame from a capture nobody took.
EXPECTED_CAPTURES = (
    "shot_sounds.png",
    "shot_nature.png",
    "shot_mixer.png",
    "shot_mixes.png",
    "shot_settings.png",
    "feat_favorites.png",
    "feat_water.png",
    "feat_night.png",
    "feat_mixes.png",
    "feat_settings.png",
    "shot_sounds_ar.png",
    "shot_nature_ar.png",
    "shot_mixer_ar.png",
    "shot_mixes_ar.png",
    "shot_settings_ar.png",
    "feat_favorites_ar.png",
    "feat_water_ar.png",
    "feat_night_ar.png",
    "feat_mixes_ar.png",
    "feat_settings_ar.png",
    "shot_sounds_de.png",
    "shot_nature_de.png",
    "shot_mixer_de.png",
    "shot_mixes_de.png",
    "shot_settings_de.png",
    "feat_favorites_de.png",
    "feat_water_de.png",
    "feat_night_de.png",
    "feat_mixes_de.png",
    "feat_settings_de.png",
    "shot_sounds_tr.png",
    "shot_nature_tr.png",
    "shot_mixer_tr.png",
    "shot_mixes_tr.png",
    "shot_settings_tr.png",
    "feat_favorites_tr.png",
    "feat_water_tr.png",
    "feat_night_tr.png",
    "feat_mixes_tr.png",
    "feat_settings_tr.png",
    "shot_sounds_es.png",
    "shot_nature_es.png",
    "shot_mixer_es.png",
    "shot_mixes_es.png",
    "shot_settings_es.png",
    "feat_favorites_es.png",
    "feat_water_es.png",
    "feat_night_es.png",
    "feat_mixes_es.png",
    "feat_settings_es.png",
    "shot_sounds_fr.png",
    "shot_nature_fr.png",
    "shot_mixer_fr.png",
    "shot_mixes_fr.png",
    "shot_settings_fr.png",
    "feat_favorites_fr.png",
    "feat_water_fr.png",
    "feat_night_fr.png",
    "feat_mixes_fr.png",
    "feat_settings_fr.png",
    "stats_en.png",
    "stats_ar.png",
    "stats_de.png",
    "stats_tr.png",
    "stats_es.png",
    "stats_fr.png",
    "shot_onboarding.png",
    "shot_onboarding_ar.png",
    "empty_favorites.png",
    "empty_favorites_ar.png",
    "empty_search.png",
)

def _check_captures():
    missing = [n for n in EXPECTED_CAPTURES if not os.path.exists(G + n)]
    assert not missing, (
        "capture set shrank: %d of %d frames missing from %s: %s"
        % (len(missing), len(EXPECTED_CAPTURES), G, ", ".join(missing[:8])))

_check_captures()

def SUF(lang): return '' if lang=='en' else '_'+lang
def _face(candidates,size,**kw):
    """The first face that exists on this machine.

    A compositor that names one absolute font path builds only where that path
    is: on the CI runner this line died with 'cannot open resource' after a
    capture that had written every frame, and the error named a resource rather
    than a cause. The bundled Almarai is the floor - it is in the repo, so the
    compose cannot fail for want of a font, only for want of the nicer one.
    """
    for p in candidates:
        if os.path.exists(p):
            return ImageFont.truetype(p,size,**kw)
    return ImageFont.truetype('assets/fonts/Almarai-Bold.ttf',size,**kw)

def F(lang,size,w='x'):
    if lang=='ar':
        return ImageFont.truetype('assets/fonts/Almarai-ExtraBold.ttf' if w=='x' else 'assets/fonts/Almarai-Bold.ttf',size,layout_engine=ImageFont.Layout.RAQM)
    if lang=='tr':
        return _face(['assets/fonts/NotoSans-ExtraBold.ttf' if w=='x' else 'assets/fonts/NotoSans-SemiBold.ttf',
                      'assets/fonts/Almarai-ExtraBold.ttf' if w=='x' else 'assets/fonts/Almarai-Bold.ttf'],size)
    return ImageFont.truetype('store/fonts/Roboto-800.ttf' if w=='x' else 'store/fonts/Roboto-600.ttf',size)
def grad(c1,c2,w,h):
    im=Image.new('RGB',(1,h)); px=im.load()
    for y in range(h):
        t=y/(h-1); px[0,y]=tuple(int(c1[i]+(c2[i]-c1[i])*t) for i in range(3))
    return im.resize((w,h))
def mixer_comp(lang):
    suf=SUF(lang)
    base=Image.open(cap(f'shot_sounds{suf}.png')).convert('RGB')
    sheet=Image.open(cap(f'shot_mixer{suf}.png')).convert('RGB')
    base=Image.blend(base,Image.new('RGB',base.size,(0,0,0)),0.5)
    px=sheet.load(); top=next(y for y in range(int(sheet.height*0.3),sheet.height) if px[sheet.width//2,y]!=(0,0,0) and px[20,y]!=(0,0,0)); top=max(0,top-10); base.paste(sheet.crop((0,top,sheet.width,sheet.height)),(0,top)); return base
def shot(key,lang):
    suf=SUF(lang)
    if key in ('mixer','shot_mixer'): return mixer_comp(lang)
    # The bilingual frame is the one capture that is deliberately the other
    # language's screen: the English set's frame 9 shows the Arabic UI, the Arabic
    # set's shows the English one. Named here once, so the staging write and the
    # shipped write cannot disagree about which image it is. The shipped write used
    # to resolve it in its own loop and asked for shot_sounds_ar_ar.png, so it could
    # not compose Arabic at all.
    if key=='shot_sounds_ar':
        return Image.open(cap('shot_sounds.png' if lang=='ar' else 'shot_sounds_ar.png')).convert('RGB')
    return Image.open(cap(f'{key}{suf}.png')).convert('RGB')
def phone(img,width):
    sw=width-int(width*0.045); sh=int(img.height*sw/img.width)
    scr=img.resize((sw,sh),Image.LANCZOS); r=int(width*0.08); b=(width-sw)//2
    body=Image.new('RGBA',(width,sh+2*b),(0,0,0,0)); d=ImageDraw.Draw(body)
    d.rounded_rectangle((0,0,width-1,sh+2*b+r),r,fill=(14,16,28,255),outline=(150,160,215,255),width=max(3,width//220))
    m=Image.new('L',(sw,sh),0); ImageDraw.Draw(m).rounded_rectangle((0,0,sw-1,sh+r),r-b,fill=255)
    body.paste(scr,(b,b),m); return body
def fit(d,text,font_fn,lang,size,maxw):
    while True:
        f=font_fn(lang,size)
        if max(d.textlength(l,font=f,direction='rtl' if lang=='ar' else None) for l in text.split('\n'))<=maxw or size<40: return f
        size-=4
def frame(W,H,lang,key,head,sub,c1,c2,acc):
    k=W/1080
    bg=grad(c1,c2,W,H).convert('RGBA')
    glow=Image.new('RGBA',(W,H),(0,0,0,0)); ImageDraw.Draw(glow).ellipse((W-int(700*k),H-int(900*k),W+int(300*k),H+int(100*k)),fill=acc+(90,))
    bg=Image.alpha_composite(bg,glow.filter(ImageFilter.GaussianBlur(int(120*k)))); d=ImageDraw.Draw(bg)
    hf=fit(d,head,lambda l,s:F(l,s),lang,int((150 if lang=='en' else 138)*k),int(W*0.92))
    rtl='rtl' if lang=='ar' else None
    y=int(95*k); lh=int(hf.size*1.14)
    for ln in head.split('\n'):
        w=d.textlength(ln,font=hf,direction=rtl); d.text(((W-w)/2,y),ln,font=hf,fill=(255,255,255),direction=rtl); y+=lh
    sf=fit(d,sub,lambda l,s:F(l,s,'b'),lang,int(58*k),int(W*0.9))
    w=d.textlength(sub,font=sf,direction=rtl); d.text(((W-w)/2,y+int(6*k)),sub,font=sf,fill=acc+(255,),direction=rtl)
    pw=int(900*k); ph=phone(shot(key,lang),pw)
    bg.alpha_composite(ph,((W-pw)//2,y+int(130*k)))
    return bg.crop((0,0,W,H)).convert('RGB')
# key, EN head, EN sub, AR head, AR sub, c1, c2, accent
S=[
 ('shot_sounds','Sleep Sounds\nfor Deep Sleep','Fall asleep faster','أصوات النوم\nلنوم عميق','نم أسرع بأصوات مريحة',(30,27,92),(88,52,170),(120,220,255)),
 ('feat_water','Rain Sounds\nfor Sleeping','Rain, thunder, ocean waves','أصوات المطر\nللنوم','مطر ورعد وأمواج',(8,52,84),(16,120,150),(255,214,120)),
 ('shot_nature','White Noise\n& 39 Sounds','Everything works offline','ضوضاء بيضاء\nو39 صوتًا','كل شيء يعمل بلا إنترنت',(20,36,84),(40,86,160),(150,255,200)),
 ('feat_mixes','Mix Your Own\nSleep Sounds','Save your perfect blend','امزج أصوات\nنومك','احفظ خلطتك المفضلة',(6,70,90),(14,130,150),(255,214,120)),
 ('shot_mixer','Sleep Timer\nwith Fade-Out','Pick any length','مؤقت النوم\nمع خفوت','اختر أي مدة',(70,28,100),(160,60,120),(255,210,130)),
 ('feat_night','Night Clock\nat Bedtime','Dim, calm, screen stays on','ساعة الليل\nقرب سريرك','خافتة وهادئة',(32,24,60),(90,50,110),(255,196,107)),
 ('feat_favorites','Save Favorite\nSounds','Your top sleep sounds first','احفظ أصواتك\nالمفضلة','أفضل أصواتك أولًا',(26,40,90),(70,70,170),(255,190,120)),
 ('feat_settings','Bedtime\nReminder','A gentle nudge each night','تذكير\nوقت النوم','تنبيه لطيف كل ليلة',(40,26,80),(110,60,140),(130,230,255)),
]
APPLE_EXTRA=[
 ('shot_sounds_ar','English\n& Arabic','Full right-to-left support','عربي\nوإنجليزي','دعم كامل للكتابة من اليمين',(24,44,92),(50,100,170),(255,214,120)),
 ('shot_settings','Dark Mode\nfor Bedtime','Easy on your eyes at night','وضع داكن\nلوقت النوم','مريح للعين ليلًا',(20,22,48),(70,52,130),(150,255,200)),
]
def out(p,im): os.makedirs(os.path.dirname(p),exist_ok=True); im.save(p)
for lang in ('en','ar'):
    ix=0 if lang=='en' else 2
    for n,(key,eh,es,ah,as_,c1,c2,ac) in enumerate(S,1):
        h,s=(eh,es) if lang=='en' else (ah,as_)
        out(f'store/play/{lang}/{n:02d}.png',frame(1080,1920,lang,key,h,s,c1,c2,ac))
        out(f'store/apple/{lang}/{n:02d}.png',frame(1320,2868,lang,key,h,s,c1,c2,ac))
    for n,(key,eh,es,ah,as_,c1,c2,ac) in enumerate(APPLE_EXTRA,9):
        h,s=(eh,es) if lang=='en' else (ah,as_)
        out(f'store/apple/{lang}/{n:02d}.png',frame(1320,2868,lang,key,h,s,c1,c2,ac))

NEW={
'tr':[('shot_sounds','Uyku Sesleri\nDerin Uyku İçin','Daha hızlı uykuya dal',(30,27,92),(88,52,170),(120,220,255)),
('feat_water','Yağmur Sesi\nUyumak İçin','Yağmur, gök gürültüsü, dalga',(8,52,84),(16,120,150),(255,214,120)),
('shot_nature','Beyaz Gürültü\nve 39 Ses','Her şey internetsiz çalışır',(20,36,84),(40,86,160),(150,255,200)),
('feat_mixes','Kendi Uyku\nKarışımını Yap','Favori karışımını kaydet',(6,70,90),(14,130,150),(255,214,120)),
('shot_mixer','Uyku Zamanlayıcı\nSönümlemeli','İstediğin süreyi seç',(70,28,100),(160,60,120),(255,210,130)),
('feat_night','Yatağın Yanında\nGece Saati','Loş, sakin, ekran açık kalır',(32,24,60),(90,50,110),(255,196,107)),
('feat_favorites','Favori\nSeslerin','En sevdiğin sesler başta',(26,40,90),(70,70,170),(255,190,120)),
('feat_settings','Yatma Vakti\nHatırlatıcısı','Her gece nazik bir hatırlatma',(40,26,80),(110,60,140),(130,230,255)),
('shot_settings','6 Dil\nDesteği','Türkçe, İngilizce, Arapça ve daha fazlası',(24,44,92),(50,100,170),(255,214,120)),
('shot_mixes','Uyku İçin\nKoyu Tema','Geceleri gözleri yormaz',(20,22,48),(70,52,130),(150,255,200))],
'de':[('shot_sounds','Schlafsounds\nfür Tiefschlaf','Schneller einschlafen',(30,27,92),(88,52,170),(120,220,255)),
('feat_water','Regengeräusche\nzum Einschlafen','Regen, Donner, Meeresrauschen',(8,52,84),(16,120,150),(255,214,120)),
('shot_nature','Weißes Rauschen\n& 39 Sounds','Alles funktioniert offline',(20,36,84),(40,86,160),(150,255,200)),
('feat_mixes','Mixe deine\nSchlafgeräusche','Speichere deinen Lieblingsmix',(6,70,90),(14,130,150),(255,214,120)),
('shot_mixer','Einschlaf-Timer\nmit Ausblenden','Wähle jede Dauer',(70,28,100),(160,60,120),(255,210,130)),
('feat_night','Nachtuhr\nam Bett','Gedimmt, ruhig, Display bleibt an',(32,24,60),(90,50,110),(255,196,107)),
('feat_favorites','Lieblingssounds\nspeichern','Deine besten Sounds zuerst',(26,40,90),(70,70,170),(255,190,120)),
('feat_settings','Schlafenszeit-\nErinnerung','Jeden Abend ein sanfter Hinweis',(40,26,80),(110,60,140),(130,230,255)),
('shot_settings','6 Sprachen\nan Bord','Deutsch, Englisch, Arabisch und mehr',(24,44,92),(50,100,170),(255,214,120)),
('shot_mixes','Dunkles Design\nfür die Nacht','Schonend für die Augen',(20,22,48),(70,52,130),(150,255,200))],
'es':[('shot_sounds','Sonidos para\nDormir Profundo','Duérmete más rápido',(30,27,92),(88,52,170),(120,220,255)),
('feat_water','Sonidos de Lluvia\npara Dormir','Lluvia, truenos, olas del mar',(8,52,84),(16,120,150),(255,214,120)),
('shot_nature','Ruido Blanco\ny 39 Sonidos','Todo funciona sin conexión',(20,36,84),(40,86,160),(150,255,200)),
('feat_mixes','Mezcla tus Propios\nSonidos','Guarda tu mezcla perfecta',(6,70,90),(14,130,150),(255,214,120)),
('shot_mixer','Temporizador con\nDesvanecimiento','Elige cualquier duración',(70,28,100),(160,60,120),(255,210,130)),
('feat_night','Reloj Nocturno\npara tu Mesita','Tenue, calmado, pantalla encendida',(32,24,60),(90,50,110),(255,196,107)),
('feat_favorites','Guarda tus\nSonidos Favoritos','Tus mejores sonidos primero',(26,40,90),(70,70,170),(255,190,120)),
('feat_settings','Recordatorio\npara Dormir','Un aviso suave cada noche',(40,26,80),(110,60,140),(130,230,255)),
('shot_settings','6 Idiomas\nDisponibles','Español, inglés, árabe y más',(24,44,92),(50,100,170),(255,214,120)),
('shot_mixes','Modo Oscuro\npara la Noche','Cuida tus ojos de noche',(20,22,48),(70,52,130),(150,255,200))],
'fr':[('shot_sounds','Sons pour Dormir\nProfondément','Endormez-vous plus vite',(30,27,92),(88,52,170),(120,220,255)),
('feat_water','Bruit de Pluie\npour Dormir','Pluie, tonnerre, vagues',(8,52,84),(16,120,150),(255,214,120)),
('shot_nature','Bruit Blanc\net 39 Sons','Tout fonctionne hors ligne',(20,36,84),(40,86,160),(150,255,200)),
('feat_mixes','Créez Vos Mix\nde Sons','Enregistrez votre mix idéal',(6,70,90),(14,130,150),(255,214,120)),
('shot_mixer','Minuterie avec\nFondu Sonore','Choisissez la durée',(70,28,100),(160,60,120),(255,210,130)),
('feat_night','Horloge de Nuit\nau Chevet','Tamisée, calme, écran allumé',(32,24,60),(90,50,110),(255,196,107)),
('feat_favorites','Sons Favoris\nEnregistrés','Vos meilleurs sons en premier',(26,40,90),(70,70,170),(255,190,120)),
('feat_settings','Rappel\ndu Coucher','Un rappel doux chaque soir',(40,26,80),(110,60,140),(130,230,255)),
('shot_settings','6 Langues\nDisponibles','Français, anglais, arabe et plus',(24,44,92),(50,100,170),(255,214,120)),
('shot_mixes','Mode Sombre\npour la Nuit','Doux pour les yeux',(20,22,48),(70,52,130),(150,255,200))],
}
for lang,rows in NEW.items():
    for n,(key,h,s_,c1,c2,ac) in enumerate(rows,1):
        if n<=8: out(f'store/play/{lang}/{n:02d}.png',frame(1080,1920,lang,key,h,s_,c1,c2,ac))
        out(f'store/apple/{lang}/{n:02d}.png',frame(1320,2868,lang,key,h,s_,c1,c2,ac))
BN={'tr':('Uyku Sesleri','Beyaz Gürültü · Yağmur','39 ses, internetsiz çalışır'),
'de':('Schlafsounds','Weißes Rauschen · Regen · Timer','39 Sounds, funktioniert offline'),
'es':('Ruido Blanco','Dormir · Lluvia · Temporizador','39 sonidos, sin conexión'),
'fr':('Sons pour Dormir','Bruit blanc · Pluie · Minuterie','39 sons, hors ligne')}
# ---- feature graphic (Play): content centred, no price words
def feature(lang):
    W,H=1024,500
    fg=grad((30,27,92),(88,52,170),W,H).convert('RGBA'); d=ImageDraw.Draw(fg)
    suf=SUF(lang)
    sh=Image.open(cap(f'shot_sounds{suf}.png')).convert('RGB')
    ph=phone(sh,320).rotate(-6 if lang!='ar' else 6,expand=True,resample=Image.BICUBIC)
    rtl='rtl' if lang=='ar' else None
    if lang!='ar':
        t1,t2,t3=BN.get(lang,('Sleep Sounds','White Noise · Rain · Timer','39 sounds, works offline'))
        fg.alpha_composite(ph,(650,70))
        f1=fit(d,t1,lambda l,s:F(l,s),lang,96,500); f2=fit(d,t2,lambda l,s:F(l,s,'b'),lang,40,500); f3=fit(d,t3,lambda l,s:F(l,s,'b'),lang,34,500)
        d.text((70,105),t1,font=f1,fill=(255,255,255))
        d.text((72,225),t2,font=f2,fill=(120,220,255))
        d.text((72,295),t3,font=f3,fill=(230,235,255))
    else:
        fg.alpha_composite(ph,(54,70))
        def rt(y,t,f,fill):
            w=d.textlength(t,font=f,direction='rtl'); d.text((954-w,y),t,font=f,fill=fill,direction='rtl')
        rt(95,'أصوات النوم',F('ar',92),(255,255,255)); rt(225,'ضوضاء بيضاء · مطر · مؤقت',F('ar',38,'b'),(120,220,255)); rt(295,'39 صوتًا تعمل بلا إنترنت',F('ar',32,'b'),(230,235,255))
    out(f'store/play/feature_graphic_{lang}.png',fg.convert('RGB'))
for l in ('en','ar','tr','de','es','fr'): feature(l)
# ---- Apple header 3840x1646 (PNG, safe area 1646x661 at x1097,y493) and search 3840x2560 (safe 2168x1030 at x836,y765)
def banner(lang,W,H,safe):
    sx,sy,sw,sh_=safe
    im=grad((30,27,92),(88,52,170),W,H).convert('RGBA')
    g=Image.new('RGBA',(W,H),(0,0,0,0)); ImageDraw.Draw(g).ellipse((W*0.55,-H*0.2,W*1.05,H*0.9),fill=(120,220,255,60)); im=Image.alpha_composite(im,g.filter(ImageFilter.GaussianBlur(160)))
    d=ImageDraw.Draw(im); suf=SUF(lang)
    shotimg=Image.open(cap(f'shot_sounds{suf}.png')).convert('RGB')
    pw=int(sh_*0.62); ph=phone(shotimg,pw).rotate(-5 if lang!='ar' else 5,expand=True,resample=Image.BICUBIC)
    rtl='rtl' if lang=='ar' else None
    title='Sleep Sounds' if lang=='en' else 'أصوات النوم'; sub='White noise · Rain · Timer' if lang=='en' else 'ضوضاء بيضاء · مطر · مؤقت'
    if lang in BN: title,sub=BN[lang][0],BN[lang][1]
    tf=fit(d,title,lambda l,s:F(l,s),lang,int(sh_*0.30),int(sw*0.58)); sf=fit(d,sub,lambda l,s:F(l,s,'b'),lang,int(sh_*0.12),int(sw*0.58))
    ty=sy+int(sh_*0.22)
    if lang!='ar':
        d.text((sx,ty),title,font=tf,fill=(255,255,255)); d.text((sx+4,ty+tf.size*1.2),sub,font=sf,fill=(120,220,255))
        im.alpha_composite(ph,(sx+sw-ph.width+int(pw*0.05),sy+(sh_-ph.height)//2+int(ph.height*0.15)))
    else:
        w=d.textlength(title,font=tf,direction=rtl); d.text((sx+sw-w,ty),title,font=tf,fill=(255,255,255),direction=rtl)
        w=d.textlength(sub,font=sf,direction=rtl); d.text((sx+sw-w,ty+tf.size*1.25),sub,font=sf,fill=(120,220,255),direction=rtl)
        im.alpha_composite(ph,(sx-int(pw*0.05),sy+(sh_-ph.height)//2+int(ph.height*0.15)))
    return im.convert('RGB')
for l in ('en','ar','tr','de','es','fr'):
    out(f'store/apple/header_{l}.png',banner(l,3840,1646,(1097,493,1646,661)))
    out(f'store/apple/search_{l}.png',banner(l,3840,2560,(836,765,2168,1030)))

# ---- the shipped sets: one source, both stores, one run -------------------
# Everything above writes store/play and store/apple. Those are staging names
# that neither listing reads: Play reads
# fastlane/metadata/android/<locale>/images/phoneScreenshots/, and the App Store
# reads metadata/ios/screenshots/<locale>/NN_APP_IPHONE_69.png. Two naming
# schemes fed from one composer is how the two sets drifted apart - the Play set
# shipped as raw captures while the App Store set shipped composed - so this
# section writes both from the same frame list, in the same run.
#
# It is opt-in: run `SHIPPED=1 python3 store/make_frames.py` to write the shipped
# paths. Without it the composer only refreshes the staging directories, so a
# casual run cannot quietly replace the art a live listing would publish.
import json, hashlib
# The two stores do not use the same directory names for the same language: Play
# has ar and tr-TR where the App Store has ar-SA and tr. One map for both wrote the
# Arabic Play frames into a new fastlane/metadata/android/ar-SA/ and left the live
# ar/ untouched, which is a composer that produces art nothing reads.
ANDROID = {'en': 'en-US', 'ar': 'ar', 'de': 'de-DE', 'tr': 'tr-TR', 'es': 'es-ES', 'fr': 'fr-FR'}
IOS = {'en': 'en-US', 'ar': 'ar-SA', 'de': 'de-DE', 'tr': 'tr', 'es': 'es-ES', 'fr': 'fr-FR'}
LOCALES = ANDROID
# The shipped order IS the S order, and the S order is the one every live set is
# in. It was a second, different order here for one commit, which put frame 5's
# copy on frame 2's screen in five locales; see THE INTENDED SET below.
PLAY_ORDER = [r[0] for r in S]
PLAY_NAMES = ['01_sounds', '02_water', '03_nature', '04_mixes',
              '05_mixer', '06_night', '07_favorites', '08_settings']
COPY = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'store_copy.json')))
S_BY_KEY = {r[0]: r for r in S}
ONLY = [l for l in os.environ.get('LOCALES_ONLY', '').split(',') if l]

def plan(lang):
    """The ten shipped frames for one language: key, headline, subline, colours.
    en and ar read the copy tables above; de, tr, es and fr read store_copy.json,
    which was recovered from the shipped panels themselves."""
    rows = []
    if lang in ('en', 'ar'):
        ix = 1 if lang == 'en' else 3          # (key, eh, es, ah, as_, c1, c2, ac)
        for k in PLAY_ORDER:
            r = S_BY_KEY[k]
            rows.append((k, r[ix], r[ix + 1], r[5], r[6], r[7]))
        for r in APPLE_EXTRA:
            rows.append((r[0], r[1] if lang == 'en' else r[3], r[2] if lang == 'en' else r[4], r[5], r[6], r[7]))
    else:
        for i, k in enumerate(PLAY_ORDER):
            r = S_BY_KEY[k]; c = COPY[lang][i]
            # Colours are recovered per frame from the shipped panel, not taken from
            # the key's row: the German and French sets pair the copy with a
            # different palette than the key would give, which is what the diff
            # showed on frames 2, 3, 5, 9 and 10. c1/c2 are the gradient's two
            # stops sampled at the panel's left edge, ac the subline's colour.
            c1 = tuple(c['c1']) if c.get('c1') else r[5]
            c2 = tuple(c['c2']) if c.get('c2') else r[6]
            ac = tuple(c['ac']) if c.get('ac') else r[7]
            rows.append((k, c['head'], c['sub'], c1, c2, ac))
        for j in (8, 9):
            r = S_BY_KEY['feat_settings']; c = COPY[lang][j]
            c1 = tuple(c['c1']) if c.get('c1') else r[5]
            c2 = tuple(c['c2']) if c.get('c2') else r[6]
            ac = tuple(c['ac']) if c.get('ac') else r[7]
            rows.append(('shot_settings', c['head'], c['sub'], c1, c2, ac))
    return rows

if os.environ.get('SHIPPED') == '1':
    manifest = []
    for lang in LOCALES:
        if ONLY and lang not in ONLY:
            continue
        for i, (key, head, sub, c1, c2, ac) in enumerate(plan(lang), 1):
            if i <= 8:
                p = 'fastlane/metadata/android/%s/images/phoneScreenshots/%s.png' % (ANDROID[lang], PLAY_NAMES[i - 1])
                im = frame(1080, 1920, lang, key, head, sub, c1, c2, ac)
                out(p, im); manifest.append((p, im.size))
            p = 'metadata/ios/screenshots/%s/%02d_APP_IPHONE_69.png' % (IOS[lang], i)
            im = frame(1320, 2868, lang, key, head, sub, c1, c2, ac)
            out(p, im); manifest.append((p, im.size))
    for loc in ANDROID.values():
        d = 'fastlane/metadata/android/%s/images/phoneScreenshots' % loc
        if os.path.isdir(d):
            wrote = set(PLAY_NAMES[:8])
            stale = sorted(f for f in os.listdir(d) if f.endswith('.png') and f[:-4] not in wrote)
            if stale:
                print('  %s: not written by this run, delete in the swap commit: %s' % (d, ', '.join(stale)))
    # The manifest the repo's own check reads (test/art_manifest_test.dart): every
    # graphic the store uploads, path and sha256, one per line. Written here, by the
    # thing that produces the art, because a manifest written by hand records what
    # somebody remembered. The set is the check's set - the same roots and the same
    # exclusions - so the writer and the reader cannot disagree about what ships.
    SHIP_ROOTS = ['store', 'fastlane/screenshots', 'fastlane/metadata', '.github/store-icons']
    SHIP_SKIP = ('assets/', 'android/', 'ios/', 'test/', 'integration_test/')
    SHIP_EXT = ('.png', '.jpg', '.jpeg', '.webp')
    rows = []
    for root in SHIP_ROOTS:
        for dirpath, _, names in os.walk(root):
            rel = os.path.relpath(dirpath, '.')
            rel = '' if rel == '.' else rel.replace(os.sep, '/') + '/'
            if rel and any(rel.startswith(s) for s in SHIP_SKIP):
                continue
            for n in names:
                if not n.lower().endswith(SHIP_EXT):
                    continue
                p = rel + n
                if any(p.startswith(s) for s in SHIP_SKIP):
                    continue
                rows.append(p)
    rows.sort()
    with open('store/art_manifest.txt', 'w') as f:
        f.write('# Shipping graphics the store uploads, and the sha256 of each.\n'
                '# Written by store/make_frames.py SHIPPED=1, checked by test/art_manifest_test.dart.\n'
                '# A line that no longer matches is a graphic that changed without the composer,\n'
                '# which is how a stale count or a stale screenshot reaches a store page.\n')
        for p in rows:
            f.write('%s\t%s\n' % (p, hashlib.sha256(open(p, 'rb').read()).hexdigest()))
    print('manifest: %d graphics in store/art_manifest.txt' % len(rows))
    print('shipped frames: %d in %s' % (len(manifest), sorted(set(l for l in LOCALES if not ONLY or l in ONLY))))
