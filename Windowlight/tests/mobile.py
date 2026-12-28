"""Touch and portrait tests for the offline HTML. Uses an isolated Edge context, never a personal profile."""
from pathlib import Path
import json,sys,subprocess,time,traceback
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parents[1]
doc=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else root/'build/桥头楼上_离线试玩.html'
out=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else root/'build/mobile'
out.mkdir(parents=True,exist_ok=True)
subprocess.run(['node',str(root/'tests/routes.cjs'),str(out/'paths.json')],check=True)
paths=json.loads((out/'paths.json').read_text(encoding='utf8'))
res={'test':'Edge touch emulation','passed':[],'files':[],'exceptions':[],'requests':[]}
def write():
    (out/'mobile.json').write_text(json.dumps(res,ensure_ascii=False,indent=2),'utf8')
def ok(name,detail=True):
    print('PASS',name,detail,flush=True)
    res['passed'].append({'case':name,'observed':detail});write()
def new(w,h):
    global p,cdp
    p=browser.new_page(viewport={'width':w,'height':h},device_scale_factor=2,has_touch=True,is_mobile=True,locale='zh-CN')
    p.set_default_timeout(6200)
    cdp=p.context.new_cdp_session(p)
    p.on('pageerror',lambda e:res['exceptions'].append(str(e)))
    p.on('request',lambda r:res['requests'].append(r.url.split('?')[0]) if r.url.startswith(('http:','https:','wss:','ws:')) else None)
    p.add_init_script("""(() => {
      window.sounds=[]; window.pointerLog=[];
      for (const k of ['pointerdown','pointerup','pointercancel','click'])addEventListener(k,e=>{
        const stage=document.getElementById('stage');
        window.pointerLog.push([k,Math.round(e.clientX),Math.round(e.clientY),e.target.dataset.action||e.target.id,stage?.dataset.scene]);
      },true);
      const original=AudioBufferSourceNode.prototype.start;
      AudioBufferSourceNode.prototype.start=function(...a) {
        const v=original.apply(this,a);
        window.sounds.push([this.buffer?.duration,this.context.state]);
        return v;
      }
    })()""")
    p.goto(doc.as_uri(),timeout=40000)
    expect('Title')
def tap(k):
    p.locator('[data-action="'+k+'"]').first.tap()
def expect(scene,timeout=6500):
    p.locator('#stage[data-scene="'+scene+'"]').wait_for(state='attached',timeout=timeout)
def scene():
    return p.locator('#stage').get_attribute('data-scene')
def panel():
    return p.locator('#stage').get_attribute('data-panel')
def body():
    return p.locator('#art').inner_text()
def snap(tag):
    p.wait_for_timeout(260)
    p.screenshot(path=str(out/(tag+'.jpg')),quality=92,timeout=18000)
    res['files'].append(tag)
def same(k):
    text=p.locator('#art').text_content()
    assert k in text,(scene(),k,text[-170:])
def drag(x,y,u,v):
    rect=p.locator('#stage').bounding_box()
    rotate=rect['width']<rect['height']
    def at(X,Y):
        if rotate: return [rect['x']+rect['width']*(1-Y/380),rect['y']+rect['height']*X/820]
        return [rect['x']+rect['width']*X/820,rect['y']+rect['height']*Y/380]
    def send(kind,pos):
        cdp.send('Input.dispatchTouchEvent',{'type':kind,'touchPoints':[] if not pos else [dict(x=pos[0],y=pos[1],id=1)]})
    send('touchStart',at(x,y))
    for z in range(1,9):
        send('touchMove',at(x+(u-x)*z/8,y+(v-y)*z/8))
        p.wait_for_timeout(13)
    send('touchEnd',None)
    p.wait_for_timeout(302)
