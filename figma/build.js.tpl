const W = __W__; const M = W>=1000; // desktop?
const PAD = M ? 188 : 24;
const C = {paper:{r:243/255,g:239/255,b:230/255}, ink:{r:22/255,g:20/255,b:15/255}, ink2:{r:58/255,g:54/255,b:46/255}, muted:{r:110/255,g:103/255,b:91/255}, rule:{r:214/255,g:206/255,b:190/255}, accent:{r:180/255,g:68/255,b:27/255}};
const SERIF='Newsreader', SANS='Inter', MONO='JetBrains Mono';
await Promise.all([
 figma.loadFontAsync({family:SERIF,style:'Regular'}),figma.loadFontAsync({family:SERIF,style:'Italic'}),figma.loadFontAsync({family:SERIF,style:'Medium'}),
 figma.loadFontAsync({family:SANS,style:'Regular'}),figma.loadFontAsync({family:SANS,style:'Medium'}),
 figma.loadFontAsync({family:MONO,style:'Regular'}),figma.loadFontAsync({family:MONO,style:'Medium'})]);
const ids=[];
const solid=c=>[{type:'SOLID',color:c}];
function T(str,{f=SANS,s='Regular',size=17,lh=1.6,c=C.ink2,w=null,ls=0,name=null,upper=false}={}){
  const t=figma.createText(); t.fontName={family:f,style:s}; t.characters=str; t.fontSize=size;
  t.lineHeight={unit:'PERCENT',value:lh*100}; t.fills=solid(c); if(ls) t.letterSpacing={unit:'PERCENT',value:ls};
  if(upper) t.textCase='UPPER';
  t.name = name || (f===SANS?'Switzer (placeholder Inter) · ':f+' · ')+str.slice(0,30);
  if(w){t.resize(w,t.height); t.textAutoResize='HEIGHT';} return t;}
function AL(dir,props={}){const a=figma.createAutoLayout(dir,props); a.fills=[]; return a;}
function rule(parent,c=C.rule,weight=1){parent.strokes=solid(c); parent.strokeTopWeight=weight; parent.strokeBottomWeight=0;parent.strokeLeftWeight=0;parent.strokeRightWeight=0;}
function add(p,n,fill=true){p.appendChild(n); if(fill && p.layoutMode!=='NONE') n.layoutSizingHorizontal='FILL'; return n;}

let maxX=0; for(const ch of figma.currentPage.children) maxX=Math.max(maxX,ch.x+ch.width);
const page = AL('VERTICAL',{name:`alvinding.com / ${W}`}); page.resize(W,100); page.layoutSizingHorizontal='FIXED';
page.fills=solid(C.paper); page.paddingLeft=PAD; page.paddingRight=PAD; page.x = maxX? maxX+200 : 0; page.y=0; ids.push(page.id);
const CW = W-2*PAD;

// components (built once, off to the side in a components frame)
const lib = AL('HORIZONTAL',{name:`components / ${W}`, itemSpacing:40}); lib.x=page.x; lib.y=-900; lib.fills=solid(C.paper); lib.paddingLeft=lib.paddingTop=lib.paddingBottom=lib.paddingRight=40; ids.push(lib.id);
function btnComp(kind){const b=figma.createComponent(); b.name=`Button / ${kind}`; b.layoutMode='HORIZONTAL'; b.primaryAxisSizingMode='AUTO'; b.counterAxisSizingMode='AUTO';
 b.paddingLeft=b.paddingRight=22; b.paddingTop=b.paddingBottom=14; b.strokes=solid(C.ink); b.strokeWeight=1; b.fills= kind==='primary'?solid(C.ink):[];
 const t=T('Label',{s:'Medium',size:15,lh:1,c:kind==='primary'?C.paper:C.ink,name:'label'}); b.appendChild(t);
 b.description = kind==='primary'?'Primary CTA (ink fill; hover = accent fill)':'Ghost CTA (hover = ink fill)'; lib.appendChild(b); return b;}
const BP=btnComp('primary'), BG=btnComp('ghost');
function btn(kind,label){const i=(kind==='primary'?BP:BG).createInstance(); const t=i.findOne(n=>n.type==='TEXT'); t.characters=label; return i;}
function ctas(list){const r=AL('HORIZONTAL',{name:'CTAs',itemSpacing:14}); r.layoutWrap='WRAP'; r.counterAxisSpacing=14; for(const [k,l] of list) r.appendChild(btn(k,l)); return r;}

