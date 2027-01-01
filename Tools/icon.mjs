// Draws the app icon: a K moulded in parts, with one still to be paid for. Run: node Tools/icon.mjs
import {mkdirSync,writeFileSync} from 'node:fs';
import {openPage} from './chrome.mjs';

const set='App/Assets.xcassets',icon=`${set}/AppIcon.appiconset`,ground=`${set}/Ground.colorset`;
// The lower arm of the K, cut flat where it meets the bar and the other arm. The upper one is the same, mirrored.
const turn=42*Math.PI/180,s=Math.sin(turn),c=Math.cos(turn),half=66,end=[706,704],left=484,top=540;
const near=[end[0]+half*s,end[1]-half*c],far=[end[0]-half*s,end[1]+half*c];
const arm=`M${left} ${top}H${near[0]-(near[1]-top)*c/s}L${near}A${half} ${half} 0 0 1 ${far}L${left} ${far[1]-(far[0]-left)*s/c}Z`;
const svg=`<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024" stroke-linejoin="round">
<rect width="1024" height="1024" fill="#FF7A2F"/>
<path d="M352 110V250M706 110V300M706 914V724M352 914V770" stroke="#C4480A" stroke-width="40"/>
<rect x="110" y="110" width="804" height="804" rx="150" fill="none" stroke="#C4480A" stroke-width="56"/>
<rect x="84" y="84" width="856" height="856" rx="176" fill="none" stroke="#FFB183" stroke-width="12"/>
<rect x="272" y="226" width="160" height="572" rx="40" fill="#FFF"/>
<path d="${arm}" transform="matrix(1 0 0 -1 0 1024)" fill="#FFF" stroke="#FFF" stroke-width="32"/>
<path d="${arm}" fill="#C4480A" stroke="#FFB183" stroke-width="32"/><path d="${arm}" fill="#C4480A" stroke="#C4480A" stroke-width="10"/>
</svg>`;
mkdirSync(icon,{recursive:true});mkdirSync(ground,{recursive:true});
const page=await openPage(`<body style="margin:0">${svg}`,1024,1024);await page.picture(`${icon}/icon.png`);await page.close();
const info={author:'xcode',version:1},write=(path,data)=>writeFileSync(path,JSON.stringify(data,null,2)+'\n');
write(`${set}/Contents.json`,{info});
write(`${icon}/Contents.json`,{images:[{filename:'icon.png',idiom:'universal',platform:'ios',size:'1024x1024'}],info});
write(`${ground}/Contents.json`,{colors:[{idiom:'universal',color:{'color-space':'srgb',components:{red:'0xFF',green:'0x7A',blue:'0x2F',alpha:'1.000'}}}],info});
