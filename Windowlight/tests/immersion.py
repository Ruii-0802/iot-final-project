"""Fresh, unmodified defaults. Verify actual mouse dwell, timed text, cross-reading and return."""
import sys,re,json,subprocess
from pathlib import Path
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parents[1]
html=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else root/'build/桥头楼上_离线试玩.html'
out=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else root/'build/immersion'
out.mkdir(exist_ok=True,parents=True)
subprocess.run(['node',str(root/'tests/routes.cjs'),str(out/'paths.json')],check=True)
routes=json.loads((out/'paths.json').read_text('utf8'))
result={'mode':'默认设置 / 自动过场 / 鼠标','pass':[],'clocked':[],'errors':[],'external':[]}
def scene(name):
    pg.locator('#stage[data-scene="'+name+'"]').wait_for(timeout=11000)
def btn(k):
    return pg.locator('[data-action="'+k+'"]').first
def act(k):
    btn(k).click(timeout=9000)
def text():
    return re.sub(r'\s+','',pg.locator('#art').inner_text())
def check(tag,fact):
    assert fact,(tag,text())
    print('PASS',tag,flush=True)
    result['pass'].append(tag)
def snap(name):
    pg.screenshot(path=str(out/(name+'.jpg')),quality=92)
def run(path,first,skip=False):
    current=first
    for r in path['rows']:
        p=r['p']
        if current and p!=current:continue
        current=''
        scene(p)
        if r['delay']:
            result['clocked'].append(p)
            continue
        if btn('reveal').count():
            if p=='Dates':
                pg.wait_for_timeout(640)
                check('消息逐条出现','为什么呀' not in text())
            if btn('reveal').count():act('reveal')
        if p=='Spell':
            btn('listen').wait_for()
            check('划痕尚未显字','听话就不会挨打' not in text())
            el=pg.locator('[aria-label="辨认划痕"]')
            el.hover()
            pg.wait_for_timeout(150)
            pg.mouse.move(15,40)
            pg.wait_for_timeout(930)
            scene('Spell')
            check('移开鼠标取消辨认',bool(btn('listen').count()))
            el.hover()
            scene('Scar')
            check('鼠标停留显字','爸爸说，听话就不会挨打。' in text() and '陈文逸' not in text())
            pg.mouse.move(15,40)
            pg.wait_for_timeout(480)
            snap('01-hover')
            continue
        if p=='Scar':
            pg.get_by_text('只剩几道深深的划痕。',exact=False).first.wait_for(timeout=12000)
            check('字迹淡去','挨打' not in text())
            snap('02-soaked')
            act('again')
            check('划痕可以重读','挨打' in text())
        if p=='Byline':
            if r['bits']==0:check('名字藏在折角下面','陈文逸' not in text())
            else:check('翻开后出现父亲姓名和工作室',all(k in text() for k in ['我在终点等我女儿陈曦','陈文逸工作室','受访家长']))
        if p=='Ponds':
            check('先认出收件人，再看原留言','陈文逸工作室' in text() and '我等你到日落' in text())
        if p=='Danger':
            check('先喊女儿的名字','陈曦！' in text() and '轮不到' not in text())
            btn('n').wait_for()
            check('再说跟我回去','跟我回去。家里的事，轮不到别人管。' in text())
        if p=='Facing':
            check('沉默停顿','你把她藏哪儿了' not in text())
            btn('n').wait_for()
            check('追问','你把她藏哪儿了？' in text())
        if p=='Unsent':
            btn('n').wait_for()
            check('半句停在草稿里','原来日记里说的‘他’……' in text() and '未发送' in text() and '施暴者' not in text())
            snap('03-unsent')
        act(r['k'])
    scene('End')
with sync_playwright() as driver:
    b=driver.chromium.launch(channel='msedge',headless=True)
    pg=b.new_page(viewport={'width':1476,'height':684},locale='zh-CN')
    pg.set_default_timeout(11000)
    pg.on('pageerror',lambda e:result['errors'].append(str(e)))
    pg.on('request',lambda x:result['external'].append(x.url) if x.url.startswith(('http:','https:')) else None)
    try:
        pg.goto(html.as_uri(),timeout=35000)
        scene('Title');act('start')
        run(routes[0],'Threshold')
        check('默认第一篇入藏','断章' in text() and '1/2' in text())
        act('cross');snap('04-cross');act('close')
        check('取消保留篇末','断章' in text() and '1/2' in text())
        act('cross');act('through');scene('VoiceC')
        pg.reload(timeout=35000)
        scene('Title')
        check('换篇接读后重新载入，尚未提前入藏','第二篇' in text() and '1/2' in text())
        act('start');run(routes[3],'VoiceC')
        check('第二篇需要亲手接钥匙后入藏','接住钥匙的人' in text() and '2/2' in text())
        snap('05-complete')
        act('cross');run(routes[0],'Bridge')
        check('重温另一篇回到收藏','断章' in text() and btn('home').count() and not btn('cross').count())
        act('home')
        check('返回收藏页',pg.locator('#stage').get_attribute('data-panel')=='collection')
        act('close')
        check('回放后原进度不变','第二篇' in text() and '回看篇末' in text() and '2/2' in text())
        assert not result['errors'] and not result['external']
    except Exception as e:
        result['failure']=str(e)[:720]
        print('FAIL',pg.locator('#stage').get_attribute('data-scene'),text()[:260])
        snap('FAIL')
        raise
    finally:
        (out/'result.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),'utf8')
        b.close()
