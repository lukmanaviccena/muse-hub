// ================= SHOT: Semua Berhenti s03 anak maju selangkah lalu mundur, kendaraan merayap, 7.9167 s final (deterministic: window.__t = seconds) =================
const SHOT_LEN=7.9167,sm1=x=>x<=0?0:x>=1?1:x*x*(3-2*x),ramp=(t,a,b)=>sm1((t-a)/(b-a)),V3=(x,y,z)=>new T.Vector3(x,y,z);
scene.add(camera);camera.near=.3;camera.updateProjectionMatrix();
scene.add(camera);camera.near=.3;camera.updateProjectionMatrix();
// ---- ONE sun for every character & prop: same direction as the building shadows (SUN) ----
const SUNU={value:SUN.clone().normalize()};
function sunify(root){root.traverse(m=>{
 if(!m.isMesh||!m.material||m.material===shadowM||m.userData.sh)return;
 const g=m.geometry.type,round=g==='CircleGeometry'||(g==='PlaneGeometry'&&Math.abs(m.scale.x-m.scale.y)<.01*m.scale.x),mt=m.material.clone(),tx=!!mt.map,body=tx&&!round,sc=g==='CircleGeometry'?'.5':'1.';
 const key='sun'+(round?'R':'C')+(body?'B':'')+(tx?'T':'')+sc;mt.customProgramCacheKey=()=>key;
 mt.onBeforeCompile=sh=>{sh.uniforms.uSun=SUNU;
  sh.vertexShader=sh.vertexShader.replace('#include <common>','#include <common>\nuniform vec3 uSun;varying vec3 vSL;varying vec2 vLP;')
   .replace('#include <begin_vertex>','#include <begin_vertex>\n vec3 ax_=normalize((modelMatrix*vec4(1.,0.,0.,0.)).xyz),ay_=normalize((modelMatrix*vec4(0.,1.,0.,0.)).xyz),az_=normalize((modelMatrix*vec4(0.,0.,1.,0.)).xyz);vSL=vec3(dot(uSun,ax_),dot(uSun,ay_),dot(uSun,az_));vLP=position.xy;');
  sh.fragmentShader=sh.fragmentShader.replace('#include <common>','#include <common>\nvarying vec3 vSL;varying vec2 vLP;')
   .replace('gl_FragColor = vec4( outgoingLight, diffuseColor.a );',`{
  vec2 p=vLP*${sc}*2.;float fr=gl_FrontFacing?1.:-1.;vec3 n;
  ${round?'float r2=min(dot(p,p),.94);n=vec3(p,fr*sqrt(1.-r2));':'float px=clamp(p.x,-.97,.97);n=vec3(px,0.,fr*sqrt(1.-px*px));'}
  vec3 L=normalize(vec3(vSL.x*1.3,vSL.y,vSL.z));float d=dot(n,L);float lit=smoothstep(-.12,.5,d);
  vec3 tint=mix(vec3(.72,.77,.99),vec3(1.07,1.0,.88),lit);
  ${body?'tint*=mix(.88,1.,smoothstep(-1.,.5,p.y));':''}
  outgoingLight*=tint;
  ${tx?`float sg=vSL.x>=0.?1.:-1.,rs=.5+.5*smoothstep(0.,.4,abs(vSL.x));vec2 ts=vec2(1./256.,0.);
  float a5=texture2D(map,vUv+ts*5.*sg).a,a10=texture2D(map,vUv+ts*10.*sg).a;
  outgoingLight+=vec3(1.,.74,.42)*(1.-a10)*a5*diffuseColor.a*(.55*rs);`:''}
  gl_FragColor = vec4( outgoingLight, diffuseColor.a );}`)};
 m.material=mt})}
// ---- arms ----
const ARM={hang:[.09,.13,1,1],up:[1.95,3.05,1,1],wave:[1.45,2.55,1,1],hold:[.45,-2.35,1,1],throw:[2.7,3.0,1,1],chin:[.2,-2.5,.8,1.34]};
function mkArms(a){
 const o=a.o,{k,X,Y}=common(o),U=Math.max(.3,(o.hem-246)*k)/2,W=(o.kind==='kid'?22:24)*k;
 a.arm=[-1,1].map(s=>({S:[X(128+s*(o.wt/2-8)),Y(248)],rb:limbMesh(a.r.root,'sleeve',o.coat,.05),mt:mittenMesh(a.r.root,o.glove||o.skin,.58*k,.095),U,s,W}));
 a.r.arms.forEach(x=>x.visible=false)}
