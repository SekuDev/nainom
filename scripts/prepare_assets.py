"""Build-only vector rasterizations and licensed offline fonts."""
from pathlib import Path
import urllib.request
import cairosvg
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

root=Path(__file__).resolve().parents[1]
assets=root/'assets'
fonts=assets/'fonts'
fonts.mkdir(exist_ok=True)
for folder,name,weights in [('manrope','Manrope',[400,500,600,700,800]),('plusjakartasans','PlusJakartaSans',[400,600,700,800])]:
    base=f'https://raw.githubusercontent.com/google/fonts/main/ofl/{folder}/'
    vf=fonts/f'{name}-variable.ttf'
    urllib.request.urlretrieve(base+name+'%5Bwght%5D.ttf',vf)
    urllib.request.urlretrieve(base+'OFL.txt',fonts/f'{name}-OFL.txt')
    for weight in weights:
        font=TTFont(vf)
        instance=instantiateVariableFont(font,{'wght':weight},inplace=True)
        instance.save(fonts/f'{name}-{weight}.ttf')
        font.close()
    vf.unlink()
base='https://raw.githubusercontent.com/google/fonts/main/ofl/atkinsonhyperlegible/'
for name in ['AtkinsonHyperlegible-Regular.ttf','AtkinsonHyperlegible-Bold.ttf','OFL.txt']:
    urllib.request.urlretrieve(base+name,fonts/('Atkinson-OFL.txt' if name=='OFL.txt' else name))
res=root/'android/app/src/main/res'
if res.exists():
    svg=(assets/'continuum.svg').read_text()
    # Retain the same paths while applying an inset safe area to the launcher.
    inner=svg[svg.index('>')+1:svg.rindex('</svg>')]
    def render(path,px,inset,bg=None):
        path.parent.mkdir(parents=True,exist_ok=True)
        scale=1-2*inset/512
        wrap=f'<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512"><g transform="translate({inset},{inset}) scale({scale})">{inner}</g></svg>'
        cairosvg.svg2png(bytestring=wrap.encode(),write_to=str(path),output_width=px,output_height=px,background_color=bg)
    for density,px in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
        render(res/f'mipmap-{density}'/'ic_launcher.png',px,28,'#F1F8FF')
        render(res/f'mipmap-{density}'/'ic_launcher_round.png',px,28,'#F1F8FF')
        render(res/f'drawable-{density}'/'nainom_splash.png',px*3,18)
    render(res/'drawable-nodpi'/'nainom_foreground.png',432,91)
    adaptive=res/'mipmap-anydpi-v26'
    adaptive.mkdir(exist_ok=True)
    for name in ['ic_launcher','ic_launcher_round']:
        (adaptive/f'{name}.xml').write_text('<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android"><background android:drawable="@color/nainom_icon_bg"/><foreground android:drawable="@drawable/nainom_foreground"/></adaptive-icon>')
    values=res/'values'
    (values/'nainom_brand.xml').write_text('<resources><color name="nainom_icon_bg">#F1F8FF</color></resources>')
    for file in res.glob('drawable*/launch_background.xml'):
        file.write_text('<layer-list xmlns:android="http://schemas.android.com/apk/res/android"><item android:drawable="@color/nainom_icon_bg"/><item android:width="144dp" android:height="144dp" android:gravity="center" android:drawable="@drawable/nainom_splash"/></layer-list>')
    for directory in ['values-v31','values-night-v31']:
        target=res/directory
        target.mkdir(exist_ok=True)
        (target/'nainom_splash.xml').write_text('<resources><style name="LaunchTheme" parent="@android:style/Theme.Material.Light.NoActionBar"><item name="android:windowSplashScreenBackground">@color/nainom_icon_bg</item><item name="android:windowSplashScreenAnimatedIcon">@drawable/nainom_foreground</item><item name="android:windowLightStatusBar">true</item><item name="android:windowBackground">@drawable/launch_background</item></style></resources>')