// top bar
const top=AL('HORIZONTAL',{name:'Top bar'}); add(page,top); top.paddingTop=top.paddingBottom=22; top.primaryAxisAlignItems='SPACE_BETWEEN';
top.appendChild(T('alvinding.com',{f:MONO,size:13,lh:1,c:C.muted}));
if(M){const nav=AL('HORIZONTAL',{name:'Nav',itemSpacing:22}); for(const n of ['Now','Track record','Speaking','Writing','Contact']) nav.appendChild(T(n,{f:MONO,size:13,lh:1,c:C.muted})); top.appendChild(nav);}

// hero
const hero=AL(M?'HORIZONTAL':'VERTICAL',{name:'Hero',itemSpacing:M?56:28}); add(page,hero); hero.paddingTop=M?72:40; hero.paddingBottom=64; hero.counterAxisAlignItems= M?'MAX':'MIN'; rule(hero,C.ink); hero.strokeTopWeight=0; hero.strokeBottomWeight=1;
const hl=AL('VERTICAL',{name:'Hero copy',itemSpacing:0});
const img=figma.createImage(figma.base64Decode('__IMG__'));
const ph=figma.createRectangle(); ph.name='Portrait · alvin.webp (grayscale)'; ph.resize(M?220:120,M?260:140); ph.fills=[{type:'IMAGE',imageHash:img.hash,scaleMode:'FILL',filters:{saturation:-1,contrast:0.05}}];
if(!M) hero.appendChild(ph);
add(hero,hl); if(M){hl.layoutSizingHorizontal='FILL';}
hl.appendChild(T('Growth marketer, builder, founder of Rise. Previously at Airbnb and Upwork.',{size:15,lh:1.4,c:C.muted,w:M?700:CW}));
const sp1=figma.createFrame(); sp1.resize(1,M?18:14); sp1.fills=[]; sp1.name='spacer'; hl.appendChild(sp1);
const h1=T('Alvin Ding',{f:SERIF,size:M?148:64,lh:0.9,c:C.ink,ls:-3.5,name:'H1 · Newsreader'}); hl.appendChild(h1);
const sp2=figma.createFrame(); sp2.resize(1,28); sp2.fills=[]; sp2.name='spacer'; hl.appendChild(sp2);
hl.appendChild(T('What took Airbnb’s engineers months, he now builds himself in an afternoon.',{f:SERIF,s:'Italic',size:M?40:26,lh:1.15,c:C.ink,w:M?520:CW,name:'Positioning line · Newsreader Italic'}));
const sp3=figma.createFrame(); sp3.resize(1,22); sp3.fills=[]; sp3.name='spacer'; hl.appendChild(sp3);
hl.appendChild(T('Alvin Ding is a growth marketer and builder who founded Rise Growth Marketing. He and his team run growth campaigns for brands and install AI systems inside their businesses.',{size:18,w:M?580:CW,name:'Entity sentence (SEO)'}));
const sp4=figma.createFrame(); sp4.resize(1,32); sp4.fills=[]; sp4.name='spacer'; hl.appendChild(sp4);
hl.appendChild(ctas([['primary','Work with Rise  →'],['ghost','Book a talk']]));
if(M) hero.appendChild(ph);

// proof
const proof=AL(M?'HORIZONTAL':'VERTICAL',{name:'Proof strip'}); add(page,proof);
const stats=[['$200M+','in ad spend across 15+ brands'],['20%','of Airbnb’s annual host growth worldwide'],['$5M','in incremental annual revenue at Upwork'],['15','free Claude Code plugins and skills']];
stats.forEach(([n,l],i)=>{const s=AL('VERTICAL',{name:'Stat · '+n,itemSpacing:10}); s.paddingTop=30; s.paddingBottom=32; s.paddingRight=24; if(i&&M){s.paddingLeft=24; s.strokes=solid(C.rule); s.strokeLeftWeight=1;s.strokeTopWeight=0;s.strokeBottomWeight=0;s.strokeRightWeight=0;} if(!M&&i){rule(s);}
 s.appendChild(T(n,{f:SERIF,size:M?56:44,lh:1,c:C.ink,ls:-2})); s.appendChild(T(l,{size:14,lh:1.4,c:C.muted,w:M?190:CW}));
 add(proof,s); if(M) s.layoutSizingHorizontal='FILL';});