const mixA=(p,q,u)=>[0,1,2,3].map(i=>{const a=p[i]===undefined?1:p[i],b=q[i]===undefined?1:q[i];return a+(b-a)*u});
function armPose(a,t){const K=a.keys;let i=0;while(i<K.length-1&&t>=K[i+1].t)i++;const A=K[i],B=K[Math.min(i+1,K.length-1)],u=B.t>A.t?sm1((t-A.t)/(B.t-A.t)):0;
 a.arm.forEach(m=>{const side=m.s>0?'r':'l',p=mixA(A[side]||A.r,B[side]||B.r,u),L1=m.U*p[2],L2=m.U*p[3],th1=m.s*p[0],th2=m.s*p[1],
  E=[m.S[0]+L1*Math.sin(th1),m.S[1]-L1*Math.cos(th1)],H=[E[0]+L2*Math.sin(th2),E[1]-L2*Math.cos(th2)];
  m.rb.userData.set(m.S,E,H,m.W*1.02,m.W*.86,m.W*.72,m.W*.3);m.mt.userData.set(H,th2,m.s>0?1:-1)})}
const P_=window.__P||{},B0=28,F0=60,PIT=-3*Math.PI/180,CAM0=V3(-7.3,1.15,-18.1),dirB=b=>V3(Math.sin(b*Math.PI/180),0,-Math.cos(b*Math.PI/180)),rtB=V3(Math.cos(B0*Math.PI/180),0,Math.sin(B0*Math.PI/180));
const acts=[];
const CST=(()=>{const c=document.createElement('canvas');c.width=c.height=128;const g=c.getContext('2d'),gr=g.createRadialGradient(64,64,0,64,64,64);gr.addColorStop(0,'rgba(12,8,30,.62)');gr.addColorStop(.5,'rgba(12,8,30,.30)');gr.addColorStop(1,'rgba(12,8,30,0)');g.fillStyle=gr;g.fillRect(0,0,128,128);return new T.CanvasTexture(c)})();
function actor(o,x,z,o2,t0,keys,opt){opt=opt||{};
 o.prop='none';const r=buildPerson(o),g=new T.Group(),sh=new T.Mesh(shadowGeo,shadowM);sh.rotation.x=-Math.PI/2;sh.scale.set(2.3,.3,1);
 const cs=new T.Mesh(new T.PlaneGeometry(1,1),new T.MeshBasicMaterial({map:CST,transparent:true,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-2,polygonOffsetUnits:-2}));cs.userData.sh=true;cs.rotation.x=-Math.PI/2;{const kk=common(o).k;cs.scale.set(100*kk,42*kk,1)}cs.position.y=.03;
 g.add(sh,cs,r.root);scene.add(g);const y0=opt.y0!==undefined?opt.y0:gY(x,z);g.position.set(x,y0,z);
 const a=Object.assign({g,r,o,x0:x,z0:z,y0,t0,hopH:0,dx:0,dz:0,sh,cs,keys},opt);
 if(o2){const {k,Y}=common(o),L=Array.isArray(o2)?o2:[{t:t0+.03,o:o2}];a.h1=r.root.children[1];a.fc=[{t:-9,m:a.h1}].concat(L.map(f=>{const m=part(r.root,drawHead(Object.assign({},o,f.o),false),256*k,256*k,0,Y(128),.031);m.visible=false;return{t:f.t,m}}))}
 mkArms(a);sunify(r.root);acts.push(a);return a}
const actUpd=(a,t)=>{
 const q=(t-a.t0)/.36,hop=q>0&&q<1?Math.sin(Math.PI*q)*a.hopH:0,bk=ramp(t,a.t0,a.t0+.45);
 if(a.fc){let j=0;while(j<a.fc.length-1&&t>=a.fc[j+1].t)j++;a.fc.forEach((f,i)=>f.m.visible=i===j)}
 a.g.position.set(a.x0+a.dx*bk,a.y0+hop,a.z0+a.dz*bk);a.cs.position.y=.03-hop;armPose(a,t);
 if(a.life){a.r.root.scale.y=1+.0075*Math.sin(6.2832*.32*t);a.r.root.rotation.z=.007*Math.sin(6.2832*.21*t+.8);a.r.root.position.x=.006*Math.sin(6.2832*.21*t+.8)}};
const mkO=(kind,ov)=>Object.assign(spec(kind),ov);
const shock=t0=>[{t:0,r:ARM.hang,l:ARM.hang},{t:t0-.02,r:ARM.hang,l:ARM.hang},{t:t0+.22,r:ARM.up,l:ARM.up}];

