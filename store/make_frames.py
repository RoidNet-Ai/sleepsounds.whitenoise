"""Store art for Google Play (1080x1920 x8 per language), Apple (1320x2868 x10),
Apple header (3840x1646) and search (3840x2560) images, and the Play feature graphic.
Built from real app renders in test/goldens (1170x2532 @3x = 390x844 dp).
Policy: no price/ranking words, no download CTAs, headline text kept small in area."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os
G='test/goldens/'
def F(lang,size,w='x'):
    if lang=='ar':
        return ImageFont.truetype('assets/fonts/Almarai-ExtraBold.ttf' if w=='x' else 'assets/fonts/Almarai-Bold.ttf',size,layout_engine=ImageFont.Layout.RAQM)
    return ImageFont.truetype('store/fonts/Roboto-800.ttf' if w=='x' else 'store/fonts/Roboto-600.ttf',size)
def grad(c1,c2,w,h):
    im=Image.new('RGB',(1,h)); px=im.load()
    for y in range(h):
        t=y/(h-1); px[0,y]=tuple(int(c1[i]+(c2[i]-c1[i])*t) for i in range(3))
    return im.resize((w,h))
def mixer_comp(lang):
    suf='_ar' if lang=='ar' else ''
    base=Image.open(G+f'shot_sounds{suf}.png').convert('RGB')
    sheet=Image.open(G+f'shot_mixer{suf}.png').convert('RGB')
    base=Image.blend(base,Image.new('RGB',base.size,(0,0,0)),0.5)
    px=sheet.load(); top=next(y for y in range(int(sheet.height*0.3),sheet.height) if px[sheet.width//2,y]!=(0,0,0) and px[20,y]!=(0,0,0)); top=max(0,top-10); base.paste(sheet.crop((0,top,sheet.width,sheet.height)),(0,top)); return base
def shot(key,lang):
    suf='_ar' if lang=='ar' else ''
    if key=='mixer': return mixer_comp(lang)
    return Image.open(G+f'{key}{suf}.png').convert('RGB')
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
 ('shot_nature','White Noise\n& 25 Sounds','Everything works offline','ضوضاء بيضاء\nو25 صوتًا','كل شيء يعمل بلا إنترنت',(20,36,84),(40,86,160),(150,255,200)),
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
        k2=key if lang=='en' or not key.endswith('_ar') else key
        if lang=='en' and key.endswith('_ar'): k2=key  # EN frame shows the Arabic UI on purpose
        if lang=='ar' and key=='shot_sounds_ar': k2='shot_sounds'  # AR frame shows the English UI on purpose
        im=shot_fn=None
        # shot() appends _ar for ar; pass explicit images for these two
        img=Image.open(G+f'{k2}.png').convert('RGB') if not (lang=='ar' and not key.endswith('_ar')) else Image.open(G+f'{key}_ar.png').convert('RGB')
        if key=='shot_sounds_ar' and lang=='ar': img=Image.open(G+'shot_sounds.png').convert('RGB')
        _orig=shot; shot=lambda kk,ll,_i=img:_i
        out(f'store/apple/{lang}/{n:02d}.png',frame(1320,2868,lang,key,h,s,c1,c2,ac)); shot=_orig
# ---- feature graphic (Play): content centred, no price words
def feature(lang):
    W,H=1024,500
    fg=grad((30,27,92),(88,52,170),W,H).convert('RGBA'); d=ImageDraw.Draw(fg)
    suf='_ar' if lang=='ar' else ''
    sh=Image.open(G+f'shot_sounds{suf}.png').convert('RGB')
    ph=phone(sh,320).rotate(-6 if lang=='en' else 6,expand=True,resample=Image.BICUBIC)
    rtl='rtl' if lang=='ar' else None
    if lang=='en':
        fg.alpha_composite(ph,(650,70))
        d.text((70,105),'Sleep Sounds',font=F('en',96),fill=(255,255,255))
        d.text((72,225),'White Noise · Rain · Timer',font=F('en',40,'b'),fill=(120,220,255))
        d.text((72,295),'25 sounds, works offline',font=F('en',34,'b'),fill=(230,235,255))
    else:
        fg.alpha_composite(ph,(54,70))
        def rt(y,t,f,fill):
            w=d.textlength(t,font=f,direction='rtl'); d.text((954-w,y),t,font=f,fill=fill,direction='rtl')
        rt(95,'أصوات النوم',F('ar',92),(255,255,255)); rt(225,'ضوضاء بيضاء · مطر · مؤقت',F('ar',38,'b'),(120,220,255)); rt(295,'25 صوتًا تعمل بلا إنترنت',F('ar',32,'b'),(230,235,255))
    out(f'store/play/feature_graphic_{lang}.png',fg.convert('RGB'))
for l in ('en','ar'): feature(l)
# ---- Apple header 3840x1646 (PNG, safe area 1646x661 at x1097,y493) and search 3840x2560 (safe 2168x1030 at x836,y765)
def banner(lang,W,H,safe):
    sx,sy,sw,sh_=safe
    im=grad((30,27,92),(88,52,170),W,H).convert('RGBA')
    g=Image.new('RGBA',(W,H),(0,0,0,0)); ImageDraw.Draw(g).ellipse((W*0.55,-H*0.2,W*1.05,H*0.9),fill=(120,220,255,60)); im=Image.alpha_composite(im,g.filter(ImageFilter.GaussianBlur(160)))
    d=ImageDraw.Draw(im); suf='_ar' if lang=='ar' else ''
    shotimg=Image.open(G+f'shot_sounds{suf}.png').convert('RGB')
    pw=int(sh_*0.62); ph=phone(shotimg,pw).rotate(-5 if lang=='en' else 5,expand=True,resample=Image.BICUBIC)
    rtl='rtl' if lang=='ar' else None
    title='Sleep Sounds' if lang=='en' else 'أصوات النوم'; sub='White noise · Rain · Timer' if lang=='en' else 'ضوضاء بيضاء · مطر · مؤقت'
    tf=fit(d,title,lambda l,s:F(l,s),lang,int(sh_*0.30),int(sw*0.58)); sf=fit(d,sub,lambda l,s:F(l,s,'b'),lang,int(sh_*0.12),int(sw*0.58))
    ty=sy+int(sh_*0.22)
    if lang=='en':
        d.text((sx,ty),title,font=tf,fill=(255,255,255)); d.text((sx+4,ty+tf.size*1.2),sub,font=sf,fill=(120,220,255))
        im.alpha_composite(ph,(sx+sw-ph.width+int(pw*0.05),sy+(sh_-ph.height)//2+int(ph.height*0.15)))
    else:
        w=d.textlength(title,font=tf,direction=rtl); d.text((sx+sw-w,ty),title,font=tf,fill=(255,255,255),direction=rtl)
        w=d.textlength(sub,font=sf,direction=rtl); d.text((sx+sw-w,ty+tf.size*1.25),sub,font=sf,fill=(120,220,255),direction=rtl)
        im.alpha_composite(ph,(sx-int(pw*0.05),sy+(sh_-ph.height)//2+int(ph.height*0.15)))
    return im.convert('RGB')
for l in ('en','ar'):
    out(f'store/apple/header_{l}.png',banner(l,3840,1646,(1097,493,1646,661)))
    out(f'store/apple/search_{l}.png',banner(l,3840,2560,(836,765,2168,1030)))