proof.strokes=solid(C.rule); proof.strokeBottomWeight=1; proof.strokeTopWeight=0;proof.strokeLeftWeight=0;proof.strokeRightWeight=0;

// section helper
function section(label,h2){const s=AL(M?'HORIZONTAL':'VERTICAL',{name:'Section · '+label,itemSpacing:M?40:18}); add(page,s); s.paddingTop=s.paddingBottom=M?72:56; s.strokes=solid(C.rule); s.strokeBottomWeight=1;s.strokeTopWeight=0;s.strokeLeftWeight=0;s.strokeRightWeight=0;
 const lb=T(label,{f:MONO,s:'Medium',size:12,lh:1.5,c:C.muted,ls:8,upper:true,name:'Section label'}); if(M){const lw=AL('VERTICAL',{name:'Label col'}); lw.resize(200,10); lw.paddingTop=8; lw.appendChild(lb); s.appendChild(lw); lw.layoutSizingHorizontal='FIXED'; lw.layoutSizingVertical='HUG';} else s.appendChild(lb);
 const body=AL('VERTICAL',{name:'Body',itemSpacing:0}); add(s,body); if(h2){const h=T(h2,{f:SERIF,size:M?42:30,lh:1.12,c:C.ink,ls:-1.5,w:M?560:CW,name:'H2'}); body.appendChild(h); const sp=figma.createFrame(); sp.resize(1,26); sp.fills=[]; sp.name='spacer'; body.appendChild(sp);} return body;}
const BW = M? CW-240 : CW;
function para(body,str,last){const p=T(str,{size:18,w:Math.min(BW,640)}); body.appendChild(p); if(!last){const sp=figma.createFrame(); sp.resize(1,18); sp.fills=[]; sp.name='spacer'; body.appendChild(sp);}}

let b=section('About','A marketer who builds his own systems.');
para(b,'At Airbnb, Alvin’s paid search campaigns started with a keyword idea in a spreadsheet. He worked with engineers to build a system that scored variations on the keyword and automatically launched test campaigns. When a keyword worked in one country, the team could take it to the next. Paid search grew 80% quarter over quarter.');
para(b,'Building that system took a cross-functional team months. Today Alvin can build a system like it himself in an afternoon. His training is in marketing. He uses those tools in the campaigns he runs at Rise.');
para(b,'At Rise, his small team of senior operators uses AI to create ads, audit accounts and turn meeting notes into action items. By Alvin’s count, 48 AI skills now do the first 60% of most of the agency’s work.',true);

// list row component
function rowComp(){const r=figma.createComponent(); r.name='Row / Now item'; r.layoutMode=M?'HORIZONTAL':'VERTICAL'; r.primaryAxisSizingMode=M?'FIXED':'AUTO'; r.counterAxisSizingMode=M?'AUTO':'FIXED'; r.resize(BW,100); r.itemSpacing=M?28:10; r.paddingTop=r.paddingBottom=26; r.fills=[]; r.strokes=solid(C.rule); r.strokeBottomWeight=1;r.strokeTopWeight=0;r.strokeLeftWeight=0;r.strokeRightWeight=0;
 const h=T('Title',{f:SERIF,s:'Medium',size:22,lh:1.2,c:C.ink,w:M?240:BW,name:'title'}); r.appendChild(h);
 const p=T('Description',{w:M?BW-240-28-28-160:BW,name:'description'}); r.appendChild(p);
 const l=T('Link',{s:'Medium',size:14,lh:1.4,c:C.ink,name:'link'}); l.textDecoration='UNDERLINE'; r.appendChild(l); lib.appendChild(r); return r;}