// ---- geografi tetap semua shot: anak menyeberang utara->selatan di x=-3.6; kereta roti +x lajur z=-24.6; mobil hitam -x lajur z=-29.4; polisi (-1.2,-27.0) ----
const CHILD={skin:'#c98a5e',coat:'#b84a2e',tie:'#7a2e1e',shirt:'#f6efdc',hc:'#4a3421',hairc:'#241610',lip:'#8a4a34',look:[0,1],h:1.22,type:'work',hat:'flat',hair:'short',prop:'none',glasses:false,stache:false};
const childSpec=(expr,turn)=>Object.assign(spec('kid'),CHILD,{expr,turn});
const POL={skin:'#e8c39a',glove:'#f4f2ec',coat:'#22385e',tie:'#162238',shirt:'#dfe8f2',hc:'#1c2e4f',hairc:'#2a1a12',lip:'#9a5a44',look:[0,1],h:1.80,type:'coat',hat:'none',hair:'short',prop:'none',glasses:false,stache:true};
const polSpec=(expr,turn)=>Object.assign(spec('man'),POL,{expr,turn});
const wagDriverSpec=expr=>Object.assign(driverSpec(),{expr,coat:'#6b3a2e',hat:'bowler',stache:true,skin:'#e0aa7a'});
const carDriverSpec=expr=>Object.assign(driverSpec(),{expr,coat:'#333a44',hat:'flat',skin:'#f0c8a0'});
const clamp01=x=>Math.max(0,Math.min(1,x));
// jarak tempuh: kecepatan tetap v sampai tb, lalu rem linear berhenti tepat di ts
const brakeS=(t,v,tb,ts)=>{if(t<tb)return v*t;const d=Math.min(t-tb,ts-tb);return v*tb+v*d-.5*(v/(ts-tb))*d*d};
const brakeV=(t,v,tb,ts)=>t<tb?1:Math.max(0,1-(t-tb)/(ts-tb));
// gerak merayap/mulai jalan halus dari s0 ke s1 pada [a,b]
const creep=(t,a,b,s0,s1)=>s0+(s1-s0)*sm1(clamp01((t-a)/(b-a)));
scene.children.forEach(m=>{if(m.isMesh&&Math.abs(m.position.x+7.35)<.15&&Math.abs(m.position.z+20.4)<.15){m.position.x=-10.5;m.position.z=-21.0}});
function breadBasket(wag){ // keranjang roti di atas boks kereta; poros di alas agar bergoyang tanpa jatuh
 const G=new T.Group();G.position.set(-.35,2.24,0);wag.g.add(G);
 const c=cv(256,128),g=c.getContext('2d');g.lineCap=g.lineJoin='round';
 [[58,34],[128,26],[198,34]].forEach(p=>{g.beginPath();g.ellipse(p[0],p[1],42,20,0,0,6.2832);g.fillStyle='#c98a4a';g.fill();g.lineWidth=5;g.strokeStyle=INK;g.stroke();
  [-16,0,16].forEach(o=>{g.beginPath();g.moveTo(p[0]+o-6,p[1]-8);g.lineTo(p[0]+o+6,p[1]+6);g.lineWidth=4;g.strokeStyle='#7a4a24';g.stroke()})});
 g.beginPath();g.moveTo(18,52);g.lineTo(238,52);g.lineTo(216,118);g.lineTo(40,118);g.closePath();g.fillStyle='#a8743c';g.fill();g.lineWidth=6;g.strokeStyle=INK;g.stroke();
 for(let y=66;y<116;y+=14){g.beginPath();g.moveTo(26,y);g.lineTo(230,y);g.lineWidth=4;g.strokeStyle='#6b4424';g.stroke()}
 for(let x=52;x<220;x+=28){g.beginPath();g.moveTo(x,54);g.lineTo(x-8,116);g.lineWidth=4;g.strokeStyle='rgba(107,68,36,.65)';g.stroke()}
 g.beginPath();g.moveTo(14,52);g.lineTo(242,52);g.lineWidth=10;g.strokeStyle='#7a5230';g.stroke();
 [1,-1].forEach(s=>{const m=new T.Mesh(new T.PlaneGeometry(1.15,.58),new T.MeshBasicMaterial({map:tex(c),transparent:true,alphaTest:.05,side:T.DoubleSide}));
  m.position.set(0,.29,s*.62);if(s<0)m.rotation.y=Math.PI;G.add(m)});
 sunify(G);return G}
function addVehicles(wagExpr,carExpr){
 const wag=carriage({driver:wagDriverSpec(wagExpr)}),car=modelT({color:'#17181c',driver:carDriverSpec(carExpr)});
 [wag,car].forEach(v=>{v.g.rotation.order='YXZ';scene.add(v.g);[v.driver,v.fdrv].forEach(d=>sunify(d.root))});
 const basket=breadBasket(wag);
 return{wag,car,basket}}
