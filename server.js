const http=require('http'),fs=require('fs'),path=require('path');
const root=process.cwd(),types={'.html':'text/html','.js':'text/javascript','.css':'text/css'};
http.createServer((req,res)=>{let p=decodeURIComponent(req.url.split('?')[0]);if(p==='/'||p==='')p='/index.html';p=path.join(root,p);if(!p.startsWith(root)||!fs.existsSync(p))p=path.join(root,'index.html');res.setHeader('Content-Type',types[path.extname(p)]||'application/octet-stream');fs.createReadStream(p).pipe(res)}).listen(3002,'0.0.0.0',()=>console.log('IRON HORIZON: 3002'));