const ROW=rowComp();
b=section('Now','What he’s working on.');
const list=AL('VERTICAL',{name:'List'}); add(b,list); rule(list,C.ink);
for(const [t,d,l] of [['Rise Growth Marketing','Rise runs ads, develops creative and manages the email and customer programs that bring buyers back. The same senior operators who run those campaigns build AI systems for clients.','Work with Rise'],['Polaris','Alvin built and launched a fitness app that reads your training, food and aches together. It brings a training coach, a nutrition tracker and a physio into your browser.','Open Polaris'],['The systems he gives away','Alvin shares the tools he builds for Rise, including an ad creative system for working from a library of your own ads. Rise lists 15 free Claude Code plugins and skills.','Browse the free skills']]){
 const i=ROW.createInstance(); i.findOne(n=>n.name==='title').characters=t; i.findOne(n=>n.name==='description').characters=d; i.findOne(n=>n.name==='link').characters=l; add(list,i);}

b=section('Track record','Fifteen years of growth, in-house and out.');
const tl=AL('VERTICAL',{name:'Timeline'}); add(b,tl); rule(tl,C.ink);
for(const [y,co,role,d] of [['2020 – now','Rise Growth Marketing','Founder and partner','At Rise, Alvin and his team built the AI systems they use to run growth for brands. For Sudowrite, they launched a paid acquisition program that was profitable from the start.'],['2018 – 2020','Airbnb','Sr. Growth Marketing Manager','Alvin led global host growth across 10+ languages and doubled paid spend year over year to a $30M annual run rate. He drove 20% of Airbnb’s total annual host growth worldwide and increased host activations by 18% with no loss in guest bookings.'],['2014 – 2018','Upwork','Sr. Marketing Manager','Before Upwork’s IPO, Alvin grew spending on ads to reach new prospects to 2.6 times its prior level. His work lifted customer retention by 4% and generated $5M in incremental annual revenue.']]){
 const r=AL(M?'HORIZONTAL':'VERTICAL',{name:'Timeline row · '+co,itemSpacing:M?28:6}); add(tl,r); r.paddingTop=r.paddingBottom=26; r.strokes=solid(C.rule); r.strokeBottomWeight=1;r.strokeTopWeight=0;r.strokeLeftWeight=0;r.strokeRightWeight=0;
 const yr=T(y,{f:MONO,size:13,lh:1.6,c:C.muted,w:M?150:BW}); r.appendChild(yr);
 const c=AL('VERTICAL',{name:'Entry',itemSpacing:4}); add(r,c); c.appendChild(T(co,{f:SERIF,s:'Medium',size:22,lh:1.2,c:C.ink})); c.appendChild(T(role,{size:14,lh:1.4,c:C.muted})); const sp=figma.createFrame(); sp.resize(1,6); sp.fills=[]; sp.name='spacer'; c.appendChild(sp); c.appendChild(T(d,{w:M?Math.min(BW-178,620):BW}));}
const sp5=figma.createFrame(); sp5.resize(1,44); sp5.fills=[]; sp5.name='spacer'; b.appendChild(sp5);
b.appendChild(T('Selected client results',{f:MONO,s:'Medium',size:13,lh:1,c:C.muted,ls:8,upper:true}));
const sp6=figma.createFrame(); sp6.resize(1,14); sp6.fills=[]; sp6.name='spacer'; b.appendChild(sp6);
const res=AL('VERTICAL',{name:'Client results'}); add(b,res); rule(res);
for(const [n,d] of [['Sudowrite','Scaled paid acquisition from $0 to $800K at a 2.5x return on ad spend.'],['MX Locker','Increased new buyers by 80% and the value of goods sold on the marketplace by 40%.'],['Sunrise Flour Mill','Reversed a revenue decline. Revenue grew 40% year over year while the cost to acquire a customer fell 30%.'],['Bandolier','Lifted return on ad spend for new customers by 40% and reduced ad cost as a share of attributed sales by 17%.']]){
 const r=AL(M?'HORIZONTAL':'VERTICAL',{name:'Result · '+n,itemSpacing:M?28:6}); add(res,r); r.paddingTop=r.paddingBottom=14; r.strokes=solid(C.rule); r.strokeBottomWeight=1;r.strokeTopWeight=0;r.strokeLeftWeight=0;r.strokeRightWeight=0;
 r.appendChild(T(n,{s:'Medium',c:C.ink,w:M?180:BW})); r.appendChild(T(d,{w:M?BW-208:BW}));}
const sp7=figma.createFrame(); sp7.resize(1,12); sp7.fills=[]; sp7.name='spacer'; b.appendChild(sp7);
b.appendChild(T('Case studies at risegm.com.',{size:13,lh:1.4,c:C.muted}));

