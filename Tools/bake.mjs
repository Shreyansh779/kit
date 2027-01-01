// node Tools/bake.mjs   turns the drawings in src/ and ready/ into App/Resources/kits.json and words.json, and checks them.
// Works out where the loose parts hang on the frame once, here, so the app only draws.
import {mkdirSync,readFileSync,readdirSync,writeFileSync} from 'node:fs';
import {openPage} from './chrome.mjs';import {KITS} from './dsl.mjs';import {KITS as PICKS,pick} from './pick.mjs';
const here=new URL('./',import.meta.url),at=(p)=>new URL(p,here);

for(const f of readdirSync(at('src')))await import(at('src/'+f));
const ready={'PS5':'ps5','guitar':'acoustic-guitar','camera':'dslr-camera','phone':'iphone-17','ring':'gold-ring-for-mom','gaming laptop':'gaming-laptop','graduation cap':'college-fees','sofa':'sofa','piggy bank':'emergency-fund','puppy':'golden-retriever-puppy','street motorbike':'ktm-duke-390','lehenga':'lehenga-for-sisters-wedding','headphones':'headphones'};
const title=(s)=>s[0].toUpperCase()+s.slice(1);
const drawn=new Map([...KITS.map(k=>[k.key,k.kit]),...Object.entries(ready).map(([key,f])=>[key,{...JSON.parse(readFileSync(at(`ready/${f}.json`),'utf8')),name:title(key)}])]);
const missing=PICKS.filter(p=>!drawn.has(p.kit)).map(p=>p.kit),extra=[...drawn.keys()].filter(k=>!PICKS.some(p=>p.kit===k));
if(missing.length||extra.length)throw Error(`no drawing for: ${missing} / no words for: ${extra}`);

// The app reads only absolute M, L, C, Q and Z, so lines and arcs are turned into those.
const r1=(v)=>+v.toFixed(1);
function arc(x1,y1,rx,ry,turn,large,sweep,x2,y2){ // the usual way from the SVG notes: find the centre, then a curve per quarter
  if(!rx||!ry||(x1===x2&&y1===y2))return [['L',x2,y2]];
  const f=turn*Math.PI/180,c=Math.cos(f),s=Math.sin(f),dx=(x1-x2)/2,dy=(y1-y2)/2,px=c*dx+s*dy,py=c*dy-s*dx;
  const grow=Math.sqrt(Math.max(1,(px/rx)**2+(py/ry)**2));rx*=grow;ry*=grow;
  const k=(large===sweep?-1:1)*Math.sqrt(Math.max(0,(rx*rx*ry*ry-rx*rx*py*py-ry*ry*px*px)/(rx*rx*py*py+ry*ry*px*px))),qx=k*rx*py/ry,qy=-k*ry*px/rx;
  const mx=c*qx-s*qy+(x1+x2)/2,my=s*qx+c*qy+(y1+y2)/2,from=Math.atan2((py-qy)/ry,(px-qx)/rx);
  let by=Math.atan2((-py-qy)/ry,(-px-qx)/rx)-from;if(sweep&&by<0)by+=2*Math.PI;if(!sweep&&by>0)by-=2*Math.PI;
  const n=Math.ceil(Math.abs(by)/(Math.PI/2)-1e-6),step=by/n,h=4/3*Math.tan(step/4),on=(u,v)=>[mx+rx*u*c-ry*v*s,my+rx*u*s+ry*v*c],out=[];
  for(let i=0;i<n;i++){const a=from+i*step,b=a+step;out.push(['C',...on(Math.cos(a)-h*Math.sin(a),Math.sin(a)+h*Math.cos(a)),...on(Math.cos(b)+h*Math.sin(b),Math.sin(b)-h*Math.cos(b)),...(i===n-1?[x2,y2]:on(Math.cos(b),Math.sin(b)))]);}
  return out;
}
function plain(d){
  const COUNT={M:2,L:2,H:1,V:1,C:6,Q:4,A:7,Z:0},out=[];let x=0,y=0,sx=0,sy=0;
  for(const s of d.trim().match(/[A-Z][^A-Z]*/g)){
    let c=s[0];const n=(s.match(/-?\d*\.?\d+/g)||[]).map(Number);
    if(c==='Z'){out.push('Z');x=sx;y=sy;continue;}
    for(let i=0;i<n.length;i+=COUNT[c]){
      const v=n.slice(i,i+COUNT[c]);let step=[[c,...v]];
      if(c==='H')step=[['L',v[0],y]];if(c==='V')step=[['L',x,v[0]]];if(c==='A')step=arc(x,y,...v);if(c==='M'&&i)step=[['L',...v]];
      for(const [k,...p] of step){out.push(k,...p.map(r1));[x,y]=p.slice(-2);}
      if(c==='M'&&!i)[sx,sy]=[x,y];
    }
  }
  return out.join(' ');
}

const kits=[...drawn].map(([key,kit])=>({key,name:kit.name,parts:kit.parts.map(p=>({...p,line:+p.line||0,details:p.details||[]}))}));
const page=await openPage(`<!doctype html><svg id=svg></svg><script>${readFileSync(at('layout.js'),'utf8')}</script>`,800,600);
const placed=JSON.parse(await page.run(`JSON.stringify(${JSON.stringify(kits)}.map(k=>layout(document.getElementById('svg'),k.parts)))`));await page.close();

const TONE={white:'w',ink:'k',shade:'s'},shape=({tone,d,line})=>({tone:TONE[tone],d:plain(d),...(line?{line}:{})}),round=(v)=>JSON.parse(JSON.stringify(v,(_,x)=>typeof x==='number'?+x.toFixed(4):x));
const baked=kits.map((k,i)=>{const {box,home,done,parts}=placed[i],order=k.parts.map((_,j)=>j).sort((a,b)=>k.parts[a].z-k.parts[b].z);
  return round({id:k.key,name:k.name,box,home,done,parts:k.parts.map((p,j)=>({name:p.part,...parts[j],depth:order.indexOf(j),shapes:[p,...p.details].map(shape)}))});});
mkdirSync(at('../App/Resources'),{recursive:true});
writeFileSync(at('../App/Resources/kits.json'),JSON.stringify(baked));
writeFileSync(at('../App/Resources/words.json'),JSON.stringify(PICKS.map(({kit,words})=>({kit,words:words.map(w=>w[0]),scores:words.map(w=>w[1])}))));

// Goals people might type and what pick.mjs makes of them, for the app's own test.
const goals=readFileSync(at('goals.txt'),'utf8').split('\n').map(l=>l.trim()).filter(Boolean);
writeFileSync(at('../Tests/picks.txt'),goals.map(g=>`${g}|${pick(g).kit??''}`).join('\n')+'\n');
console.log(`${baked.length} kits, ${goals.length} goals`);
