"""Read back every available notebook and chat page using only the offline player's buttons."""
import json,subprocess,re,sys
from pathlib import Path
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parents[1]
html=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else root/'build/桥头楼上_离线试玩.html'
out=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else root/'build/reader'
out.mkdir(parents=True,exist_ok=True)
subprocess.run(['node',str(root/'tests/routes.cjs'),str(out/'routes.json')],check=True)
paths=json.loads((out/'routes.json').read_text('utf8'))
result={'cases':[],'notes':[],'logs':[],'overflows':[],'errors':[]}
def stage(name):
    p.locator('#stage[data-scene="'+name+'"]').wait_for(state='attached')
def hit(k):
    p.locator('[data-action="'+k+'"]').first.click(timeout=4900)
def txt():
    return re.sub(r'\s+','',p.locator('#art').inner_text())
def save():
    (out/'reader.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),'utf8')
def measure(note):
    hidden=p.locator('#art .label').evaluate_all("""ls=>ls.filter(e=>{
       const a=e.firstChild;
       return a.offsetHeight>e.offsetHeight+2||a.scrollWidth>a.offsetWidth+3
    }).map(e=>[e.innerText.slice(0,30),e.firstChild.offsetHeight,e.offsetHeight])""")
    if hidden:result['overflows'].append([note,hidden])
def backpages(label,kind):
    records=[]
    for i in range(60):
        v=txt()
        measure(str(label)+' '+kind+' '+str(i))
        records.append(v)
        if not p.locator('[data-action=prev]').count():break
        hit('prev')
    assert len(records)<60
    first=v
    assert '1/'+str(len(records)) in first
    for t in records[:-1][::-1]:
        hit('more')
        assert txt()==t
    assert not p.locator('[data-action=more]').count()
    result[kind].append({'path':label,'uniquePages':len(records),'checkedBothDirections':True})
    print('PASS',label,kind,len(records),flush=True)
    return records
def audit(path):
    hit('notes')
    stage('VoiceC')
    note=backpages(path,'notes')
    all_notes=''.join(note)
    assert '妈妈……我今天没有往水里去。' in note[-1] and '古城路口' in all_notes
    for expected in ['这不是小说。','听话就不会挨打','校报的折角','受访家长陈文逸','不要告诉他','你把她藏哪儿了？','没发出去的话']:
        assert expected in all_notes,expected
    hit('log')
    msgs=backpages(path,'logs')
    assert any('肺癌诊断通知书' in v for v in msgs)
    assert any('你们看到这里，觉得她该怎么办？' in v for v in msgs)
    if path==0:
        assert not any('我在老家的池塘边' in v for v in msgs)
        assert any('你现在安全吗？身边有人吗？' in v for v in msgs)
    else:
        assert any('我在老家的池塘边' in v for v in msgs)
        assert '我把你写的每一个字' in ''.join(msgs)
    assert '原来日记里说的' not in ''.join(msgs)
    hit('close')
    result['cases'].append('独立手记和发言 '+str(path))
    save()
def route(path,from_fork=False):
    rows=paths[path]['rows']
    if not from_fork:
        hit('books');hit('vol'+str(paths[path]['v']))
    else:rows=rows[next(i for i,r in enumerate(rows) if r['p']=='Choice'):]
    for r in rows:
        s=r['p'];stage(s)
        if not from_fork and s=='VoiceC':audit(path)
        if s=='Whistle' or s=='Comments':p.locator('[data-action=t]').wait_for()
        if s=='Spell':p.locator('[data-action=listen]').wait_for()
        hit(r['k'])
    stage('End')
with sync_playwright() as driver:
    b=driver.chromium.launch(channel='msedge',headless=True)
    p=b.new_page(viewport={'width':1024,'height':768},locale='zh-CN')
    p.set_default_timeout(7150)
    p.on('pageerror',lambda e:result['errors'].append(str(e)))
    try:
        p.goto(html.as_uri(),timeout=42000)
        stage('Title')
        hit('settings');hit('instant');hit('motion');hit('close')
        route(0);hit('home')
        route(1)
        assert '接住钥匙的人' in txt()
        hit('forks');hit('reply');hit('close');hit('close')
        stage('End')
        hit('forks');hit('reply');hit('yes')
        stage('Choice')
        result['cases'].append('取消回退与确认回退')
        route(3,True)
        assert '接住钥匙的人' in txt() and '2/2' in txt()
        hit('home');hit('collection')
        assert p.locator('[data-action^=end]').count()==2
        hit('end0');stage('Bridge');hit('pause');hit('home')
        assert p.locator('#stage').get_attribute('data-panel')=='collection'
        hit('close');hit('start');stage('End')
        assert '接住钥匙的人' in txt() and '2/2' in txt()
        result['cases'].append('跨篇回放后仍在原来的结尾')
        hit('restart');hit('yes');stage('Threshold')
        hit('pause');hit('home');stage('Title')
        assert '2/2' in txt()
        hit('books');hit('vol0');stage('End');assert '断章' in txt()
        result['cases'].append('重读第二篇不影响第一篇及两个收藏')
        assert not result['errors'] and not result['overflows'],result
        result['complete']=True
        print('PASS',result['cases'],flush=True)
    except Exception as e:
        result['failure']=str(e)[:340]
        p.screenshot(path=str(out/'failed.jpg'))
        raise
    finally:
        save();b.close()