b=section('Speaking','Talks.');
b.appendChild(T('Alvin speaks about building with AI and shows audiences how his team uses it to make ads and landing pages.',{size:18,w:Math.min(BW,560)}));
const sp8=figma.createFrame(); sp8.resize(1,28); sp8.fills=[]; sp8.name='spacer'; b.appendChild(sp8);
const talks=AL('VERTICAL',{name:'Talks'}); add(b,talks); rule(talks,C.ink);
for(const [w,t,d] of [['November 2026 · Webinar','Right Side Up, AI Show & Tell','In a live demo, Alvin showed how his system turns a brand URL into ads and landing pages, and how its AI judges reject weak work.'],['September 2026 · Panel','USC panel on building with AI','Alvin joined five other panelists at USC to discuss building with AI.']]){
 const r=AL('VERTICAL',{name:'Talk · '+t,itemSpacing:8}); add(talks,r); r.paddingTop=r.paddingBottom=22; r.strokes=solid(C.rule); r.strokeBottomWeight=1;r.strokeTopWeight=0;r.strokeLeftWeight=0;r.strokeRightWeight=0;
 r.appendChild(T(w,{f:MONO,size:13,lh:1,c:C.muted})); r.appendChild(T(t,{f:SERIF,s:'Medium',size:22,lh:1.25,c:C.ink})); r.appendChild(T(d,{w:Math.min(BW,620)}));}
const sp9=figma.createFrame(); sp9.resize(1,34); sp9.fills=[]; sp9.name='spacer'; b.appendChild(sp9);
const tp=AL('VERTICAL',{name:'Topics',itemSpacing:8}); add(b,tp);
for(const t of ['Building marketing tools as a marketer','Turning a brand URL into ads and landing pages','How senior operators use AI to run growth campaigns']){const x=T('→ '+t,{f:SERIF,s:'Italic',size:20,lh:1.4,c:C.ink}); x.setRangeFills(0,1,solid(C.accent)); tp.appendChild(x);}
const sp10=figma.createFrame(); sp10.resize(1,28); sp10.fills=[]; sp10.name='spacer'; b.appendChild(sp10);
b.appendChild(ctas([['ghost','Book a talk']]));

b=section('Writing','Superlinear, every week.');
b.appendChild(T('In Superlinear, Alvin writes each week about the AI systems he builds to run Rise. The newsletter reaches 340+ subscribers on LinkedIn and also runs on Substack.',{size:18,w:Math.min(BW,640)}));
const sp11=figma.createFrame(); sp11.resize(1,32); sp11.fills=[]; sp11.name='spacer'; b.appendChild(sp11);
b.appendChild(ctas([['ghost','Read Superlinear on Substack'],['ghost','Find Alvin on LinkedIn']]));

b=section('What people say',null);
b.appendChild(T('“Took us 0 to 1. Set up our systems, our tracking. Very quickly proved out the channel. Super detailed, quantitative, never drops the ball, reports progress honestly.”',{f:SERIF,size:M?40:28,lh:1.2,c:C.ink,w:Math.min(BW,700),name:'Lead quote'}));
const sp12=figma.createFrame(); sp12.resize(1,14); sp12.fills=[]; sp12.name='spacer'; b.appendChild(sp12);
b.appendChild(T('Amit Gupta, Founder, Sudowrite',{size:14,lh:1.4,c:C.muted}));
const sp13=figma.createFrame(); sp13.resize(1,40); sp13.fills=[]; sp13.name='spacer'; b.appendChild(sp13);
const pair=AL(M?'HORIZONTAL':'VERTICAL',{name:'Quote pair',itemSpacing:40}); add(b,pair); pair.paddingTop=36; rule(pair);
for(const [q,a] of [['“He knows what moves the needle and applies that across all the channels he manages. Engaging, listens, absorbs the strategy, and pushes back.”','Christina Wallace, Head of Growth, Tonies'],['“At the pre-IPO Upwork, I saw firsthand the depth of Alvin’s online marketing knowledge and the impact he brought to our acquisition group’s bottom line.”','Cliff Si, Marketing Analyst, Upwork']]){
 const c=AL('VERTICAL',{name:'Quote',itemSpacing:14}); add(pair,c); c.appendChild(T(q,{f:SERIF,size:20,lh:1.35,c:C.ink,w:M?(BW-40)/2:BW})); c.appendChild(T(a,{size:14,lh:1.4,c:C.muted}));}

