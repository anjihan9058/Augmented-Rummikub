(function offlineGame(){
'use strict';
const $=id=>document.getElementById(id), app=$('app'), sheet=$('sheet'),notice=$('notice');
const icons={
 star:'<path d="m12 1 3 8 8 3-8 3-3 8-3-8-8-3 8-3Z"/>',
 moon:'<path d="M21 14a9 9 0 0 1-11-11A9.3 9.3 0 1 0 21 14Z"/><path d="M18 3v6m-3-3h6"/>',
 sun:'<circle cx="12" cy="12" r="5"/><path d="M12 1v3m0 16v3M1 12h3m16 0h3M4 4l2 2m12 12 2 2M4 20l2-2M18 6l2-2"/>',
 bloom:'<path d="M12 7C15-2 24 6 17 12C26 15 18 24 12 17C9 26 0 18 7 12C-2 9 6 0 12 7Z" fill="currentColor"/><circle cx="12" cy="12" r="1.7" fill="white" stroke="none"/>',
 wave:'<path d="M2 9 Q7 4 12 8T22 7M2 16 Q7 11 12 15T22 14"/>',
 guide:'<path d="M12 6C8 3 6 3 2 4v15c4-1 6-1 10 2 4-3 6-3 10-2V4c-4-1-6-1-10 2v15"/>',
 play:'<path d="M6 3v18l15-9Z" fill="currentColor"/>',
 right:'<path d="M5 12h14m-6-6 6 6-6 6"/>',back:'<path d="M19 12H5m6-6-6 6 6 6"/>',
 close:'<path d="M5 5l14 14M19 5 5 19"/>',swap:'<path d="M3 7h17l-4-4m5 14H4l4 4"/>',
 sort:'<path d="M3 5h13M3 12h9M3 19h5m10-9v11l-4-4m4 4 4-4"/>',
 crown:'<path d="m2 6 5 5 5-8 5 8 5-5-3 12H5ZM5 21h14"/>',
 time:'<path d="M3 5v5h5m-5-1a9 9 0 1 1 1 8m8-10v6l3 2"/>',
 ring:'<ellipse cx="12" cy="12" rx="11" ry="5.5" transform="rotate(-31 12 12)"/><circle cx="12" cy="12" r="4" fill="currentColor"/>',
 stack:'<path d="m2 8 10-5 10 5-10 5ZM2 13l10 5 10-5M2 18l10 5 10-5"/>',
 prism:'<path d="M12 2 2 21h20ZM7 21l5-9 5 9"/>',
 twin:'<path d="m7 9 2 5 5 2-5 2-2 5-2-5-5-2 5-2ZM17 1l2 5 5 2-5 2-2 5-2-5-5-2 5-2Z"/>',
 target:'<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="4"/><path d="M12 1v4m0 14v4M1 12h4m14 0h4"/>',
 pulse:'<path d="M1 12h5l4-9 5 18 3-9h5"/>',
 theme:'<path d="M12 2a10 10 0 1 0 0 20q3 0 2-3c-1-3-1-5 3-5q5 0 5-4C22 6 17 2 12 2Z"/><circle cx="8" cy="9" r="1"/><circle cx="13" cy="6.5" r="1"/><circle cx="6.5" cy="14" r="1"/>'
};
const icon=k=>`<svg viewBox="0 0 24 24" aria-hidden="true">${icons[k]||icons.star}</svg>`;
const btn=(act,label,kind='',disabled=false,title='')=>`<button data-act="${act}" class="${kind}" ${disabled?'disabled':''} ${title?`title="${title}" aria-label="${title}"`:''}>${label}</button>`;
const circle=(act,key,label)=>btn(act,icon(key),'roundBtn ghost',false,label);
const suits=['만능','태양','물결','꽃잎','달'], glyph=['star','sun','wave','bloom','moon'];
const levels=['입문','보통','도전'],themes=['백자','흑요석','벚꽃','청자'];
const patterns={line:'궤도',star:'성단',twin:'쌍성',pass:'패스'};
const cards=[
 ['유성우','궤도를 만들면 7점 추가','star'],['초신성','성단을 만들면 8점 추가','sun'],['이중성','쌍성을 만들면 6점 추가','twin'],['천정의 빛','5장 이상으로 조합하면 13점 추가','crown'],
 ['일식','1 또는 9를 포함하면 5점 추가','moon'],['빛의 산란','문양 3종 이상 사용 시 6점 추가','prism'],['맥동','지난 라운드와 다른 조합을 내면 6점 추가','pulse'],['중력장','정확히 4장으로 조합하면 5점 추가','ring'],['고요한 밤','교환 없이 조합하면 4점 추가','target'],['북극성','라운드 목표를 달성하면 6점 추가','star'],
 ['별의 창고','손패를 2장 더 보유','stack'],['시간 굴절','교환 기회 1회 추가. 교환 후 조합하면 3점 추가','swap'],['프리즘','라운드마다 만능 타일을 최소 1장 보유','prism'],['섬광','지금 10점 획득. 이후 매 조합에 2점 추가','sun']
];
const goals=['태양을 포함해 조합','물결을 포함해 조합','꽃잎을 포함해 조합','달을 포함해 조합','4장 이상으로 조합','숫자 5 포함','숫자 1~3 중 하나 포함','숫자 7~9 중 하나 포함','숫자의 합 20 이상','만능 타일 없이 조합'];
let stats={games:0,wins:0,best:0,theme:0,sort:0};
try{const saved=JSON.parse(localStorage.getItem('lumen-v1'));if(saved)for(const k of Object.keys(stats))if(Number.isSafeInteger(saved[k])&&saved[k]>=0)stats[k]=saved[k]}catch{}
function save(){try{localStorage.setItem('lumen-v1',JSON.stringify(stats))}catch{}}
const random=n=>Math.floor(Math.random()*n);
function shuffle(arr){for(let i=arr.length-1;i>0;i--){const k=random(i+1);[arr[k],arr[i]]=[arr[i],arr[k]]}return arr}
let phase='home',me,bot,deck,round,level,offers,missions,goal,history=[],selected=[],seq=0,hints=[],hintAt=-1,candidates=null,toastTimer;
const tileFrom=(face,id=++seq)=>({s:Math.floor(face/10),r:face%10,id});
const face=t=>t.s*10+t.r;
const sortFace=(a,b)=>a.r-b.r||a.s-b.s;
const picked=()=>selected.map(id=>me.hand.find(t=>t.id===id)).filter(Boolean);
const uses=p=>1+Number(p.mods.includes(11))-p.used;
const sorted=()=>me.hand.slice().sort((a,b)=>stats.sort===2?a.id-b.id:(!a.s)-(!b.s)||(stats.sort===1?sortFace(a,b):face(a)-face(b)));
const person=()=>({hand:[],index:0,mods:[],score:0,used:0,last:null});
function draw(p){p.hand.push(tileFrom(deck[p.index++%deck.length]))}
function fill(p){
 while(p.hand.length<(p.mods.includes(10)?14:12))draw(p);
 if(p.mods.includes(12)&&!p.hand.some(t=>!t.s))p.hand[p.hand.length-1]=tileFrom(0);
}
function resetChoice(){selected=[];hintAt=-1;hints=[];candidates=null}
function begin(difficulty){
 level=difficulty;round=0;seq=0;history=[];me=person();bot=person();
 const faces=Array.from({length:36},(_,i)=>10*(1+Math.floor(i/9))+i%9+1);
 deck=[...shuffle([...faces,...faces,0,0]),...shuffle([...faces,...faces,0,0])];
 const groups=[shuffle([0,1,2,3]),shuffle([4,5,6,7,8,9]),shuffle([10,11,12,13])];
 offers=[0,1,2].map(i=>groups.map(g=>g[i]));missions=shuffle(goals.map((_,i)=>i));next();
}
function next(){
 if(round===8){
  phase='finish';stats.games++;if(me.score>=bot.score)stats.wins++;stats.best=Math.max(me.score,stats.best);save();render();return
 }
 round++;goal=missions[round-1];for(const p of [me,bot]){p.used=0;fill(p)}
 resetChoice();phase=[1,4,7].includes(round)?'draft':'play';render()
}
function augment(i){
 const pool=offers[(round-1)/3];
 const add=(p,k)=>{p.mods.push(k);if(k===13)p.score+=10;fill(p)};
 add(me,pool[i]);add(bot,pool[level===2&&round===1&&[10,12].includes(pool[2])?2:random(3)]);
 phase='play';resetChoice();render()
}
function score(tiles,p,wild=false){
 const n=tiles.length;
 if(n<3||n>6)return null;
 if(!wild&&tiles.some(t=>!t.s)){
  const naturals=tiles.filter(t=>t.s);if(naturals.length!==n-1)return null;
  const rk=naturals.map(t=>t.r),suitsUsed=new Set(naturals.map(t=>t.s));
  const options=new Set();
  if(suitsUsed.size===1)for(let r=1;r<=9;r++)if(!rk.includes(r))options.add(naturals[0].s*10+r);
  if(n<=4&&new Set(rk).size<=2)for(const r of rk)for(let s=1;s<=4;s++)options.add(s*10+r);
  let best=null;for(const f of options){
   const t={...tileFrom(f,tiles.find(x=>!x.s).id),wild:true};
   const res=score([...naturals,t],p,true);
   if(res&&(!best||res.points>best.points))best=res;
  }return best;
 }
 if(new Set(tiles.map(face)).size!==n)return null;
 const rs=tiles.map(t=>t.r),ss=new Set(tiles.map(t=>t.s)),ranks=new Set(rs),lo=Math.min(...rs),hi=Math.max(...rs);
 let key,value;
 if(ss.size===1&&hi-lo===n-1){key='line';value=14+(n-3)*8}
 else if(ranks.size===1){key='star';value=n===3?16:27}
 else if(n===4&&ranks.size===2&&rs.filter(r=>r===lo).length===2){key='twin';value=12}
 else return null;
 const success=[ss.has(1),ss.has(2),ss.has(3),ss.has(4),n>=4,ranks.has(5),lo<=3,hi>=7,rs.reduce((a,b)=>a+b,0)>=20,!wild][goal];
 const amounts=[key==='line'&&7,key==='star'&&8,key==='twin'&&6,n>=5&&13,(lo===1||hi===9)&&5,ss.size>=3&&6,p.last&&p.last!==key&&6,n===4&&5,!p.used&&4,success&&6,0,p.used&&3,0,2];
 const parts=[[patterns[key],value]];
 if(wild)parts.push(['만능',-2]);if(success)parts.push(['목표',5]);
 for(const id of p.mods)if(amounts[id])parts.push([cards[id][0],amounts[id]]);
 return {key,tiles:tiles.slice().sort(sortFace),parts,points:parts.reduce((acc,part)=>acc+part[1],0)}
}
function moves(p){
 const list=[],stack=[];
 const available=[...new Map(p.hand.map(t=>[face(t),t])).values()];
 function walk(start){
  if(stack.length>=3){const v=score(stack,p);if(v)list.push(v)}
  if(stack.length===6)return;
  if(stack.length>=4&&new Set(stack.filter(t=>t.s).map(t=>t.s)).size>1)return;
  for(let i=start;i<available.length;i++){stack.push(available[i]);walk(i+1);stack.pop()}
 }
 walk(0);return list.sort((a,b)=>b.points-a.points||a.tiles.length-b.tiles.length)
}
const fits=(move,chosen)=>new Set(chosen.map(face)).size===chosen.length&&chosen.every(t=>move.tiles.some(c=>c.id===t.id||face(c)===face(t)||(!t.s&&c.wild)));
function allMoves(){if(!candidates)candidates=moves(me);return candidates}
function swap(p,ids,replacement){
 p.hand=p.hand.filter(t=>!ids.includes(t.id));p.used++;
 for(let i=0;i<ids.length;i++)if(replacement)p.hand.push(tileFrom(face(replacement)));else draw(p)
}
function autoMove(){
 let options=moves(bot);
 while(uses(bot)>0){
  if(options.length&&(level===0||bot.mods.includes(8)||options[0].points>=(level===2?35:20)))break;
  const keep=new Set((options[0]?.tiles||[]).map(t=>t.id));
  const discard=bot.hand.filter(t=>t.s&&!keep.has(t.id)).slice(-3).map(t=>t.id);
  if(!discard.length)break;
  if(level===2&&history.length){
   let best=options[0]?.points||0,copy=null;
   for(const t of history[history.length-1].user.tiles){
    const trial={...bot,hand:bot.hand.slice()};swap(trial,[discard[0]],t);
    const choice=moves(trial)[0];
    if(choice&&choice.points>best){best=choice.points;copy=t}
   }
   if(copy){swap(bot,[discard[0]],copy);options=moves(bot);continue}
  }
  swap(bot,discard);options=moves(bot)
 }
 return options[level===2?0:random(Math.min(options.length,level===1?3:options.length))]
}
function submit(pass=false){
 const result=pass?null:score(picked(),me);if(!pass&&!result)return;
 function apply(p,out){
  const play=out||{key:'pass',tiles:[],points:0,parts:[]};
  p.score+=play.points;p.last=play.key==='pass'?null:play.key;
  p.hand=p.hand.filter(t=>!play.tiles.some(c=>c.id===t.id));return play
 }
 const cpu=autoMove();history.push({user:apply(me,result),cpu:apply(bot,cpu),goal});
 phase='reveal';resetChoice();render()
}
function hint(){
 if(hintAt<0){
  const partial=picked(),all=allMoves();
  hints=all.filter(v=>v.tiles.length>partial.length&&fits(v,partial));
  if(!hints.length)hints=all;
  if(!hints.length){toast(uses(me)?'조합이 없어요. 타일을 교환해 보세요.':'이번 라운드는 패스할 수 있어요.');return}
 }
 hintAt=(hintAt+1)%hints.length;
 const partial=picked();
 selected=hints[hintAt].tiles.map(t=>partial.find(x=>face(x)===(t.wild?0:face(t)))?.id??t.id);
 render();toast(`추천 조합   ${hintAt+1} / ${hints.length}`)
}
function toast(text){clearTimeout(toastTimer);notice.textContent=text;notice.classList.add('on');toastTimer=setTimeout(()=>notice.classList.remove('on'),2000)}
function dialog(title,html){
 sheet.innerHTML=`<div class="row"><h2>${title}</h2>${circle('close','close','닫기')}</div><hr>${html}`;
 if(!sheet.open)sheet.showModal();sheet.scrollTop=0;
}
function tile(t,action='',cue=false){
 const title=t.s?suits[t.s]+' '+t.r:'만능';
 const tag=action?'button':'span';
 return `<${tag} class="tile s${t.s}" ${action?`data-act="${action}" aria-pressed="${selected.includes(t.id)}"`:''} aria-label="${title}" title="${title}" data-active="${action.startsWith('tile')&&selected.includes(t.id)}" data-cue="${cue}" data-wild="${!!t.wild}"><span class="number">${t.r||'만능'}</span>${icon(glyph[t.s])}</${tag}>`
}
const blank='<span class="tile blank"><span>✦</span></span>';
const tiles=ts=>`<div class="tiles">${ts.map(t=>tile(t)).join('')}</div>`;
const details=out=>out.parts.map(([name,num])=>name+' '+(num>0?'+':'')+num).join('　');
function rack(active){
 const sel=picked(),eligible=new Set();
 if(active&&sel.length&&sel.length<6){
  for(const opt of allMoves())if(fits(opt,sel))for(const t of opt.tiles)eligible.add(t.wild?0:face(t))
 }
 const hand=sorted();
 return `<div class="tiles rack" style="--n:${hand.length};--half:${Math.ceil(hand.length/2)}">${hand.map(t=>tile(t,active?'tile:'+t.id:'',eligible.has(face(t))&&!sel.some(s=>face(s)===face(t)))).join('')}</div>`
}
function top(){
 return `<header><div class="cluster">${circle('exit','back','로비로')}<b>${round} / 8</b><div class="progress">${Array.from({length:8},(_,i)=>`<i class="${i<round?'done':''}"></i>`).join('')}</div></div><div class="scores"><span class="mint">나 <strong>${me.score}</strong></span><span class="gold">루나 <strong>${bot.score}</strong></span></div><div class="tools">${circle('history','time','라운드 기록')}${circle('guide','guide','조합 도감')}${circle('theme','theme','테마 변경')}</div></header>`
}
const objective=()=>`<div class="goal">${icon('target')} ${goals[goal]} <b>+5점</b></div>`;
function home(){
 return `<header><div class="brand">${icon('star')}<b class="wordmark">LUMEN</b></div><div class="tools">${btn('record',icon('crown')+` 최고 ${stats.best}점`,'ghost')}${circle('theme','theme','테마 변경')}</div></header>
 <section class="landing"><div class="intro"><div class="caption">별빛 조합전</div><h1>LUMEN</h1><p>타일을 잇고 세 번의 증강을 선택하세요.<br>여덟 라운드의 별빛 대결이 시작됩니다.</p>
 <div class="actions">${btn('start',`<span class="cluster">${icon('play')}바로 시작</span>${icon('right')}`,'primary')}${btn('level',icon('ring')+'난이도 선택')}${btn('guide',icon('guide')+'게임 방법','ghost')}</div></div>${$('hero').innerHTML}</section>
 <footer><span>오프라인  ·  AI 대전</span><span>8라운드　/　시간 제한 없음</span></footer>`
}
function draft(){
 const picks=offers[(round-1)/3];
 return top()+`<div class="toptext"><span class="caption">증강 선택　${me.mods.length+1} / 3</span><h2>이번 경기에 더할 힘을 고르세요</h2>${objective()}</div>
 <section class="draft">${picks.map((id,i)=>`<button class="choice" data-act="augment:${i}"><span class="badge">${icon(cards[id][2])}</span><span class="caption">${['조합 강화','득점 강화','특수 능력'][i]}</span><h3>${cards[id][0]}</h3><p>${cards[id][1]}</p><span class="take">선택하기</span></button>`).join('')}</section>
 <section class="panel tray mini"><strong class="caption">내 손패</strong>${rack(false)}</section>`
}
function board(){
 const chosen=picked(),out=score(chosen,me),ordered=out?out.tiles:chosen;
 const pad=Math.ceil((6-chosen.length)/2),n=chosen.length;
 const title=out?`<span class="mint">${patterns[out.key]}　+${out.points}점</span>`:n?`${n}장 선택`:'손패에서 타일을 고르세요';
 const tip=out?details(out):!n?'궤도 · 성단 · 쌍성 중 하나를 만드세요':n===1&&history.length&&uses(me)&&history[history.length-1].cpu.tiles.length?'교환을 누르면 상대가 낸 타일을 복사할 수 있어요':n<3?'금빛 별이 표시된 타일을 이어 보세요':'아직 조합이 완성되지 않았어요. 추천을 눌러 보세요.';
 return top()+`<div class="table"><section class="panel arena">${objective()}<h2>${title}</h2>
 <div class="tiles slots">${blank.repeat(pad)}${ordered.map(t=>tile(t,'remove:'+t.id)).join('')}${blank.repeat(6-n-pad)}</div>
 <p>${tip}</p></section><aside class="panel side"><div class="caption">내 증강</div>${[1,4,7].map((r,i)=>{
 const id=me.mods[i],data=cards[id];return data?`<button class="perk" data-act="perks">${icon(data[2])}<span><b>${data[0]}</b><small>${data[1]}</small></span></button>`:`<div class="perk empty">${icon('star')}${r}라운드</div>`}).join('')}</aside></div>
 <section class="panel tray">${rack(true)}<div class="bar"><div class="cluster">${btn('sort',icon('sort')+['문양순','숫자순','뽑은 순'][stats.sort])}${btn('hint',icon('star')+'추천')}${btn('clear','해제','ghost',!n)}</div>
 <div class="cluster">${btn('swap',`교환 ${uses(me)}회`,'',!uses(me)||!n||n>3)}${btn('pass','패스','ghost')}${btn('submit',out?`제출  +${out.points}`:'조합 제출','primary',!out)}</div></div></section>`
}
function line(name,out){
 return `<div class="scoreline"><b>${name}<br><small class="muted">${patterns[out.key]}</small></b>${tiles(out.tiles)}<h3 class="gold">+${out.points}</h3></div><p class="center">${details(out)||'이번 라운드는 패스했어요'}</p>`
}
function reveal(){
 const last=history[history.length-1];return top()+`<div class="toptext"><h2>${round}라운드 결과</h2>${objective()}</div><section class="panel result">${line('나',last.user)}<hr>${line('루나',last.cpu)}</section>
 <div class="summary">${btn('next',(round===8?'최종 결과':'다음 라운드')+icon('right'),'primary')}</div>`
}
function finish(){
 return `<div class="toptext"><div class="caption">L U M E N　 /　${levels[level]} 대전</div><h2>${me.score===bot.score?'공동 우승!':me.score>bot.score?'승리!':'루나의 승리'}</h2></div>
 <div class="panel result center"><h2><span class="mint">나 ${me.score}</span>　<span class="gold">루나 ${bot.score}</span></h2><p>내 최고 조합 ${Math.max(...history.map(e=>e.user.points))}점　·　최고 기록 ${stats.best}점</p>
 ${btn('history','라운드별 점수 보기','ghost')}</div><div class="summary">${btn('home','로비로')}${btn('retry','다시 하기','primary')}</div>`
}
function render(){
 document.body.className=phase;document.body.dataset.theme=String(stats.theme);
 app.innerHTML=({home,draft,play:board,reveal,finish})[phase]();
}
function guide(){
 const example=(nums,title,text)=>`<div class="guide">${tiles(nums.map(num=>tileFrom(num,0)))}<div><h3>${title}</h3><p>${text}</p></div></div>`;
 dialog('게임 방법',`<p>매 라운드 손패에서 조합 하나를 제출하세요. 8라운드 후 누적 점수가 높으면 승리합니다.</p>
 ${example([24,25,26],'궤도 · 14점부터','같은 문양의 연속 숫자 3~6장. 추가 한 장마다 8점.')}
 ${example([18,38,48],'성단 · 16 / 27점','문양이 다른 같은 숫자 3장 또는 4장.')}
 ${example([13,23,37,47],'쌍성 · 12점','숫자가 다른 두 쌍. 쌍마다 문양이 달라야 해요.')}
 <p>만능 타일은 한 장까지 사용하며 2점이 빠져요. 라운드 목표를 달성하면 5점이 더해져요. 1·4·7라운드에 증강을 고르세요.</p>
 <p>교환은 1~3장까지 가능해요. 한 장을 선택하면 직전에 상대가 낸 타일을 복사할 수도 있어요. 추천을 여러 번 누르면 가능한 조합이 차례로 나옵니다.</p>
 <p>H 추천　S 정렬　X 교환　Enter 제출　Esc 해제</p>${btn('close','확인','primary')}`)
}
function exchange(){
 if(!selected.length||selected.length>3||!uses(me))return;
 const previous=history[history.length-1]?.cpu.tiles;
 if(selected.length===1&&previous?.length){
  dialog('타일 교환',`<p>루나가 직전에 낸 타일을 누르면 선택한 타일 대신 같은 숫자와 문양을 가져옵니다.</p><div class="tiles">${previous.map((t,i)=>tile({...t,wild:false},'copy:'+i)).join('')}</div>${btn('draw','무작위 한 장 받기','primary')}`);
 }else replace()
}
function replace(t){swap(me,selected,t);resetChoice();render();toast('타일을 교환했어요')}
function act(action){
 const [cmd,raw]=action.split(':'),id=Number(raw);
 if(sheet.open)sheet.close();
 switch(cmd){
 case 'start':return begin(1);
 case 'level':return dialog('AI 난이도',levels.map((name,i)=>btn('begin:'+i,`${icon(['moon','ring','sun'][i])}<span>${name}<small>${['다양한 조합을 시도하는 상대','교환으로 득점을 노리는 상대','상대의 타일까지 활용하는 전략가'][i]}</small></span>`,'option')).join(''));
 case 'begin':return begin(id);
 case 'augment':return augment(id);
 case 'guide':return guide();
 case 'record':return dialog('내 기록',`<h2 class="mint">최고 ${stats.best}점</h2><p>${stats.games}경기　·　${stats.wins}승</p>${btn('close','닫기','primary')}`);
 case 'theme':return dialog('타일과 테이블',themes.map((t,i)=>btn('pick:'+i,t+(i===stats.theme?'  ✓':''),i===stats.theme?'primary':'')).join(''));
 case 'pick':stats.theme=id;save();return render();
 case 'exit':return dialog('경기에서 나갈까요?',`<p>지금 진행 중인 경기는 저장되지 않아요.</p><div class="summary">${btn('close','계속하기','primary')}${btn('home','나가기')}</div>`);
 case 'home':phase='home';resetChoice();return render();
 case 'retry':return begin(level);
 case 'history':return dialog('라운드 기록',history.length?history.map((e,i)=>`<h3 class="mint">${i+1}라운드</h3><p>${goals[e.goal]}　+5점</p>${line('나',e.user)}${line('루나',e.cpu)}<hr>`).reverse().join(''):'<p>조합을 제출하면 이곳에 표시됩니다.</p>');
 case 'perks':return dialog('증강 현황',[me,bot].map((p,i)=>`<h3 class="mint">${i?'루나':'나'}</h3>${p.mods.map(k=>`<p>${cards[k][0]}　${cards[k][1]}</p>`).join('')}`).join('<hr>'));
 case 'tile':case 'remove':
  if(selected.includes(id))selected=selected.filter(key=>key!==id);
  else if(selected.length<6)selected.push(id);else return toast('최대 여섯 장까지 선택할 수 있어요');
  hintAt=-1;return render();
 case 'sort':stats.sort=(stats.sort+1)%3;save();return render();
 case 'clear':resetChoice();return render();
 case 'hint':return hint();
 case 'swap':return exchange();
 case 'copy':return replace(history[history.length-1].cpu.tiles[id]);
 case 'draw':return replace();
 case 'pass':return dialog('이번 라운드를 넘길까요?',`<p>손패를 유지하고 이번 라운드에는 0점을 받아요.</p><div class="summary">${btn('close','취소')}${btn('skip','패스하기','primary')}</div>`);
 case 'skip':return submit(true);
 case 'submit':return submit();
 case 'next':return next()
 }
}
document.addEventListener('click',e=>{
 const button=e.target.closest('button[data-act]');if(button&&!button.disabled)act(button.dataset.act);
 else if(e.target===sheet){const r=sheet.getBoundingClientRect();if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom)sheet.close()}
});
document.addEventListener('keydown',e=>{
 if(sheet.open||e.altKey||e.metaKey||e.ctrlKey||e.repeat)return;
 if(e.key==='Enter'&&e.target.closest('button'))return;
 if(phase!=='play')return;
 const key=e.key.toLowerCase(),slot='1234567890-=[]'.indexOf(key);
 const command=slot>=0&&sorted()[slot]?'tile:'+sorted()[slot].id:({s:'sort',h:'hint',x:'swap',enter:'submit',escape:'clear',backspace:'clear',g:'guide'})[key];
 if(command){e.preventDefault();act(command)}
});
render();
})();
