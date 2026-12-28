"""Exercise the offline player only through its public controls. Python Playwright + MS Edge."""
from pathlib import Path
import re,json,sys,time,subprocess,shutil
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parents[1]
html=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else root/'build/桥头楼上_离线试玩.html'
out=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else root/'build/web-test'
out.mkdir(exist_ok=True,parents=True)
subprocess.run(['node',str(root/'tests/routes.cjs'),str(out/'paths.json')],check=True)
paths=json.loads((out/'paths.json').read_text(encoding='utf8'))
report={'edition':'Windowlight 1.1.0','runs':[],'shots':[],'errors':[],'overflow':[],'assetErrors':[],'external':[]}
def save():
    (out/'result.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),'utf8')
def scene():
    return pg.locator('#stage').get_attribute('data-scene')
def wait_scene(p):
    pg.locator('#stage[data-scene="'+p+'"]').wait_for(timeout=5500)
def hit(k):
    c=pg.locator('[data-action="'+k+'"]').first
    c.click(timeout=5500)
def inspect(name,picture=True):
    if picture:
        pg.locator('#art img').evaluate_all('imgs=>Promise.all(imgs.map(i=>i.decode()))')
        pg.locator('#plate').evaluate('async el=>{let im=new Image(); im.src=el.style.backgroundImage.slice(5,-2); await im.decode()}')
        pg.screenshot(path=str(out/(name+'.jpg')),quality=90,timeout=13000)
        report['shots'].append(name)
    test=pg.locator('#art .label').evaluate_all("""ls=>ls.map(e=>{const span=e.firstChild;return [e.textContent.slice(0,32),e.offsetHeight,span.offsetHeight,span.offsetWidth,span.scrollWidth]}).filter(a=>a[2]>a[1]+2||a[4]>a[3]+3)""")
    if test and not any(x[0]==name for x in report['overflow']):report['overflow'].append([name,test])
    bad=pg.locator('#art img').evaluate_all('ls=>ls.filter(e=>e.complete&&!e.naturalWidth).length')
    if bad:report['assetErrors'].append([name,bad])
def observe(name):
    t=pg.locator('#art').inner_text()
    return re.sub(r'\s+','',t)
def play(n,path,allshots=False):
    hit('books')
    if n==0:inspect('01-books')
    hit('vol'+str(path['v']))
    if scene()=='End':hit('restart');hit('yes')
    trace=[]
    for j,row in enumerate(path['rows']):
        p=row['p']
        basename=f"{n+1:02d}-{j:02d}-{p}"
        wait_scene(p)
        if p=='Spell':pg.locator('[data-action=listen]').wait_for()
        if p=='Comments' or p=='Whistle':pg.locator('[data-action=t]').wait_for()
        if n==0 and p=='Paper':
            hit('c')
            assert scene()=='Paper'
            hit('help')
            inspect('00-tip')
            hit('close')
        if n==0 and p=='Ticket':
            hit('a')
            assert scene()=='Ticket'
            hit('pause')
            hit('close')
        if n==0 and p=='Street' and row['bits']==1:
            pg.reload();wait_scene('Title');hit('start');wait_scene('Street')
            assert '1/3' in observe('Street')
            report['photoResume']=True
        if n==0 and p=='Street' and row['bits']==7:
            assert '古城只有' in observe(p)
            hit('look0');assert '校服和校报里' in observe(p)
            pg.locator('[data-action=look2]').last.click()
            assert '古城只有' in observe(p) and '3/3' in observe(p)
            report['photoReview']=True
        if n==0 and p=='Route' and row['draft']=='':
            hit('b');assert '直达' in observe(p)
            hit('e');hit('n');assert '没在下车' in observe(p)
            inspect('00-route-error');hit('z');hit('help');inspect('00-map-hint')
            hit('solution');inspect('00-map-answer');hit('close');hit('close')
            report['routeCorrection']=True
        if n==0 and p=='Why' and row['draft']=='a':
            hit('c');hit('e');hit('n');assert '引文' in observe(p)
            inspect('00-quote-error');hit('c');hit('e')
            report['quoteCorrection']=True
        if n==0 and p=='Archive' and not row['draft']:
            hit('a');hit('b');hit('n');assert '附和' in observe(p)
            hit('d');assert '已经圈了' in observe(p)
            hit('z');report['markCorrection']=True
        if n==0 and p=='Recipient':
            hit('b');assert '记者' in observe(p)
            hit('help');inspect('00-name-hint');hit('close')
        if n==0 and p=='Choice':
            hit('notes')
            inspect('00-notes')
            hit('log')
            inspect('00-log')
            hit('prev')
            hit('more')
            hit('close')
        if n==0 and p=='Dates':
            pg.reload()
            wait_scene('Title')
            hit('start')
            wait_scene('Dates')
            report['reload']='Dates'
        if n==0 and p=='Parallel' and row['bits']==0:
            hit('b')
            inspect('00-mismatch')
            hit('help');hit('close')
        if n==0 and p=='Align':
            hit('b')
            assert scene()=='Align'
            hit('help');hit('close')
        if n==0 and p=='Traces':
            hit('pause');hit('forks')
            inspect('00-forks')
            hit('mystery');hit('close');hit('close')
            if pg.locator('[data-action=pause]').count()==0:hit('close')
        if n==2 and p=='Facing':
            pg.keyboard.press('Escape');assert pg.locator('#stage').get_attribute('data-panel')=='pause'
            pg.keyboard.press('Escape');assert pg.locator('#stage').get_attribute('data-panel')==''
        if n==1 and (p in ('Ticket','Align','Recipient') or p=='Parallel' and row['bits']!=3 or p=='Street' and row['k']!='n' or p=='Why' and row['k']!='n'):
            x,y={'Parallel':(384,169 if row['bits']==0 else 243),'Ticket':(315,268),'Align':(319,180),'Recipient':(362,208),'Street':(110,212),'Why':(437,124+78*len(row['draft']))}[p]
            tx,ty=row['x'],row['y']
            if p=='Why':tx,ty=206,132+110*('abcdef'.index(row['k'])%2)
            box=pg.locator('#stage').bounding_box()
            sx=box['width']/820
            pg.mouse.move(box['x']+x*sx,box['y']+y*sx)
            pg.mouse.down()
            pg.mouse.move(box['x']+tx*sx,box['y']+ty*sx,steps=10)
            inspect(basename+'drag')
            pg.mouse.up()
            report.setdefault('pairs',[]).append(p)
        elif p=='Key' and n==1:
            inspect(basename)
            box=pg.locator('#stage').bounding_box()
            pg.mouse.move(box['x']+box['width']*.45,box['y']+box['height']*.8)
            pg.mouse.down()
            pg.mouse.move(box['x']+box['width']*.45,box['y']+box['height']*.28,steps=7)
            pg.mouse.up()
            wait_scene('See');pg.wait_for_timeout(300)
            report['upGesture']='See'
        else:
            inspect(basename,allshots or p in ['Choice','Answer','Dispatch','Key','See','Caught','Blessing','Whistle','At','Diagnosis','Readers','Danger','Facing','Byline','Scar','Unsent'] and n<4)
            if row['sample'] and row['sample'] not in observe(p):
                report['errors'].append([basename,'text does not match',row['sample']])
            hit(row['k'])
        trace.append(p)
    wait_scene('End')
    title=['断章','接住钥匙的人'][path['ending']]
    assert title in observe('End')
    inspect(f'{n+1:02d}-99-End',n<4)
    report['runs'].append({'path':n,'volume':path['v']+1,'reply':path['first'],'ending':title,'steps':len(trace)})
    save()
    print('PASS',n,title,len(trace),flush=True)
    hit('home')
def setup():
    global pg
    pg=b.new_page(viewport={'width':1312,'height':608},locale='zh-CN')
    pg.on('pageerror',lambda e:report['errors'].append(str(e)))
    pg.on('request',lambda x:report['external'].append(x.url.split('?')[0]) if x.url.startswith(('http:','https:')) else None)
    pg.set_default_timeout(6500)
    pg.goto(html.as_uri(),timeout=35000)
    wait_scene('Title')
    pg.wait_for_timeout(1150)
    inspect('00-cover')
    hit('settings');hit('instant');hit('motion')
    inspect('00-settings')
    hit('credits');inspect('00-about');hit('close');hit('close')
with sync_playwright() as driver:
    b=driver.chromium.launch(channel='msedge',headless=True)
    try:
        setup()
        for i,p in enumerate(paths):
            play(i,p,i==0)
            if i==3:
                hit('collection');inspect('00-endings')
                for j in range(2):
                    hit('end'+str(j))
                    for step in range(11):
                        if scene()=='End':break
                        if scene() in ['LockedEnd','Key']:
                            inspect('replay-'+scene())
                            assert '结尾回放' in observe('') and '灯还亮着' not in observe('')
                        if scene() in ['Whistle']:pg.locator('[data-action=t]').wait_for()
                        pg.locator('[data-action=t],[data-action=n],[data-action=u]').first.click()
                    assert scene()=='End'
                    hit('home')
                    assert pg.locator('#stage').get_attribute('data-panel')=='collection'
                hit('close')
                report['replayed']=2
        print('summary',len(report['runs']),'runs',len(report['errors']),'errors',len(report['overflow']),'overflow',flush=True)
        assert not report['errors'] and not report['assetErrors'] and not report['external'] and not report['overflow']
    except Exception as e:
        print('FAIL',str(e)[:680],scene(),flush=True)
        report['failure']=str(e)[:680]
        pg.screenshot(path=str(out/'FAIL.jpg'))
        raise
    finally:
        save()
        b.close()