def fit():
    slots=p.locator('#nav button').evaluate_all("""ls=>ls.filter(a=>{
       const b=a.getBoundingClientRect(),v=document.getElementById('safe').getBoundingClientRect();
       return b.left<v.left-1||b.top<v.top-1||b.right>v.right+1||b.bottom>v.bottom+1;
    }).map(i=>i.getAttribute('aria-label'))""")
    assert not slots,(scene(),slots)
    dims=p.locator('#art .label').evaluate_all("""ls=>ls.filter(e=>{
      const s=e.firstChild;return s.offsetHeight>e.offsetHeight+2||s.scrollWidth>s.offsetWidth+3
    }).map(e=>e.textContent.slice(0,30))""")
    assert not dims,(scene(),dims)
def portrait():
    new(390,844)
    assert p.locator('#portrait').is_visible()
    snap('portrait')
    p.locator('#rotate').tap()
    p.wait_for_timeout(800);fit()
    snap('turned')
    assert not p.locator('#portrait').is_visible()
    ok('竖屏旋转入口','390 × 844 @2x')
    tap('settings');tap('instant');tap('motion');tap('close')
    tap('books');tap('vol1')
    moves=[];layouts=0
    for j,row in enumerate(paths[1]['rows']):
        k=row['k'];s=row['p']
        expect(s)
        if s in ('Whistle','Comments'):p.locator('[data-action=t]').wait_for()
        fit();layouts+=1
        if s=='Spell':
            p.locator('[data-action=listen]').wait_for()
        if s=='Scar':
            same('爸爸说，听话就不会挨打。')
            tap('notes');same('划掉的那行字');tap('close')
            ok('被划去的句子已收录')
        if s=='Parallel' and row['bits']==0:
            drag(384,169,258,260)
            assert scene()==s and '谁跑了最后一棒？' in body()
            ok('红线没有到达目标时保留当前问题')
        if s in ('Ticket','Align','Recipient') or (s=='Parallel' and row['bits']!=3):
            x,y={'Ticket':(315,268),'Parallel':(384,169 if row['bits']==0 else 243),'Align':(319,180),'Recipient':(362,208)}[s]
            drag(x,y,row['x'],row['y']);moves.append(s)
            if s=='Align':snap('turned-match')
        elif s=='Street' and k!='n':
            drag(102,192,row['x'],row['y']);moves.append(s)
            if k=='c':
                same('3 / 3');snap('turned-photo')
                ok('放大镜松手标出三个目标')
        elif s=='Why' and k!='n':
            drag(437,124+78*len(row['draft']),209,132+110*('abcdef'.index(k)%2));moves.append(s)
            if k=='e':
                snap('turned-quotes');ok('三条回复拖到两条原话')
        elif s=='Unsent':
            same('原来日记里说的‘他’……');same('未发送');tap(k)
        elif s=='Key':
            drag(396,285,395,95)
            expect('See');moves.append('Key')
            snap('turned-lookup')
        else:
            if s in ('Choice','Diagnosis','Byline','Danger'):snap('turned-'+s)
            tap(k)
    expect('End');same('接住钥匙的人');same('篇终')
    assert len(moves)==12
    ok('竖持设备使用旋转画面完整通关',{'steps':layouts,'touchSwipes':moves})
    tap('home');tap('books');tap('vol0')
    expect('Threshold')
    for w,h in ((640,320),(844,390),(1194,834),(360,800),(932,430)):
        p.set_viewport_size({'width':w,'height':h});p.wait_for_timeout(250);fit()
        expect('Threshold')
    tap('a');expect('Portrait')
    ok('六种视口的热区与重排','640×320 / 844×390 / 1194×834 / 360×800 / 932×430 / 390×844')
    p.close()
