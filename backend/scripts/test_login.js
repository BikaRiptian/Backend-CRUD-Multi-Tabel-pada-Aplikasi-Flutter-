const http=require('http');
const data=JSON.stringify({email:'admin@foodia.local',password:'admin123'});
const opts={hostname:'127.0.0.1',port:3000,path:'/api/auth/login',method:'POST',headers:{'Content-Type':'application/json','Content-Length':Buffer.byteLength(data)}};
const req=http.request(opts,res=>{console.log('status',res.statusCode); let buf=''; res.on('data',d=>buf+=d); res.on('end',()=>console.log('body',buf));});
req.on('error',e=>console.error('error',e)); req.write(data); req.end();