function placeWag(v,x,dist,t,speed,lean){v.wag.g.position.set(x,.04,-24.6);v.wag.g.rotation.y=0;v.wag.upd(dist,t,speed,lean||0,0)}
function placeCar(v,x,dist,t,speed,lean){v.car.g.position.set(x,.04,-29.4);v.car.g.rotation.y=Math.PI;v.car.upd(dist,t,speed,lean||0)}
function basketSway(v,t,tStop,amp){const dt=Math.max(0,t-tStop);v.basket.rotation.z=(amp||.16)*Math.sin(dt*7.5)*Math.exp(-dt*1.15)*(t>=tStop?1:0);
 v.basket.position.y=2.24+.035*Math.abs(Math.sin(dt*7.5))*Math.exp(-dt*1.4)*(t>=tStop?1:0)}
function platform(x,z){const y0=gY(x,z),pg=new T.Group();pg.position.set(x,y0,z);scene.add(pg);
 const cyl=new T.Mesh(new T.CylinderGeometry(.56,.60,.16,24),[new T.MeshLambertMaterial({color:0x4a4640}),new T.MeshLambertMaterial({color:0x8c7e6a}),new T.MeshLambertMaterial({color:0x2b2620})]);
 cyl.position.y=.08;cyl.castShadow=cyl.receiveShadow=true;pg.add(cyl);
 const rim=new T.Mesh(new T.CylinderGeometry(.58,.58,.025,24,1,true),new T.MeshBasicMaterial({color:0x1c1511,side:T.DoubleSide}));rim.position.y=.15;pg.add(rim);
 return y0+.16}
function policeActor(faceSwaps,t0,keys){const topY=platform(-1.2,-27.0);
 const pol=actor(polSpec('calm',0),-1.2,-27.0,faceSwaps,t0,keys,{y0:topY,life:true});
 const o=pol.o,{k,Y}=common(o);
 const hc=cv(256,256),g=hc.getContext('2d');g.lineCap=g.lineJoin='round';
 const hg=g.createLinearGradient(76,20,180,90);hg.addColorStop(0,'#2c4878');hg.addColorStop(.6,'#1f3458');hg.addColorStop(1,'#14223a');
 g.beginPath();g.moveTo(64,98);g.quadraticCurveTo(68,14,128,12);g.quadraticCurveTo(188,14,192,98);g.closePath();g.fillStyle=hg;g.fill();g.lineWidth=5;g.strokeStyle=INK;g.stroke();
 g.beginPath();g.ellipse(128,98,86,13,0,0,7);g.fillStyle='#192a48';g.fill();g.lineWidth=4.5;g.strokeStyle=INK;g.stroke();
 g.beginPath();g.ellipse(128,60,15,20,0,0,7);g.fillStyle='#e6c35a';g.fill();g.lineWidth=3;g.strokeStyle=INK;g.stroke();
 g.beginPath();g.arc(128,13,8,0,7);g.fillStyle='#e6c35a';g.fill();g.lineWidth=3;g.strokeStyle=INK;g.stroke();
 sunify(part(pol.r.root,hc,256*k,256*k,0,Y(128),.036));
 const bc=cv(64,64),bg=bc.getContext('2d');bg.beginPath();bg.arc(32,32,20,0,7);bg.fillStyle='#e6c35a';bg.fill();bg.lineWidth=5;bg.strokeStyle=INK;bg.stroke();
 sunify(part(pol.r.root,bc,50*k,50*k,common(o).X(150),Y(262),.025));
 return pol}
function sideChild(expr){const o=Object.assign(childSpec(expr||'worried',0),{prop:'none'}),w=buildSide(o),g=new T.Group();
 const sh=new T.Mesh(shadowGeo,shadowM);sh.rotation.x=-Math.PI/2;sh.scale.set(1.5,.35,1);sh.position.y=.03;g.add(sh,w.root);scene.add(g);sunify(w.root);
 g.rotation.y=Math.PI/2; // rig samping menghadap -z (menyeberang ke selatan)
 return{g,w,sh}}
function bystanders(list){list.forEach((b,i)=>{const o=Object.assign(spec(b[2]),{expr:'worried',turn:0,prop:'none',glasses:false});
 actor(o,b[0],b[1],null,0,[{t:0,r:ARM.hang,l:ARM.hang}],{life:true})})}
