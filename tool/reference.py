"""Render original files with their CSS and JS for local visual checks."""
from pathlib import Path
import sys
from playwright.sync_api import sync_playwright

out = Path('build/reference')
out.mkdir(parents=True,exist_ok=True)
with sync_playwright() as p:
    browser=p.chromium.launch(channel='chrome',args=['--allow-file-access-from-files'])
    page=browser.new_page(viewport={'width':375,'height':780})
    page.route('https://**/*',lambda r:r.abort())
    for f in Path(r'D:\REKAT v1.8').glob('*/code.html'):
        group,code,*_=f.parent.name.split('_')
        key=group+code
        if len(sys.argv)>1 and key not in sys.argv[1:]:continue
        role=dict(s='siswa',p='guru',pa='orang-tua',di='dinas',edu='siswa',ko='guru').get(group,'')
        page.goto(f.as_uri()+'?demoRole='+role)
        page.evaluate('document.fonts.ready')
        page.screenshot(path=out/(key+'.png'),animations='disabled')
        (out/(key+'.txt')).write_text(page.locator('body').inner_text(),encoding='utf8')
        (out/(key+'.json')).write_text(page.evaluate("""JSON.stringify(Array.from(document.body.querySelectorAll('*')).filter(e=>e.offsetWidth&&e.offsetHeight).map(e=>{
          const c=getComputedStyle(e),{x,y,width,height}=e.getBoundingClientRect()
          return [e.tagName,e.className?.baseVal??e.className,e.innerText?.trim().substring(0,32),...[x,y,width,height].map(Math.round),c.backgroundColor,c.color,c.fontFamily,c.fontSize,c.fontWeight,c.lineHeight,c.borderRadius,c.boxShadow,c.backgroundImage,e.getAttribute('src')]
        }))"""),encoding='utf8')
    browser.close()
