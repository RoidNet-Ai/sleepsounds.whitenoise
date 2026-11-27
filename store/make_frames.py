"""Builds store frames (1080x1920) and the feature graphic from test/goldens (1170x2532 @3x)."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os
G='test/goldens/'; OUT='store/frames/'
W,H=1080,1920
def font(lang,size):
    if lang=='ar': return ImageFont.truetype('assets/fonts/Almarai-ExtraBold.ttf' if os.path.exists('assets/fonts/Almarai-ExtraBold.ttf') else 'assets/fonts/Almarai-Bold.ttf',size,layout_engine=ImageFont.Layout.RAQM)
    return ImageFont.truetype('store/fonts/Roboto-800.ttf',size)
def sub_font(lang,size):
    if lang=='ar': return ImageFont.truetype('assets/fonts/Almarai-Bold.ttf',size,layout_engine=ImageFont.Layout.RAQM)
    return ImageFont.truetype('store/fonts/Roboto-600.ttf',size)
def grad(c1,c2,w,h):
    im=Image.new('RGB',(w,h)); px=im.load()
    for y in range(h):
        t=y/(h-1)
        c=tuple(int(c1[i]+(c2[i]-c1[i])*t) for i in range(3))
        for x in range(w): px[x,y]=c
    return im
def composite_mixer(lang):
    suf='_ar' if lang=='ar' else ''
    base=Image.open(G+f'shot_sounds{suf}.png').convert('RGB')
    sheet=Image.open(G+f'shot_mixer{suf}.png').convert('RGB')
    dim=Image.new('RGB',base.size,(0,0,0)); base=Image.blend(base,dim,0.5)
    top=int(sheet.height*0.48)
    base.paste(sheet.crop((0,top,sheet.width,sheet.height)),(0,top))
    return base
def phone(shot,width):
    sw=width-40
    sh=int(shot.height*sw/shot.width)
    scr=shot.resize((sw,sh),Image.LANCZOS)
    r=70
    body=Image.new('RGBA',(width,sh+40),(0,0,0,0))
    d=ImageDraw.Draw(body)
    d.rounded_rectangle((0,0,width-1,sh+80),r,fill=(14,16,28,255),outline=(120,130,190,255),width=4)
    m=Image.new('L',(sw,sh),0); ImageDraw.Draw(m).rounded_rectangle((0,0,sw-1,sh+60),r-18,fill=255)
    body.paste(scr,(20,20),m)
    return body
def frame(name,lang,shot,head,sub,c1,c2,accent):
    bg=grad(c1,c2,W,H).convert('RGBA')
    d=ImageDraw.Draw(bg)
    # soft glow
    glow=Image.new('RGBA',(W,H),(0,0,0,0)); gd=ImageDraw.Draw(glow)
    gd.ellipse((W-700,H-900,W+300,H+100),fill=accent+(90,)); glow=glow.filter(ImageFilter.GaussianBlur(120))
    bg=Image.alpha_composite(bg,glow); d=ImageDraw.Draw(bg)
    hf=font(lang,128 if lang=='en' else 118); sf=sub_font(lang,52)
    lines=head.split('\n'); y=110
    for ln in lines:
        w=d.textlength(ln,font=hf)
        d.text(((W-w)/2,y),ln,font=hf,fill=(255,255,255),features=['-liga'] if lang=='en' else None,direction='rtl' if lang=='ar' else None)
        y+=160 if lang=='en' else 175
    w=d.textlength(sub,font=sf)
    d.text(((W-w)/2,y+10),sub,font=sf,fill=accent+(255,),direction='rtl' if lang=='ar' else None)
    ph=phone(shot,880)
    # shadow
    bg.alpha_composite(ph,((W-880)//2,y+110))
    bg=bg.crop((0,0,W,H)).convert('RGB')
    bg.save(OUT+name)
spec=[
 ('sounds','Fall Asleep\nFaster','Rain · Ocean · White Noise',(30,27,92),(88,52,170),(120,220,255),
  'نم أسرع\nمع أصوات النوم','مطر · أمواج · ضوضاء بيضاء'),
 ('mixes','Mix Your Own\nSleep','Save your perfect blend',(6,70,90),(14,130,150),(255,214,120),
  'امزج\nأصوات نومك','احفظ خلطتك المفضلة'),
 ('mixer','Set Sleep\nTimer','Fades out gently',(70,28,100),(160,60,120),(255,210,130),
  'مؤقت\nالنوم','يخفت الصوت بلطف'),
 ('nature','17 Sounds,\nAll Offline','No streaming. No account.',(18,40,80),(30,90,150),(150,255,200),
  '17 صوتًا\nبدون إنترنت','بلا حساب. بلا بث.'),
 ('settings','Made for\nSweet Dreams','Dark, calm and offline-ready',(25,25,45),(70,60,130),(255,190,120),
  'مصمم لأحلام\nهادئة','داكن وهادئ ويعمل بلا إنترنت'),
]
for key,he,se,c1,c2,ac,ha,sa in spec:
    for lang,h,s in (('en',he,se),('ar',ha,sa)):
        suf='_ar' if lang=='ar' else ''
        shot=composite_mixer(lang) if key=='mixer' else Image.open(G+f'shot_{key}{suf}.png').convert('RGB')
        frame(f'frame_{key}_{lang}.png',lang,shot,h,s,c1,c2,ac)
# feature graphic
for lang in ('en',):
    pass
fg=grad((30,27,92),(88,52,170),1024,500).convert('RGBA')
sh=Image.open(G+'shot_sounds.png').convert('RGB')
ph=phone(sh,330).rotate(-6,expand=True,resample=Image.BICUBIC)
fg.alpha_composite(ph,(640,60))
d=ImageDraw.Draw(fg)
d.text((50,120),'Sleep Sounds',font=font('en',96),fill=(255,255,255))
d.text((52,235),'White Noise · Rain · Timer',font=sub_font('en',40),fill=(120,220,255))
d.text((52,300),'Free · Offline · Sleep timer',font=sub_font('en',34),fill=(230,235,255))
fg.convert('RGB').save('store/feature_graphic.png')

fa=grad((30,27,92),(88,52,170),1024,500).convert('RGBA')
sa=Image.open(G+'shot_sounds_ar.png').convert('RGB')
pa=phone(sa,330).rotate(6,expand=True,resample=Image.BICUBIC)
fa.alpha_composite(pa,(54,60))
d=ImageDraw.Draw(fa)
def rt(y,t,f,fill):
    w=d.textlength(t,font=f,direction='rtl'); d.text((974-w,y),t,font=f,fill=fill,direction='rtl')
rt(110,'أصوات النوم',font('ar',90),(255,255,255))
rt(240,'ضوضاء بيضاء · مطر · مؤقت',sub_font('ar',38),(120,220,255))
rt(310,'مجاني · بدون إنترنت · مؤقت نوم',sub_font('ar',32),(230,235,255))
fa.convert('RGB').save('store/feature_graphic_ar.png')
