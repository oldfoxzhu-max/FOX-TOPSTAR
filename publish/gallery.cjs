// GitHub workflow. Inputs are public pictures, never commands.
const fs=require('node:fs'),cp=require('node:child_process'),crypto=require('node:crypto'),path=require('node:path');
const out='catalog/entry',base='wallpapers',files=[],problems=[];
fs.mkdirSync(out,{recursive:true});
const exec=(argv)=>cp.execFileSync('convert',['-limit','thread','2','-limit','memory','256MiB','-limit','map','512MiB',...argv],{timeout:30000,maxBuffer:4096,stdio:['ignore','pipe','pipe']});
for(const f of fs.readdirSync(base,{withFileTypes:true}).sort((a,b)=>a.name.localeCompare(b.name,'en'))){
 const file=f.name;
 if(!f.isFile()||!/^(?!\.)[^/\\\x00-\x1f]{1,86}\.(?:webp|jpe?g|png)$/i.test(file))continue;
 try{
  const p=path.join(base,file);
  if(fs.statSync(p).size>8*1024*1024)throw Error('Oversize');
  const data=fs.readFileSync(p),hex=data.subarray(0,12).toString('hex');
  let type=hex.startsWith('ffd8ff')?'jpeg':hex.startsWith('89504e470d0a1a0a')?'png':/^52494646.{8}57454250$/.test(hex)?'webp':null;
  if(!type||!file.toLowerCase().replace(/\.jpg$/,'.jpeg').endsWith('.'+type))throw Error('Format');
  if(type==='png'&&data.includes(Buffer.from('acTL'))||type==='webp'&&data.includes(Buffer.from('ANIM')))throw Error('Static files only');
  const id=crypto.createHash('sha256').update(data).digest('hex').slice(0,32);
  if(files.some(v=>v.id===id))continue;
  const source=type+':'+p;
  let clean='build-'+id+'.'+type;
  try{
   fs.copyFileSync(p,clean,fs.constants.COPYFILE_EXCL);
   const image=type+':'+clean+'[0]';
   const dims=exec([image,'-ping','-format','%w %h','info:']).toString().split(' ').map(Number);
   if(!dims[0]||!dims[1]||dims[0]*dims[1]>40000000)throw Error('Size');
   const full=out+'/'+id+'.webp';
   exec([image,'-auto-orient','-colorspace','sRGB','-background','white','-alpha','remove','-alpha','off','-resize','1920x1080^','-gravity','center','-extent','1920x1080','-strip','-quality','91',full]);
   exec([full,'-resize','480x270','-quality','82',out+'/'+id+'-s.webp']);
   const size=fs.statSync(full).size;
   if(size>8*1024*1024)throw Error('Size');
   files.push({id,name:file.replace(/\.[^.]+$/,'').replace(/[\u202a-\u202e\u2066-\u2069]/gu,'').slice(0,80),bytes:size});
  }finally{fs.rmSync(clean,{force:true})}
 }catch{problems.push(file)}
}
for(const s of fs.readdirSync(out)){
 if(/^[a-f0-9]{32}(-s)?\.webp$/.test(s)&&!files.some(a=>s.startsWith(a.id)))fs.unlinkSync(path.join(out,s));
}
if(files.length>240)throw Error("Too many wallpapers");
fs.writeFileSync(out+'/index.json',JSON.stringify({format:1,images:files,skipped:problems},null,2)+'\n');
console.log('Published wallpapers:',files.length,'Skipped:',problems.length);
if(problems.length>0)console.log('::warning::Some pictures could not be processed. See catalog/entry/index.json.');

