import { Run, S, isChat } from './Story'
import { CLUE, WARNING, HALF, ECHOES } from './Evidence'

export const PEOPLE: string[] = ['小龙女','我老公纸片人','旺柴娘','黑猫警长','云朵棉花糖','行楷','大官人','我']
export const SEALS: string[] = ['龙','纸','柴','警','云','楷','大','我']
export const MOOD: string[] = ['#B8D6D5','#E6BBA3','#DCC394','#AACCE2','#E7CFD3','#B6D3C3','#C3C7E0','#FADEAC']
export const REPLIES: string[] = ['你现在安全吗？身边有人吗？','水仙，我把你写的每一个字，都认真读完了。']
export const WISH: string = '愿每一个曾被困住的人，都有光明的未来。'
export class Line {
  who: number
  text: string
  constructor(who: number, text: string) {
    this.who = who
    this.text = text
  }
}
export function messages(r: Run, page: S): Line[] {
  switch (page) {
    case S.Joined: return [
      new Line(4,'我才被同事叫走一会儿，回来就锁了？'),
      new Line(2,'连更三章，完结，接着就被锁了。'),
      new Line(1,'我留了几页日记，咱们一起看看。'),
      new Line(0,'那警长呢？她是怎么找到这篇文的？')]
    case S.Authors: return [
      new Line(2,'我以前是记者，采访过那所学校。刚翻到一张旧报纸。'),
      new Line(1,'“唐果”说她跑接力、准备艺考。哪一件对得上？'),
      new Line(3,'我是警察。大家只核对已经公开的内容，别发住址。')]
    case S.Adjacent: return [
      new Line(1,'“唐果”认识这么多人，怎么和林水仙一次对话都没有？'),
      new Line(2,'她连一句台词都没有。'),
      new Line(0,'校长、守门的大爷、发令的老师也都没说过话呀。')]
    case S.Missing: return [
      new Line(4,'陈曦从学校出来以后，就一直联系不上。'),
      new Line(2,'跑最后一棒的陈曦？我刚还在看她爸爸陈文逸那篇采访。'),
      new Line(3,'在找。有人见她上了车，看看这条行程。')]
    case S.Located: return [
      new Line(3,'古城那边有消息了。陈曦找到了，人是安全的。'),
      new Line(4,'好。好。'),
      new Line(1,'等一下。那扇从里面推不开的窗，又是谁的？')]
    case S.Remainder: return [
      new Line(2,'有朋友、跑接力、攒钱去艺考，写的是陈曦。'),
      new Line(1,'另一个人只敢写“我很好”。两个人，用了同一个名字。'),
      new Line(5,'回到那座桥。楼上的人，从头到尾都在。')]
    case S.Question: return [
      new Line(2,'谁站在桥上？'),
      new Line(0,'你们看到这里，觉得她该怎么办？'),
      new Line(1,'等一下，我把那一段再读一遍。')]
    case S.Dates: return [
      new Line(3,'唐果20Y1年休学，年底她们就搬到了一个很偏的地方，Z不要她了。'),
      new Line(3,'以及……我好像知道她最后一年为什么会写错日期了。'),
      new Line(2,ECHOES[0]),
      new Line(0,ECHOES[1]),
      new Line(1,ECHOES[2])]
    case S.At: return [
      new Line(3,'群友清点群里人来历的时候漏过了我，只有你问了，但是当时没人回答，给我几分钟，我回答你 @小龙女')]
    case S.Arrivals: return [
      new Line(6,'哈？'),
      new Line(1,'什么情况？'),
      new Line(4,'小龙女怎么了？'),
      new Line(2,'等等，这语气……警长的第一个皮下回来了？')]
    case S.OneOfYou: return [
      new Line(3,'我不是谁报警招来的，也不是随便误闯了一篇文，“火眼金睛”看出了不对劲就开始调查的“神探”。我和云朵一样，是被身边的人拉来的，在这个群里，你来自“三次元”的读者不止云朵一个，我也是。')]
    case S.Readers: return [
      new Line(6,'……'),
      new Line(6,'你的读者……颤抖……这句话不是我理解的那个意思，不是吧？'),
      new Line(1,'你是谁？？？ @小龙女'),
      new Line(5,'大家都不要说话！不要刷警长的屏！')]
    case S.Diagnosis: return [
      new Line(3,'把这篇文推给我的人以为我不会看的，因为我从来不关心她在干什么、想什么，只希望她少做用不着的事、少给我惹麻烦——所以她很快又撤回了。如果是平时，我会骂她不好好读书看网文，然后忽略她，但是我在那天上午刚拿到自己的肺癌诊断通知书，所以我干了点跟平时不一样的事。'),
      new Line(3,'我虽然骂了她，也去看了你。')]
    case S.Ask:
    case S.Silence: return [
      new Line(3,'林水仙，你在看的话，回复我点什么好吗？')]
    case S.Dot: return [
      new Line(3,'林水仙，你在看的话，回复我点什么好吗？'),
      new Line(0,'。')]
    case S.Answer:
      if (r.reply === 1) return [new Line(7,REPLIES[0])]
      return [new Line(7,REPLIES[1]),new Line(0,'……连最后那篇日记也看了？'),new Line(0,'我在老家的池塘边。路口有盏灯。他过来了。')]
    case S.VoiceA: return [
      new Line(1,'水仙，我以前把行李寄在车站。寄存柜按小时收钱，我就抱着包在候车室坐到天亮。'),
      new Line(1,'现在我靠写故事付房租。家里有把备用钥匙，一直没找到给谁。')]
    case S.VoiceB: return [
      new Line(2,'我辞职那天，蹲在楼道里哭。对门阿姨来来回回倒了三回垃圾。'),
      new Line(2,'第四回她端了碗面，坐下来，陪我吃完了。'),
      new Line(4,'有一年，我也没能去上学。后来有人替我把那一年缺的笔记，一页页留了下来。')]
    case S.VoiceC: return [
      new Line(3,'我妹就在我旁边。刚才我想叫她一声，她以为我又要骂她。'),
      new Line(3,'我跟她说，谢谢你把这篇文发给我。'),
      new Line(1,'水仙，你不急着回。我们在这儿。')]
    default: return []
  }
}
export function logPages(r: Run, pending: boolean = false): S[] {
  const out: S[] = []
  for (let i = S.Joined; i <= r.stage; i++) {
    if ((pending && i===r.stage) || i === S.Silence) continue
    if (isChat(i) || i === S.Question) out.push(i)
  }
  return out
}
export function excerpt(r: Run): string {
  return '这不是小说。'
}
export class Mark {
  title: string
  body: string
  art: string
  constructor(title: string, body: string, art: string) {
    this.title = title
    this.body = body
    this.art = art
  }
}
export function notes(r: Run, pending: boolean = false): Mark[] {
  const a: Mark[] = []
  const p = r.stage
  if (p >= S.Spell) a.push(new Mark('听话咒','我听话。我爱妈妈。我很好。我相信一切都会变好。我对生活充满感激。\n\n“妈妈……我今天没有往水里去。”','room'))
  if (p >= S.Scar) a.push(new Mark('划掉的那行字','“'+CLUE+'”\n\n好几道墨迹挤在一起，纸背都划破了。','room'))
  if (p >= S.Comments) a.push(new Mark('日记的第一页','20Y3 年 3 月 17 日　星期五　晴\n\n生日快乐，唐果。\n死日快乐，我。\n从今天以后，我就是你，你就是我了。','ghost'))
  if (p >= S.Deleted) a.push(new Mark('刚刚被删掉的评论','“'+excerpt(r)+'”\n\n《当鬼》刚刚完结，正文已被锁定。\n清水文学城只留下几行字。','place1'))
  if (p>S.Byline || (p===S.Byline && r.bits===1)) a.push(new Mark('校报的折角','“我在终点等我女儿陈曦。”\n\n受访家长　陈文逸\n后来刊出的照片，是陈文逸工作室提供的。','place5'))
  if (p >= S.Adjacent) a.push(new Mark('没有台词的人','旧报纸和“唐果”的日记里，都有那一场接力赛。跑最后一棒的是陈曦。另一个在两处都出现的名字是林水仙。她在日记里一句话也没有。','place5'))
  if (p>=S.Route) a.push(new Mark('古城路口','蓝白校服、绿箱子、街尽头的钟楼。\n\n一张照片同时拍到了陈曦和那只行李箱。她身边还有另一个女孩。','street'))
  if (p>S.Located || (p===S.Located && !pending)) a.push(new Mark('往左拐','顺着钟楼的方向，过路口往左。她们曾在水晶宫过生日。\n\n古城那边有回音了。陈曦已经找到，人是安全的。','care'))
  if (p>=S.Margin) a.push(new Mark('日记的页边','“'+WARNING+'我把纸条折了四折，还是没敢递出去。”\n\n“不听话，电话就要被收走。只有他能打进来。”','diary'))
  if (p >= S.Resonance) a.push(new Mark('谁在楼上','“我在楼上，看他们一页一页地读我。没有人抬头。”\n\n小龙女问，“你们看到这里，觉得她该怎么办？”','place2'))
  if (p>=S.Archive) a.push(new Mark('她回的是后一句','大家都在追问休学。小龙女只问了句“为什么呀？”\n\n她回的是写错日期那条消息。','place1b'))
  if (p>=S.Contrast) a.push(new Mark('话头被带开了','有人说写法变了，她说是输入法。有人问起林水仙，她列出了一串别人的名字。\n\n两次，话都停在她那里。','place1'))
  if (p>=S.Traces) a.push(new Mark('同一个账号','刚才是小蛙在用姐姐缪妙的账号。线下查到，小龙女的新账号出现在林水仙老家。','place3'))
  if (p >= S.Ponds) a.push(new Mark('最后一条留言','新号的定位在林水仙老家。这个账号还在陈文逸工作室留下了一句话。\n\n“我等你到日落，不来，你就再也见不到她了，你知道我在哪儿。”','place3'))
  if (p>S.Dot || (p===S.Dot && !pending)) {
    a.push(new Mark('听话的代价','那年，她因为“不听话”被剥夺了对外通信的权利。只有陈文逸能联系到她。后来他换了号码，也换了工作室地址。她只好一次次注册新号，给客服留言。','place1b'))
    a.push(new Mark('替活人','“没想到死后第十八年，我被一个人抓去，变成了她的‘替活人’。”\n\n扮演另一个人，连一句“我不好”都说不出口。她把那句话藏在了故事里。','room'))
    a.push(new Mark('一个句号','水鬼、唐果、小龙女。林水仙把说不出口的经历和陈曦的生活写进同一篇《当鬼》。读者在找她，她也一直在读大家的留言。','ghost'))
  }
  if (p>=S.Unsent) a.push(new Mark('岸上的声音','陈文逸先喊了声“陈曦”。\n\n“跟我回去。家里的事，轮不到别人管。”\n\n“你把她藏哪儿了？”','arrival'))
  if (p>=S.Choice) a.push(new Mark('没发出去的话','“'+HALF+'”\n\n输入框里，那半句被我一个字一个字删掉了。','place1b'))
  if (p >= S.Dispatch) a.push(new Mark('我的第一句话','“'+REPLIES[r.reply-1]+'”\n\n'+(r.reply===1?'消息停在这里。赶路的人沿着旧址继续往前。':'她说，老家池塘的路口有盏灯。消息转给了正在赶来的民警。'),'road'))
  return a
}
export function hint(r: Run): string {
  const p = r.stage
  if (p === S.Threshold) return '轻点门边漫进来的水，靠近书桌。'
  if (p === S.Portrait) return '台灯的右边，摆着一个黑色相框。'
  if (p === S.Paper) return '相框和日记中间，压着一张黄纸。'
  if (p === S.Notebook) return '书桌最右侧，旧日记夹着一条红书签。'
  if (p===S.Spell) return '纸的下缘多了几笔。把目光停在那里，或轻点划痕。'
  if (p===S.Scar) return '字迹会慢慢淡去。轻点划痕能再看一次，也可以从手记重读。'
  if (p === S.Reader) return '桌上的手机亮了。点开《当鬼》读者群。'
  if (p===S.Parallel) return !r.bits ? '日记写了交棒的顺序，校报写了她擅长什么。' : '再找找名册里出现的人。'
  if (p===S.Byline) return '照片下还有一段采访。轻点右下角的折页。'
  if (p===S.Missing) return '点开群里发来的行程消息。'
  if (p===S.Ticket) return '车票的终点和日记里过生日的地方，应该能对上。'
  if (p===S.Street) return '留意她们背着和拖着的东西。再顺着路往前看，有一座高楼。'
  if (p===S.Route) return '路口拍下的照片里，钟楼在正前方。日记记下了她们转弯的方向。'
  if (p===S.Question) return '谁越过眼前的景物，在问接下去该怎么办？'
  if (p===S.Align) return '桥上的人读着故事，谁在楼上看他们读？'
  if (p===S.Why) return '两句消息接连出现。一句可以接好几条回复。找找小龙女那行残留的引文。'
  if (p===S.Archive) return '留意问话之后，哪两次有人替异常找了别的解释。'
  if (p===S.Recipient) return '翻到手记里的《校报的折角》。那场接力赛，谁在终点等女儿？'
  if (p === S.Choice) return '选你想先说的一句话。两种回答都能继续。'
  if (p === S.Key) return '在画面上向上滑动，也可以轻点右上方的亮窗。'
  if (p === S.End) return '在「回到分岔」重读另一种选择，或回到书封，换一篇。'
  return '按右下角的提示继续。打开「手记」可以重读来信和已经找到的片段。'
}
export function solution(r: Run): string {
  const p=r.stage
  if (p===S.Parallel) return '先连右边的陈曦，再连下方的林水仙。'
  if (p===S.Ticket) return '选乙。她在古城下车。'
  if (p===S.Street) return '点左边女孩的书包、右下方的绿色行李箱和街道上方的钟楼。顺序不限。'
  if (p===S.Route) return '点“下车处”退回起点。再依次点梧桐路口、水晶宫，核对行程。'
  if (p===S.Question) return '点中间那条小龙女发来的消息。'
  if (p===S.Align) return '选丙。楼上的人也在看着大家。'
  if (p===S.Why) return '三条回复从上到下对应甲、乙、甲。再点核对。'
  if (p===S.Archive) return '选右上角的输入法和左下角的配角两条。再点并排读。'
  if (p===S.Recipient) return '把日记里的那句话连到陈文逸。校报里说他在终点等女儿陈曦。'
  return ''
}
