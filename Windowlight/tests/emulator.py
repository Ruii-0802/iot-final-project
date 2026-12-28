"""Regression runner for a local API 17 virtual phone. Changes only the disposable QA bundle's progress.
Run the -TestBundle build first. The main game's package is never selected here."""
from pathlib import Path
import sys,subprocess,json,os,time,argparse,re
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--out',type=Path,default=root/'build/emulator')
parser.add_argument('--target',default='127.0.0.1:5555')
parser.add_argument('--rows',default='0 1 2 3',help='Space-separated path indexes; optionally append -step to resume')
parser.add_argument('--lean',action='store_true',help='Check the same text and gestures with only checkpoint screenshots')
parser.add_argument('--resume',action='store_true',help='Continue on the current test screen with manual mode already selected')
parser.add_argument('--hdc',default=str(Path(os.environ.get('DEVECO_ROOT','D:/DevEco Studio'))/'sdk/default/openharmony/toolchains/hdc.exe'))
args=parser.parse_args()
package='com.qiaotou.lanterncheck'
device=[args.hdc,'-t',args.target]
here=args.out.resolve()
dest=here/'native'
photos=here/'shots'
dest.mkdir(parents=True,exist_ok=True)
photos.mkdir(parents=True,exist_ok=True)
subprocess.run(['node',str(root/'tests/routes.cjs'),str(here/'routes.json')],check=True)
cfg=json.loads((here/'routes.json').read_text('utf8'))
def send(*cmd):
    z=subprocess.run(device+list(cmd),capture_output=True,timeout=34)
    s=(z.stdout+z.stderr).decode('utf8','replace').strip()
    if z.returncode or '[Fail]' in s:raise RuntimeError(s)
    return s
def shell(*cmd):
    return send('shell',*cmd)
def focus():
    dump=shell('aa','dump','-a').split('ExtensionRecords:')[0]
    if not any('bundle name ['+package+']' in b and re.search('state #FOREGROUND\\s+start',b) for b in dump.split('Mission ID #')[1:]):
        raise RuntimeError('QA game not in foreground. No further input will be sent.')
def guard():
    if shell('param','get','const.product.model').strip()!='emulator':raise RuntimeError('Virtual phone only')
    if package not in shell('bm','dump','-a'):raise RuntimeError('Please install the -TestBundle build on the virtual phone')
def cap(name):
    focus()
    path='/data/local/tmp/windowlight_test.jpeg'
    shell('snapshot_display','-w','1280','-h','593','-f',path)
    send('file','recv',path,str(photos/(name+'.jpeg')))
def layout(name):
    dev='/data/local/tmp/windowlight_view.json'
    f=here/(name+'.json')
    focus()
    shell('uitest','dumpLayout','-p',dev)
    send('file','recv',dev,str(f))
    return json.loads(f.read_text('utf8'))
def conv(x,y):
    w,h=screen
    scale=min(w/820,h/380)
    return str(round(w*.5+(x-410)*scale)),str(round(h*.5+(y-190)*scale))
def swipe(x,y,X,Y,speed):
    focus()
    shell('uitest','uiInput','swipe',*conv(x,y),*conv(X,Y),str(speed))
