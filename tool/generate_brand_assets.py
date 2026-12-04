"""Generate RotaTec's vector master and raster variants. Requires Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/branding'
OUT.mkdir(parents=True, exist_ok=True)
# A route shaped like R: origin at bottom left, loop and destination on right.
POINTS = [(30,76),(30,27),(53,27),(64,30),(70,38),(70,45),(65,53),(54,56),(31,56),(72,78)]
for name, fg, bg in [('symbol', '#50C8E8',None),('symbol-light','#007D98',None),('symbol-mono','#FFFFFF',None)]:
 poly=' '.join(f'{x},{y}' for x,y in POINTS)
 svg=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><title>RotaTec</title><polyline points="{poly}" fill="none" stroke="{fg}" stroke-width="10" stroke-linecap="round" stroke-linejoin="round"/><circle cx="72" cy="78" r="9" fill="{fg}"/><circle cx="72" cy="78" r="3" fill="#102C40"/></svg>'
 (OUT/f'{name}.svg').write_text(svg)

def symbol(size, fg, background=None):
 scale=4
 im=Image.new('RGBA',(size*scale,size*scale),background or (0,0,0,0));d=ImageDraw.Draw(im)
 factor=size*scale/100
 pts=[(round(x*factor),round(y*factor)) for x,y in POINTS]
 width=round(10*factor)
 d.line(pts,fill=fg,width=width,joint='curve')
 for x,y in pts: d.ellipse((x-width/2,y-width/2,x+width/2,y+width/2),fill=fg)
 x,y=72*factor,78*factor;r=9*factor
 d.ellipse((x-r,y-r,x+r,y+r),fill=fg)
 r=3*factor;d.ellipse((x-r,y-r,x+r,y+r),fill=background or '#102C40')
 return im.resize((size,size),Image.Resampling.LANCZOS)
for name,fg,bg in [('symbol','#50C8E8',None),('symbol-light','#007D98',None),('symbol-mono','#FFFFFF',None)]:
 symbol(512,fg,bg).save(OUT/f'{name}.png')
icon=symbol(1024,'#50C8E8','#102C40').convert('RGB')
(ROOT/'assets/icon').mkdir(parents=True,exist_ok=True)
icon.save(ROOT/'assets/icon/icon.png')
# Wordmarks have a vector text label and a PNG companion.
fontpath=str(OUT / 'DejaVuSans-Bold.ttf')
for name,fg,bg,sym in [('wordmark-light','#102C40','#FFFFFF','symbol-light'),('wordmark-dark','#FFFFFF','#102C40','symbol')]:
 source=(OUT/f'{sym}.svg').read_text();inner=source[source.index('<polyline'):source.index('</svg>')]
 (OUT/f'{name}.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 390 100"><title>RotaTec</title>{inner}<text x="110" y="65" font-family="DejaVu Sans, sans-serif" font-size="44" font-weight="700" fill="{fg}">RotaTec</text></svg>')
 im=Image.new('RGB',(1170,300),bg);im.paste(symbol(300,'#007D98' if sym=='symbol-light' else '#50C8E8',bg),(0,0))
 ImageDraw.Draw(im).text((330,62),'RotaTec',font=ImageFont.truetype(fontpath,132),fill=fg)
 im.save(OUT/f'{name}.png')
# Web and desktop branding are generated from the same source.
for name,size in [('Icon-192.png',192),('Icon-512.png',512),('Icon-maskable-192.png',192),('Icon-maskable-512.png',512)]:
 icon.resize((size,size),Image.Resampling.LANCZOS).save(ROOT/'web/icons'/name)
icon.resize((32,32),Image.Resampling.LANCZOS).save(ROOT/'web/favicon.png')
icon.save(ROOT/'windows/runner/resources/app_icon.ico',sizes=[(16,16),(32,32),(48,48),(256,256)])
