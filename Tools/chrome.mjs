// Opens a page made here in headless Chrome, to measure it or take its picture. Set CHROME if it is installed elsewhere.
import {spawn} from 'node:child_process';import {mkdtempSync,rmSync,writeFileSync} from 'node:fs';import {tmpdir} from 'node:os';import {join} from 'node:path';import {pathToFileURL} from 'node:url';

const wait=(ms)=>new Promise(r=>setTimeout(r,ms));
export async function openPage(html,width,height){
  const dir=mkdtempSync(join(tmpdir(),'kit-')),file=join(dir,'page.html'),port=9200+Math.floor(Math.random()*700);writeFileSync(file,html);
  const chrome=spawn(process.env.CHROME||'C:/Program Files/Google/Chrome/Application/chrome.exe',['--headless=new',`--remote-debugging-port=${port}`,`--user-data-dir=${join(dir,'profile')}`,'--no-first-run','--hide-scrollbars','about:blank'],{stdio:'ignore'});
  let tab;for(let i=0;i<100&&!tab;i++){await wait(150);try{tab=(await(await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x=>x.type==='page');}catch{}}
  if(!tab)throw Error('Chrome did not start');
  const ws=new WebSocket(tab.webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);
  let id=0;const waiting={};ws.onmessage=(m)=>{const d=JSON.parse(m.data);waiting[d.id]?.(d);delete waiting[d.id];};
  const send=(method,params={})=>new Promise(r=>{waiting[++id]=r;ws.send(JSON.stringify({id,method,params}));});
  await send('Page.enable');await send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:false});await send('Page.navigate',{url:pathToFileURL(file).href});
  const run=async(expression)=>{const {result}=await send('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});if(result.exceptionDetails)throw Error(result.exceptionDetails.exception?.description);return result.result.value;};
  for(let i=0;i<100&&!await run('document.readyState==="complete"&&location.protocol==="file:"');i++)await wait(50);
  return {run,async picture(path,clear=false){if(clear)await send('Emulation.setDefaultBackgroundColorOverride',{color:{r:0,g:0,b:0,a:0}});writeFileSync(path,Buffer.from((await send('Page.captureScreenshot',{format:'png'})).result.data,'base64'));},
    async close(){const gone=new Promise(r=>chrome.once('exit',r));await send('Browser.close');ws.close();await gone;rmSync(dir,{recursive:true,force:true,maxRetries:9,retryDelay:200});}};
}