function faqComp(){const r=figma.createComponent(); r.name='Row / FAQ'; r.layoutMode='VERTICAL'; r.counterAxisSizingMode='FIXED'; r.primaryAxisSizingMode='AUTO'; r.resize(BW,60); r.fills=[]; r.strokes=solid(C.rule); r.strokeBottomWeight=1;r.strokeTopWeight=0;r.strokeLeftWeight=0;r.strokeRightWeight=0;
 const q=AL('HORIZONTAL',{name:'summary'}); r.appendChild(q); q.layoutSizingHorizontal='FILL'; q.paddingTop=q.paddingBottom=20; q.primaryAxisAlignItems='SPACE_BETWEEN';
 q.appendChild(T('Question',{f:SERIF,s:'Medium',size:20,lh:1.3,c:C.ink,name:'question'})); q.appendChild(T('+',{size:22,lh:1,c:C.muted,name:'toggle'}));
 const a=T('Answer',{w:Math.min(BW,620),name:'answer'}); r.appendChild(a); a.visible=false; r.paddingBottom=0; lib.appendChild(r); return r;}
const FAQ=faqComp();
b=section('FAQ','Questions people ask.');
const fl=AL('VERTICAL',{name:'FAQ list'}); add(b,fl); rule(fl,C.ink);
const faqs=[['Who is Alvin Ding?','Alvin Ding is a growth marketer, product builder and founder and partner at Rise Growth Marketing. He has 15 years of experience in growth, including senior marketing roles at Upwork and Airbnb.'],['What is Rise Growth Marketing?','Rise Growth Marketing is Alvin Ding’s agency. Its senior team runs paid ads, creative, email and customer relationship programs for brands and installs AI systems inside their businesses.'],['What is Polaris?','Polaris is a browser-based fitness app Alvin Ding built and launched. It considers training, nutrition and aches together.'],['Where did Alvin Ding work before Rise?','Alvin was Sr. Marketing Manager at Upwork from 2014 to 2018 and Sr. Growth Marketing Manager at Airbnb from 2018 to 2020. At Airbnb, he led global host growth.'],['Does Alvin Ding speak at events?','Yes. Alvin spoke on a USC panel about building with AI and demonstrated his ad creative system live at Right Side Up’s AI Show & Tell webinar.'],['How do I work with Alvin Ding?','Founders and marketing leads can contact his team through the work-with-us form at Rise. For speaking or advisory conversations, Alvin can be reached on LinkedIn.']];
faqs.forEach(([q,a],i)=>{const inst=FAQ.createInstance(); inst.findOne(n=>n.name==='question').characters=q; const an=inst.findOne(n=>n.name==='answer'); an.characters=a; if(i===0){an.visible=true; inst.paddingBottom=22; inst.findOne(n=>n.name==='toggle').characters='×';} add(fl,inst);});

const close=AL('VERTICAL',{name:'Contact',itemSpacing:36}); add(page,close); close.paddingTop=96; close.paddingBottom=40;
close.appendChild(T('Bring a growth project to Rise, or get in touch with Alvin about a talk or an advisory conversation.',{f:SERIF,size:M?48:30,lh:1.1,c:C.ink,ls:-2,w:M?760:CW}));
close.appendChild(ctas([['primary','Work with Rise  →'],['ghost','Say hello on LinkedIn'],['ghost','Read Superlinear on Substack']]));
const foot=AL('HORIZONTAL',{name:'Footer'}); add(page,foot); foot.paddingTop=28; foot.paddingBottom=40; foot.primaryAxisAlignItems='SPACE_BETWEEN'; rule(foot);
foot.layoutWrap='WRAP'; foot.counterAxisSpacing=10;
foot.appendChild(T('© 2026 Alvin Ding',{f:MONO,size:13,lh:1.5,c:C.muted})); foot.appendChild(T('LinkedIn · Substack · Rise',{f:MONO,size:13,lh:1.5,c:C.muted}));
return {pageId:page.id, libId:lib.id, w:page.width, h:page.height, ids};
