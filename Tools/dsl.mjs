// Short helpers that return SVG path text (only M L C Q A Z, absolute) for a 240 x 200 space.
const f=(v)=>String(Math.round(v*10)/10), s=(...a)=>a.map(v=>typeof v==='number'?f(v):v).filter(v=>v!=='').join(' ');
export const E=(x,y,a,b=a)=>s('M',x-a,y,'A',a,b,0,1,1,x+a,y,'A',a,b,0,1,1,x-a,y,'Z');      // ellipse: centre x y, radii a b
export const C=(x,y,r)=>E(x,y,r,r);                                                          // circle
export const D=(x,y,r,i)=>C(x,y,r)+' '+s('M',x-i,y,'A',i,i,0,1,0,x+i,y,'A',i,i,0,1,0,x-i,y,'Z'); // ring: outer radius r, hole radius i
const arc=(r,x,y,w=1)=>r?s('A',r,r,0,0,w,x,y):'';
const corners=(r,w,h)=>(Array.isArray(r)?r:[r,r,r,r]).map(v=>Math.max(0,Math.min(v,w/2,h)));
export const R=(x,y,w,h,r=0)=>{const [a,b,c,d]=corners(r,w,h);                               // rounded box; r = radius or [topLeft,topRight,bottomRight,bottomLeft]
  return s('M',x+a,y,'L',x+w-b,y,arc(b,x+w,y+b),'L',x+w,y+h-c,arc(c,x+w-c,y+h),'L',x+d,y+h,arc(d,x,y+h-d),'L',x,y+a,arc(a,x+a,y),'Z');};
export const F=(x,y,w,h,r,t)=>{const X=x+t,Y=y+t,W=w-2*t,H=h-2*t,q=Math.max(0,Math.min(r-t,W/2,H/2)); // frame: box with a hole, t = thickness
  return R(x,y,w,h,r)+' '+s('M',X+q,Y,arc(q,X,Y+q,0),'L',X,Y+H-q,arc(q,X+q,Y+H,0),'L',X+W-q,Y+H,arc(q,X+W,Y+H-q,0),'L',X+W,Y+q,arc(q,X+W-q,Y,0),'Z');};
const points=(a)=>{const o=[];for(let i=0;i<a.length;)Array.isArray(a[i])?o.push(a[i++]):(o.push([a[i],a[i+1]]),i+=2);return o;};
const bend=(p,c,n,r)=>{const u=Math.hypot(p[0]-c[0],p[1]-c[1]),v=Math.hypot(n[0]-c[0],n[1]-c[1]),t=Math.min(c[2]??r,u/2,v/2);
  return [[c[0]+(p[0]-c[0])*t/u,c[1]+(p[1]-c[1])*t/u],[c[0]+(n[0]-c[0])*t/v,c[1]+(n[1]-c[1])*t/v]];};
export const P=(r,...a)=>{const q=points(a),n=q.length;                                       // polygon with corners rounded by r; a corner can be [x,y,its own r]
  return q.map((c,i)=>{const [A,B]=bend(q[(i+n-1)%n],c,q[(i+1)%n],r);return s(i?'L':'M',...A,'Q',c[0],c[1],...B);}).join(' ')+' Z';};
export const O=(r,...a)=>{const q=points(a);                                                  // open line through points with rounded bends, for l()
  return q.map((c,i)=>{if(!i)return s('M',c[0],c[1]);if(i===q.length-1)return s('L',c[0],c[1]);const [A,B]=bend(q[i-1],c,q[i+1],r);return s('L',...A,'Q',c[0],c[1],...B);}).join(' ');};
const curve=(q,i,g)=>{const p=g(i-1),a=g(i),b=g(i+1),n=g(i+2);return s('C',a[0]+(b[0]-p[0])/6,a[1]+(b[1]-p[1])/6,b[0]-(n[0]-a[0])/6,b[1]-(n[1]-a[1])/6,b[0],b[1]);};
export const B=(...a)=>{const q=points(a),n=q.length,g=(i)=>q[(i+n)%n];return s('M',...q[0])+' '+q.map((_,i)=>curve(q,i,g)).join(' ')+' Z';}; // closed smooth blob through points
export const W=(...a)=>{const q=points(a),n=q.length,g=(i)=>q[Math.max(0,Math.min(n-1,i))];return s('M',...q[0])+' '+q.slice(1).map((_,i)=>curve(q,i,g)).join(' ');}; // open smooth line through points
const N={M:2,L:2,H:1,V:1,C:6,Q:4,A:7,Z:0};
function change(d,pt,k=1,ang=0,flip=false){let x=0,y=0;return d.match(/[A-Z][^A-Z]*/g).map(c=>{const t=c[0],v=(c.match(/-?\d*\.?\d+/g)||[]).map(Number),o=[];
  if(t==='Z')return 'Z';const n=N[t];for(let i=0;i<v.length;i+=n){const a=v.slice(i,i+n);
    if(t==='A'){o.push('A',a[0]*k,a[1]*k,flip?-a[2]+ang:a[2]+ang,a[3],flip?1-a[4]:a[4],...pt(a[5],a[6]));[x,y]=[a[5],a[6]];}
    else if(t==='H'||t==='V'){if(t==='H')x=a[0];else y=a[0];o.push('L',...pt(x,y));}
    else{o.push(t);for(let j=0;j<n;j+=2)o.push(...pt(a[j],a[j+1]));[x,y]=a.slice(-2);}}
  return s(...o);}).join(' ');}
export const T=(d,dx,dy)=>change(d,(x,y)=>[x+dx,y+dy]);                                       // move
export const MX=(d,ax=120)=>change(d,(x,y)=>[2*ax-x,y],1,0,true);                             // mirror left to right about x = ax
export const S=(d,k,cx=120,cy=100)=>change(d,(x,y)=>[cx+(x-cx)*k,cy+(y-cy)*k],k);             // scale about a point
export const rot=(d,deg,cx,cy)=>{const a=deg*Math.PI/180,c=Math.cos(a),z=Math.sin(a);return change(d,(x,y)=>[cx+(x-cx)*c-(y-cy)*z,cy+(x-cx)*z+(y-cy)*c],1,deg);}; // turn clockwise
const TONE={w:'white',k:'ink',s:'shade'};
const make=(part,tone,line,d,rest)=>({part,tone:TONE[tone],line,d,z:rest.find(v=>typeof v==='number'),details:rest.filter(Array.isArray).map(([t,e,n=0])=>({tone:TONE[t],line:n,d:e}))});
export const p=(part,tone,d,...rest)=>make(part,tone,0,d,rest);                               // filled part; rest = details ['tone',path] or ['tone',path,lineWidth], and a number for z
export const l=(part,tone,line,d,...rest)=>make(part,tone,line,d,rest);                        // tube, strap or wire: d is its middle line, line is its thickness
export const KITS=[];
export const K=(key,name,...parts)=>KITS.push({key,kit:{name,parts:parts.map((q,i)=>({...q,z:q.z??i}))}});