def timing():
    new(844,390)
    tap('start');tap('a');tap('a');tap('b')
    expect('Spell');p.locator('[data-action=listen]').wait_for()
    same('我今天没有往水里去')
    for _ in range(50):
        if p.evaluate('sounds.some(a=>a[0]>4 && a[1]==="running")'):break
        p.wait_for_timeout(60)
    else:raise AssertionError('No decoded voice')
    voices=lambda:p.evaluate('sounds.filter(a=>a[0]>4 && a[1]==="running").length')
    initial=voices()
    tap('listen');p.wait_for_timeout(200);assert voices()==initial+1
    ok('低语和重播均启动解码后的声音',p.evaluate('sounds.filter(a=>a[0]>4)'))
    tap('pause');tap('settings');tap('effects');tap('close');tap('close')
    tap('listen');same('音效已关闭')
    assert voices()==initial+1
    ok('关闭音效后重听仍展示字幕和说明')
    tap('a');expect('Scar');same('爸爸说，听话就不会挨打。')
    snap('scar');p.wait_for_timeout(4350)
    assert '爸爸说，听话就不会挨打。' not in body()
    same('只剩几道深深的划痕。');snap('residue')
    tap('again');same('爸爸说，听话就不会挨打。')
    ok('黄纸线索淡去后可以点按重读')
    tap('n');tap('c');expect('Diary')
    p.wait_for_timeout(470);tap('pause')
    assert panel()=='pause'
    p.wait_for_timeout(5440);expect('Diary')
    tap('close');expect('Comments',8500)
    p.locator('#art').get_by_text('这不是小说。',exact=True).wait_for()
    snap('comment')
    expect('Deleted');assert '这不是小说。' not in body()
    tap('notes');same('这不是小说。')
    ok('暂停超过原切镜期后恢复，删评可在手记重读')
    tap('close');tap('n');tap('a');expect('Joined')
    assert p.locator('[data-action=reveal]').count()
    tap('reveal')
    p.locator('[data-action=n]').wait_for()
    tap('n');expect('Authors')
    tap('pause');tap('home');expect('Title')
    tap('books');tap('vol1');expect('Threshold')
    tap('pause');tap('home');tap('books');tap('vol0');expect('Authors')
    ok('多篇独立续读','Authors → Threshold → Authors')
    p.close()
def storage():
    new(900,414)
    tap('start');tap('a');tap('a');expect('Paper')
    # Damage only the local data of this fresh, throwaway browser context.
    key=p.evaluate("""()=>['lantern.v2.a','lantern.v2.b'].sort((a,b)=>JSON.parse(localStorage[b]).serial-JSON.parse(localStorage[a]).serial)[0]""")
    p.evaluate("k=>localStorage.setItem(k,'{')",key)
    p.reload(timeout=40000);expect('Title');same('已恢复另一份');snap('fallback')
    tap('start');expect('Portrait')
    ok('最新槽损坏后回退一条有效操作','Paper → Portrait')
    p.evaluate("""()=>{for(const k of ['a','b'])localStorage.setItem('lantern.v2.'+k,'bad')}""")
    p.reload(timeout=40000);expect('Title');same('两份记录均损坏')
    tap('start');expect('Threshold')
    ok('双槽损坏重新开始','Threshold')
    p.evaluate("""()=>{window.normalWrite=Storage.prototype.setItem;Storage.prototype.setItem=()=>{throw new DOMException('Test','QuotaExceededError')}}""")
    tap('a');expect('Portrait');same('未能保存')
    tap('pause');tap('settings');snap('storage')
    p.evaluate('()=>{Storage.prototype.setItem=window.normalWrite}')
    tap('retry')
    p.locator('#art').get_by_text('未能保存').wait_for(state='detached')
    p.reload(timeout=40000);expect('Title');tap('start');expect('Portrait')
    ok('写入失败后可继续，重试恢复读档','Portrait')
    p.close()
with sync_playwright() as play:
    browser=play.chromium.launch(channel='msedge',headless=True)
    try:
        portrait();timing();storage()
        assert not res['exceptions'] and not res['requests']
        res['completed']=True
    except Exception as e:
        traceback.print_exc()
        res['failure']=str(e)[:350]
        if not p.is_closed():
            res['pointerLog']=p.evaluate("pointerLog.slice(-22)")
            snap('failed')
        raise
    finally:
        write();browser.close()