function finishActs(t){for(const a of acts){actUpd(a,t);const g=a.g;
  if(a.keepPos)g.position.set(a.keepPos[0],a.keepPos[1],a.keepPos[2]);
  g.rotation.y=Math.atan2(camera.position.x-g.position.x,camera.position.z-g.position.z);
  const ps=g.rotation.y,dx=.45,dz=-.89,lx=dx*Math.cos(ps)-dz*Math.sin(ps),lz=dx*Math.sin(ps)+dz*Math.cos(ps);
  a.sh.rotation.z=Math.atan2(-lz,lx);a.sh.position.set(lx*1.15,.04-(g.position.y-a.y0),lz*1.15)}}
function setCam(p,l,f,shift){camera.position.copy(p);camera.fov=f;camera.updateProjectionMatrix();
 camera.projectionMatrix.elements[9]=shift||0;camera.projectionMatrixInverse.copy(camera.projectionMatrix).invert();
 camera.lookAt(l);camera.updateMatrixWorld();
 if(window.__cam){camera.position.set(...window.__cam.p);camera.fov=window.__cam.f||50;camera.updateProjectionMatrix();camera.lookAt(...window.__cam.l);camera.updateMatrixWorld()}}
const lerp3=(a,b,u)=>V3(a.x+(b.x-a.x)*u,a.y+(b.y-a.y)*u,a.z+(b.z-a.z)*u);
const AXIS=V3(Math.sin(B0*Math.PI/180)*Math.cos(PIT),-Math.sin(PIT),-Math.cos(B0*Math.PI/180)*Math.cos(PIT));
const tanH0=Math.tan(F0/2*Math.PI/180)*.5625,atF=(xf,d)=>CAM0.clone().addScaledVector(dirB(B0),d).addScaledVector(rtB,(xf-.5)*2*tanH0*d);
const SHIFT0=.14;

const V=addVehicles('calm','calm');
const pol=policeActor([{t:6.2,o:{expr:'worried',turn:-1}}],0,[{t:0,r:ARM.hang,l:ARM.hang}]);
const kid=actor(childSpec('worried',0),-3.6,-20.6,[{t:3.9,o:{expr:'shock',turn:-1}},{t:5.0,o:{expr:'worried',turn:1}},{t:6.7,o:{expr:'shock',turn:1}}],0,
 [{t:0,r:ARM.hang,l:ARM.hang},{t:2.4,r:ARM.hang,l:ARM.hang},{t:2.9,r:ARM.wave,l:ARM.hang},{t:4.3,r:ARM.throw,l:ARM.throw},
  {t:5.0,r:ARM.hang,l:ARM.hang},{t:5.7,r:ARM.hang,l:ARM.wave},{t:7.0,r:ARM.throw,l:ARM.throw},{t:7.9167,r:ARM.hang,l:ARM.hang}],{life:true});
const CAM1=V3(-6.9,1.2,-19.0),LOOK0=V3(-2.7,.95,-24.2),LOOK1=V3(-2.6,1.0,-26.2);
window.__actors={anak:kid.g,polisi:pol.g,kereta:V.wag.g,mobil:V.car.g};
function shotAt(t){
 // dua percobaan: langkah maju (z -20.6 -> -21.75) lalu mundur saat kendaraan arah lain merayap
 const step1=ramp(t,2.6,3.6)*(1-ramp(t,4.3,5.0)),step2=ramp(t,5.4,6.3)*(1-ramp(t,7.0,7.7));
 const step=Math.max(step1,step2),bob=Math.abs(Math.sin(t*9))*.035*(step1*(1-step1)+step2*(1-step2))*4;
 kid.keepPos=[-3.6,gY(-3.6,-20.6)+bob,-20.6-1.15*step];
 // kereta merayap +0.5 m (ke x=-9.5) pada percobaan pertama; mobil merayap -0.5 m (ke x=-1.4) pada percobaan kedua
 const wx=creep(t,3.5,4.6,-10.0,-9.5),cx=creep(t,6.2,7.3,-0.9,-1.4);
 placeWag(V,wx,9.1+(wx+10.0),t,t>3.5&&t<4.6?.35:0,0);
 placeCar(V,cx,21.25+(-0.9-cx),t,t>6.2&&t<7.3?.35:0,0);
 const u=sm1(clamp01(t/7.9));
 setCam(lerp3(CAM0,CAM1,u),lerp3(LOOK0,LOOK1,u),60-3*u,SHIFT0);
 finishActs(t);[V.wag,V.car].forEach(x=>x.view(camera));
 pm.uniforms.cNear.value=.3;pm.uniforms.focus.value=4.2;pm.uniforms.range.value=40}
window.__K={drawHead,driverSpec,spec,buildPerson,buildSide,modelT,carriage,limbMesh,mittenMesh};