def scan(name='view'):
    raw=layout(name)
    texts=[];actions={}
    def visit(n):
        a=n['attributes'];key=a.get('key','')
        if a.get('type')=='Button' and key.startswith('action-'):
            x,y,r,b=map(int,re.findall(r'-?\d+',a['bounds']))
            if key[7:] not in actions:actions[key[7:]]=[(x+r)//2,(y+b)//2]
        if a.get('text') and a['type']=='Text':texts.append(a['text'])
        for q in n.get('children',[]):visit(q)
    visit(raw)
    assert actions or texts,'no game data, stopped'
    return actions,texts
def wait_for(k,t=6):
    start=time.monotonic()
    while time.monotonic()-start<t:
        a,txt=scan()
        if k in a:return a,txt
        time.sleep(.22)
    raise RuntimeError((k,'unavailable',a,txt[:4]))
def tap(a,k):
    focus()
    shell('uitest','uiInput','click',str(a[k][0]),str(a[k][1]))
    time.sleep(.155)
def act(k):
    a,_=wait_for(k)
    tap(a,k)
def set_manual():
    a,txt=scan()
    if 'settings' not in a:act('pause')
    act('settings')
    a,txt=wait_for('instant')
    for name in ['instant','motion']:
        a,txt=scan()
        title='消息直接显示' if name=='instant' else '减弱动效，手动切镜'
        if txt[txt.index(title)+1]=='关':tap(a,name)
    act('close')
    a,t=scan()
    if 'restart' in a:tap(a,'close')
def trial(i,start=0,through=100,capture=True):
    path=cfg[i]
    output=dest/f'trial{i}.json'
    log=[]
    if start and output.exists():log=json.loads(output.read_text('utf8'))[:start]
    if not start:
        a,txt=scan()
        if 'books' not in a:
            if 'home' in a:tap(a,'home')
            else:
                if 'close' in a:act('close')
                act('pause');act('home')
        act('books')
        if i==0:cap('shelf')
        act('vol'+str(path['v']))
        a,txt=scan()
        if not ('水从门缝漫进去。' in ''.join(txt)):
            if 'restart' not in a:
                if 'pause' in a:act('pause')
                else:raise RuntimeError('unexpected window')
            act('restart');act('yes')
    for j,row in enumerate(path['rows']):
        if j<start:continue
        if j>=through:return
        p=row['p'];k=row['k'];name=f'T{i}-{j:02d}-{p}'
        try:
            a,txt=wait_for(k)
            observed=re.sub(r'\s+','',''.join(txt))
            expected=row['sample']
            if expected and expected not in observed:
                time.sleep(.34);a,txt=scan()
                observed=re.sub(r'\s+','',''.join(txt))
                assert expected in observed,(expected,observed)
            if i==0 and p=='Ticket':
                tap(a,'a');a,tt=wait_for('b')
                assert any('学校是' in x for x in tt)
                cap('miss')
                act('help');cap('hint');act('close')
                a,txt=wait_for(k)
            if i==0 and p=='Dates':
                cap('before_stop')
                print('FORCE-STOP',shell('aa','force-stop',package),flush=True)
                time.sleep(.6)
                print('START',shell('aa','start','-a','EntryAbility','-b',package),flush=True)
                time.sleep(1.35)
                focus()
                act('start')
                a,tt=wait_for(k)
                assert txt==tt,(txt,tt)
                cap('after_restart')
                print('RESTORED',p,flush=True)
            if i==0 and p=='Choice':
                act('notes');cap('notes')
                act('log');cap('log')
                act('prev');act('more');act('close')
                a,txt=wait_for(k)
            if capture and not args.lean and (i in [0,1] or p in ['Spell','Key','Whistle','Caught','Answer','Dispatch','Blessing','See','Choice','Byline','Street','Scar','Why','Facing']):
                cap(name)
            print(i,j,p,k,flush=True)
            if i==1 and (p in ['Ticket','Align','Recipient'] or p=='Parallel' and row['bits']!=3):
                x,y={'Parallel':(384,169 if row['bits']==0 else 243),'Ticket':(315,268),'Align':(319,180),'Recipient':(362,208)}[p]
                swipe(x,y,row['x'],row['y'],1630)
            elif i==1 and p=='Street' and k!='n':
                swipe(120,172,row['x'],row['y'],1110)
            elif i==1 and p=='Why' and k!='n':
                swipe(437,124+78*len(row['draft']),213,132+110*('abcdef'.index(k)%2),1280)
            elif i==1 and p=='Key':
                swipe(450,263,457,87,1300)
            else:tap(a,k)
            log.append([j,p,k,txt])
            output.write_text(json.dumps(log,ensure_ascii=False,indent=1),'utf8')
        except Exception:
            cap('FAIL'+name)
            raise
    a,txt=wait_for('home')
    end=['断章','接住钥匙的人'][path['ending']]
    assert end in txt and '篇终' in txt,txt
    cap('T'+str(i)+'-99-End')
    log.append([len(path['rows']),'End',end,txt])
    output.write_text(json.dumps(log,ensure_ascii=False,indent=1),'utf8')
    print('PASS',i,end,flush=True)

if __name__=='__main__':
    guard()
    if not args.resume:
        shell('aa','force-stop',package)
        time.sleep(1)
        print(shell('aa','start','-a','EntryAbility','-b',package),flush=True)
        time.sleep(2.8)
    bounds=layout('start')['attributes']['bounds']
    x0,y0,x1,y1=map(int,re.findall(r'-?\d+',bounds))
    screen=[x1-x0,y1-y0]
    assert screen[0]>screen[1],screen
    print('device pixels',screen,flush=True)
    if not args.resume:
        cap('home-initial')
        set_manual()
    for arg in args.rows.split():
        trial(*[int(x) for x in arg.split('-')])
    act('home');act('collection')
    cap('collection')
    a,text=scan()
    if len(args.rows.split())==4:
        assert all('end'+str(i) in a for i in range(2)),text
        for i in range(2):
            act('end'+str(i))
            for _ in range(12):
                a,txt=scan()
                if 'home' in a:break
                if '结尾回放' in txt and ('灯还亮着' in txt or '断章' in txt):raise RuntimeError('Header conflict')
                for k in ['n','t','u','reveal']:
                    if k in a:
                        if k=='u' or '已锁定' in txt:cap('replay'+str(i))
                        tap(a,k);break
                else:time.sleep(.45)
            a,txt=wait_for('home')
            assert '回放完毕' in txt,txt
            tap(a,'home')
        print('REPLAYED',2,flush=True)
    act('close');cap('home-final')
    print('COMPLETED',flush=True)
