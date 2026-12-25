* Five Dancers, One Mean | Christmas in Stata and Mata
* Run the entire file in a writable folder. Replaces Ensemble.html.
version 16
* Set to 1 to save a new ensemble.dta (will not overwrite an existing dataset).
local savedata 0
tempfile stage
preserve
clear
quietly set obs 720
generate int frame = floor((_n-1)/5)
generate byte dancer = mod(_n-1,5)+1
generate double seconds = frame/24
local controls arm_r arm_l elbow_r elbow_l sway yaw timing stride
foreach c of local controls {
    quietly generate double `c' = .
    quietly generate double mu_`c' = .
    quietly generate double e_`c' = .
}
capture mata: mata drop five_motion()
capture mata: mata drop five_stage()
capture mata: mata drop five_show()
mata:
// A six-second phrase sampled at 24 fps. All angles in degrees.
// These are simulated observations, with smooth, dancer-specific timing.
real rowvector five_motion(real scalar frame,real scalar id)
{
    real scalar t,u,p,q,r,l,er,el,s,y,timing,stride,lag,style
    t=frame/24
    u=2*pi()*t/6
    lag=(-.58,.28,.04,-.32,.63)[id]
    style=(1,-.85,.3,-.52,.07)[id]
    p=4*u+lag+.17*sin(2*u+id)
    q=2*u+lag+.22*cos(3*u+id)
    r=90+.80*(44*sin(q)+16*cos(p)+9*style)
    l=90+.80*(42*cos(q+1.2)+15*sin(p-.5)-10*style)
    er=51+20*cos(p+.2)+9*style
    el=52+18*sin(p+.3)-10*style
    s=10*sin(p)+2*style
    y=24*sin(q)+8*cos(p)+6*style
    timing=lag*180/pi()+8*sin(2*u+id)
    stride=1+.16*style+.07*sin(2*u+id)
    return((r,l,er,el,s,y,timing,stride))
}
string scalar five_stage() {
    string scalar html
    html=""
    html=html+"<!doctype html><html lang=~en~><meta charset=~utf-8~><meta name=~viewport~ content=~width=device-width, initial-scale=1~>"+char(10)
    html=html+"<title>Five Dancers, One Mean</title>"+char(10)
    html=html+"<style>*{box-sizing:border-box}body{margin:0;background:#050819;color:#ffe8b1;text-align:center;font:14px system-ui}canvas{width:min(100vw,calc(100svh - 155px));display:block;margin:auto;cursor:pointer}nav{display:flex;gap:16px;align-items:center;justify-content:center;height:49px}button,select{color:inherit;border:1px solid #64546c;border-radius:22px;background:#0c1131;font:inherit;padding:7px 14px}input{width:min(39vw,330px);accent-color:#ffc470}button,select{cursor:pointer}output{font-variant-numeric:tabular-nums;color:#9fdae1}@media(max-width:530px){nav{gap:5px;font-size:12px}button,select{padding:6px 7px}input{width:25vw}}</style>"+char(10)
    html=html+"<canvas width=~1080~ height=~1080~ aria-label=~Five dancers perform a repeated phrase. The scale controls their deviations from the mean motion.~></canvas>"+char(10)
    html=html+"<nav><button id=~play~>Pause</button><input aria-label=~Seconds~ id=~time~ type=~range~ min=~0~ max=~31.999~ step=~.001~ value=~0~><output id=~clock~></output><button id=~reset~>Replay</button></nav>"+char(10)
    html=html+"<nav><label for=~scale~>Residual size</label><input id=~scale~ type=~range~ min=~0~ max=~200~ step=~1~ value=~0~><output id=~percent~>0%</output><button id=~auto~>Auto</button></nav>"+char(10)
    html=html+"<nav><button id=~compare~>Compare</button><select id=~rate~ aria-label=~Playback speed~><option value=~1~>1× speed</option><option value=~.5~>0.5×</option><option value=~.25~>0.25×</option></select>"+char(10)
    html=html+"<select id=~preset~ aria-label=~Fixed residual size~><option value=~~>Automatic</option><option value=~0~>0% · Mean</option><option value=~25~>25%</option><option value=~50~>50%</option><option value=~100~>100% · Simulated</option><option value=~200~>200% · Doubled</option></select></nav>"+char(10)
    html=html+"<script>"+char(10)
    html=html+"const {PI,cos,sin,sqrt,abs,min,max,floor}=Math,T=2*PI"+char(10)
    html=html+"let seed=123"+char(10)
    html=html+"const rand=()=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296)"+char(10)
    html=html+"const smooth=x=>(x=min(1,max(0,x)),x*x*(3-2*x))"+char(10)
    html=html+"const colors=['#fff3c3','#ff9827','#ef1533','#74efff','#98adff','#ff97cb','#97ffe4','#ffffff','#ff6655','#c790ff']"+char(10)
    html=html+"const cloud=[]"+char(10)
    html=html+"function limb(i,j,r,s,n,c=10){"+char(10)
    html=html+" for(let a=0;a<n;a++){"+char(10)
    html=html+"  let u=rand(),b=T*rand(),z=(r+(s-r)*u)*sqrt(rand())"+char(10)
    html=html+"  cloud.push([i,j,u,z*cos(b),z*sin(b),c,rand(),rand(),rand()])"+char(10)
    html=html+" }"+char(10)
    html=html+"}"+char(10)
    html=html+"limb(0,1,12,17,520);limb(1,2,5,5,38,0);limb(2,2,11,11,147,0)"+char(10)
    html=html+"limb(2,3,3,2,18,0);limb(2,4,12,6,156,2);limb(4,5,7,1,92,2);limb(5,5,4,4,28,7)"+char(10)
    html=html+"limb(1,1,9,9,70,2);limb(10,17,5,5,100);limb(6,13,7,7,80)"+char(10)
    html=html+"for(let a of [6,13]){"+char(10)
    html=html+" limb(a,a+1,8.8,6,220);limb(a+1,a+2,6.4,3.5,166);limb(a+2,a+3,5,3.5,86,0)"+char(10)
    html=html+" limb(a+4,a+5,6.5,4.5,116);limb(a+5,a+6,4.8,3.5,98);limb(a+6,a+6,5,5,37,7)"+char(10)
    html=html+"}"+char(10)
    html=html+"const sky=Array.from({length:1150},()=>[rand(),rand(),rand(),rand()])"+char(10)
    html=html+"const model=/*MODEL*/"+char(10)
    html=html+"const rad=Math.PI/180"+char(10)
    html=html+"function amount(t){"+char(10)
    html=html+" const s=(a,b)=>smooth((t-a)/(b-a))"+char(10)
    html=html+" return .5*s(5.6,6.4)+.5*s(11.6,12.4)+s(17.6,18.4)-2*s(24,28.5)"+char(10)
    html=html+"}"+char(10)
    html=html+"function rig(t,j,level){"+char(10)
    html=html+" const frame=floor(t*24+.000001)%144,row=model[frame]"+char(10)
    html=html+" const values=row.slice(0,8).map((v,k)=>v+level*row[8+8*j+k])"+char(10)
    html=html+" const [R,L,er,el,sway,yaw,timing,stride]=values"+char(10)
    html=html+" const beat=frame*T/36+timing*rad,forward=sin(yaw*rad),side=cos(yaw*rad)"+char(10)
    html=html+" const v=(x,y,z)=>[x*side+z*forward,y,z*side-x*forward]"+char(10)
    html=html+" const add=(a,b)=>a.map((x,k)=>x+b[k])"+char(10)
    html=html+" const dist=a=>Math.hypot(...a)"+char(10)
    html=html+" const step=sin(beat),weight=step*7*stride,h=85-7*step*step"+char(10)
    html=html+" const base=v(weight,h,0),neck=add(base,v(sway,53,3))"+char(10)
    html=html+" const head=add(neck,v(sway*.16,14,3))"+char(10)
    html=html+" const joints=[base,neck,head,add(head,v(0,0,10)),add(head,v(-3,16,0)),add(head,v(-19,11,0))]"+char(10)
    html=html+" for(let k of [-1,1]){"+char(10)
    html=html+"  const hip=add(base,v(k*9,0,0))"+char(10)
    html=html+"  const lift=max(0,-k*step)**2*stride"+char(10)
    html=html+"  const a=.33+.39*lift"+char(10)
    html=html+"  const toe=v(k*(18-9*lift),27*lift,15+16*lift)"+char(10)
    html=html+"  const ankle=add(toe,v(0,19*sin(a),-19*cos(a)))"+char(10)
    html=html+"  const d=ankle.map((x,i)=>x-hip[i]),len=dist(d)"+char(10)
    html=html+"  if(len>=92)throw Error('Leg reach exceeded')"+char(10)
    html=html+"  const axis=d.map(x=>x/len),bend=v(k*.12,0,1)"+char(10)
    html=html+"  const proj=bend.reduce((sum,x,i)=>sum+x*axis[i],0)"+char(10)
    html=html+"  const normal=bend.map((x,i)=>x-proj*axis[i])"+char(10)
    html=html+"  const knee=hip.map((x,i)=>x+d[i]/2+normal[i]*sqrt(46*46-len*len/4)/dist(normal))"+char(10)
    html=html+"  const shoulder=add(neck,v(k*18,-6,0))"+char(10)
    html=html+"  const upper=(k<0?R:L)*rad,lower=upper+(k<0?er:el)*rad"+char(10)
    html=html+"  const arm=(angle,len,dir)=>v(k*len*sin(angle)*cos(dir),-len*cos(angle),len*sin(angle)*sin(dir))"+char(10)
    html=html+"  const elbow=add(shoulder,arm(upper,31,.39)),hand=add(elbow,arm(lower,29,.62))"+char(10)
    html=html+"  joints.push(hip,knee,ankle,toe,shoulder,elbow,hand)"+char(10)
    html=html+" }"+char(10)
    html=html+" return {joints,values,delta:level*row[8+8*j],mean:row[0]}"+char(10)
    html=html+"}"+char(10)
    html=html+"function draw(t,dot,text,manual=null){"+char(10)
    html=html+" const star=(x,y,r,a)=>{for(let k=-12;k<=12;k++){let b=a*(1-abs(k)/13);dot(x+k*r/12,y,1.35,0,b);dot(x,y+k*r/10,1.4,0,b)}}"+char(10)
    html=html+" for(let [u,v,h,l] of sky){"+char(10)
    html=html+"   let x=1080*u+9*sin(t*1.3+T*l),y=((v+t*(.018+h*.02))%1)*920"+char(10)
    html=html+"   dot(x,y,.6+1.7*h*h,7,(.22+.14*cos(t*3+l*15))*smooth((900-y)/200))"+char(10)
    html=html+" }"+char(10)
    html=html+" for(let k=0;k<3;k++)for(let i=0;i<=100;i++){"+char(10)
    html=html+"   let x=i*10.8,y=5+29*k+(58+k*5)*sin(PI*i/100)"+char(10)
    html=html+"   dot(x,y,1.3,1,.6)"+char(10)
    html=html+"   if(i%6===2)dot(x,y+5,3.2,i%4?0:2,.7+.25*sin(t*4+i))"+char(10)
    html=html+" }"+char(10)
    html=html+" for(let s of [-1,1]){"+char(10)
    html=html+"  let x=540+s*505"+char(10)
    html=html+"  for(let i=0;i<970;i++){"+char(10)
    html=html+"   let u=i/970,b=u*47+t*.32,l=sky[i][2],r=u*80*(.62+.38*l)"+char(10)
    html=html+"   dot(x+cos(b)*r,327+390*u+sin(b)*r*.16,.82+l*1.16,i%9?6:2,(.06+.11*l)*(.75+.25*sin(b)))"+char(10)
    html=html+"   if(i%6===0)dot(x+cos(b)*80*u,327+390*u+sin(b)*u*20,2.1,1,.45)"+char(10)
    html=html+"  }"+char(10)
    html=html+"  star(x,322,19+3*cos(t*4),.95)"+char(10)
    html=html+" }"+char(10)
    html=html+" for(let i=-16;i<=16;i++)for(let j=0;j<120;j++){"+char(10)
    html=html+"  let u=j/120;dot(540+i*42*(1+u*1.2),700+u*119,.95,4,.17)"+char(10)
    html=html+" }"+char(10)
    html=html+" for(let i=0;i<6;i++)for(let j=0;j<540;j++)dot(2*j,700+10*i+1.95*i*i,1,4,.13)"+char(10)
    html=html+" const level=manual===null?amount(t):manual"+char(10)
    html=html+" const ending=manual===null?smooth((t-29.4)/1.25):0"+char(10)
    html=html+" const live=1-ending"+char(10)
    html=html+" const palette=[9,3,1,6,5]"+char(10)
    html=html+" const headline=level<.001?'In unison':abs(level-1)<.001?'Individual styles':abs(level-2)<.001?'Exaggerated differences':level<1?'Closer together':'Further apart'"+char(10)
    html=html+" text('Five Dancers, One Mean',540,207,102,0,1)"+char(10)
    html=html+" text('D A N C I N G   W I T H   R E S I D U A L S    ·    I I',540,269,19,3,1)"+char(10)
    html=html+" text('Residual size   '+Math.round(level*100)+'%     ·     '+headline,540,343,32,0,live)"+char(10)
    html=html+" const line=(x,y,X,Y,c,a,gap=2,r=1.1)=>{"+char(10)
    html=html+"   const n=max(1,Math.ceil(Math.hypot(X-x,Y-y)/gap))"+char(10)
    html=html+"   for(let i=0;i<=n;i++)dot(x+(X-x)*i/n,y+(Y-y)*i/n,r,c,a)"+char(10)
    html=html+" }"+char(10)
    html=html+" let mu=0"+char(10)
    html=html+" for(let j=0;j<5;j++){"+char(10)
    html=html+"   const {joints:B,delta,mean}=rig(t,j,level)"+char(10)
    html=html+"   mu=mean"+char(10)
    html=html+"   const cx=148+j*196,cy=746,scale=1.57,col=palette[j]"+char(10)
    html=html+"   const point=(p)=>[cx+scale*p[0],cy-scale*p[1]]"+char(10)
    html=html+"   for(let k of [9,16]){"+char(10)
    html=html+"     const [x,y]=point(B[k])"+char(10)
    html=html+"     for(let i=0;i<76;i++)dot(x+19*cos(i*T/76),cy+3+3*sin(i*T/76),1.15,col,.11/(1+B[k][1]*.06))"+char(10)
    html=html+"     if(B[k][1]<1.3)star(x,y,7,.55)"+char(10)
    html=html+"   }"+char(10)
    html=html+"   let n=0"+char(10)
    html=html+"   for(let [a,b,u,dx,dy,c,v,w,h] of cloud){"+char(10)
    html=html+"    n++"+char(10)
    html=html+"    const x=cx+scale*(B[a][0]*(1-u)+B[b][0]*u+dx)"+char(10)
    html=html+"    const y=cy-scale*(B[a][1]*(1-u)+B[b][1]*u+dy)"+char(10)
    html=html+"    const z=B[a][2]*(1-u)+B[b][2]*u"+char(10)
    html=html+"    let alpha=(c===2?.42:c===0?.5:.79)*(.28+.54*h)*(.77+.23*Math.tanh(z/15))"+char(10)
    html=html+"    if(b===9||b===16)alpha*=1.55"+char(10)
    html=html+"    const color=c===10?(v>.91?7:col):c"+char(10)
    html=html+"    const r=(.84+w*.96)*1.13"+char(10)
    html=html+"    dot(x,y,r,color,alpha)"+char(10)
    html=html+"    if(n%3===0&&y<=cy+6)dot(x+2*sin(y*.24+t*6),cy+(cy-y)*.53,r*1.2,color,alpha*.57*smooth(1-(cy-y)/132))"+char(10)
    html=html+"    if(n%181===0)star(x,y,6,alpha*(.5+.45*cos(t*9+n)))"+char(10)
    html=html+"   }"+char(10)
    html=html+"   const [sx,sy]=point(B[10]),[ex,ey]=point(B[11])"+char(10)
    html=html+"   if(level>.001){"+char(10)
    html=html+"    const [ax,ay]=point(rig(t,j,0).joints[11])"+char(10)
    html=html+"    line(sx,sy,ax,ay,0,.8*live,5,1.25)"+char(10)
    html=html+"    dot(ax,ay,2.7,0,live)"+char(10)
    html=html+"   }"+char(10)
    html=html+"   dot(ex,ey,3.6,col,.98*live)"+char(10)
    html=html+"   const tip=cx+delta*.88"+char(10)
    html=html+"   line(cx-79,929,cx+79,929,4,.51*live)"+char(10)
    html=html+"   line(cx,920,cx,938,7,.75*live)"+char(10)
    html=html+"   line(cx,929,tip,929,col,.87*live,1.5,1.8)"+char(10)
    html=html+"   dot(tip,929,3.75,col,live)"+char(10)
    html=html+"   text((delta>=.05?'+':'')+(abs(delta)<.05?'0.0':delta.toFixed(1))+'°',cx,987,29,col,live)"+char(10)
    html=html+" }"+char(10)
    html=html+" text('Right upper arm   ·   deviation from the mean ('+mu.toFixed(1)+'°)',540,864,26,7,live)"+char(10)
    html=html+" text('Merry Christmas',540,943,109,0,ending)"+char(10)
    html=html+" text('F R O M   K O R E A   T O   S T A T A L I S T',540,1009,20,3,ending)"+char(10)
    html=html+"}"+char(10)
    html=html+"function browser(){"+char(10)
    html=html+" const canvas=document.querySelector('canvas'),c=canvas.getContext('2d'),slider=document.querySelector('#time'),btn=document.querySelector('#play')"+char(10)
    html=html+" const bg=c.createRadialGradient(540,580,20,540,580,665)"+char(10)
    html=html+" bg.addColorStop(0,'#192252');bg.addColorStop(.66,'#0c1131');bg.addColorStop(1,'#050819')"+char(10)
    html=html+" const sprites=colors.map(col=>{"+char(10)
    html=html+"  const p=document.createElement('canvas');p.width=p.height=32"+char(10)
    html=html+"  const d=p.getContext('2d'),g=d.createRadialGradient(16,16,0,16,16,16)"+char(10)
    html=html+"  for(let [v,a] of [[0,'ff'],[.22,'ee'],[.32,'36'],[1,'00']])g.addColorStop(v,col+a)"+char(10)
    html=html+"  d.fillStyle=g;d.fillRect(0,0,32,32);return p"+char(10)
    html=html+" })"+char(10)
    html=html+" const dot=(x,y,r,k,a)=>{if(a>.002){c.globalAlpha=Math.min(1,a);c.drawImage(sprites[k],x-r*4,y-r*4,r*8,r*8)}}"+char(10)
    html=html+" const text=(s,x,y,size,k,a)=>{c.globalAlpha=a;c.fillStyle=colors[k];c.font=size+'px '+(size>100?'~Snell Roundhand~, cursive':'Georgia, serif');c.textAlign='center';c.fillText(s,x,y,975)}"+char(10)
    html=html+" const el=id=>document.querySelector('#'+id)"+char(10)
    html=html+" const res=el('scale'),rate=el('rate'),preset=el('preset')"+char(10)
    html=html+" let manual=null,last=performance.now(),playing=!matchMedia('(prefers-reduced-motion: reduce)').matches,time=playing?0:13"+char(10)
    html=html+" function render(){"+char(10)
    html=html+"  c.globalAlpha=1;c.globalCompositeOperation='source-over';c.fillStyle=bg;c.fillRect(0,0,1080,1080)"+char(10)
    html=html+"  c.globalCompositeOperation='lighter';draw(time,dot,text,manual)"+char(10)
    html=html+"  slider.value=time;el('clock').textContent='0:'+String(floor(time)).padStart(2,'0')+' / 0:32'"+char(10)
    html=html+"  res.value=Math.round(100*(manual===null?amount(time):manual))"+char(10)
    html=html+"  el('percent').textContent=res.value+'%'"+char(10)
    html=html+" }"+char(10)
    html=html+" function set(on){playing=on;last=performance.now();btn.textContent=on?'Pause':'Play'}"+char(10)
    html=html+" function loop(now){"+char(10)
    html=html+"  if(playing&&now-last>=40){"+char(10)
    html=html+"    time+=(now-last)*Number(rate.value)/1000"+char(10)
    html=html+"    if(time>=32)time%=(manual===null?32:6)"+char(10)
    html=html+"    last=now;render()"+char(10)
    html=html+"  }"+char(10)
    html=html+"  requestAnimationFrame(loop)"+char(10)
    html=html+" }"+char(10)
    html=html+" function fixed(value){"+char(10)
    html=html+"   manual=value===''?null:Number(value)/100"+char(10)
    html=html+"   preset.value=['','0','25','50','100','200'].includes(value)?value:'custom'"+char(10)
    html=html+"   render()"+char(10)
    html=html+" }"+char(10)
    html=html+" preset.add(new Option('Custom','custom',false,false));preset.lastChild.disabled=true"+char(10)
    html=html+" preset.onchange=()=>fixed(preset.value)"+char(10)
    html=html+" res.oninput=()=>fixed(res.value)"+char(10)
    html=html+" el('compare').onclick=()=>{set(false);time=43/24;fixed('100')}"+char(10)
    html=html+" el('auto').onclick=()=>{fixed('');set(true)}"+char(10)
    html=html+" slider.oninput=()=>{set(false);time=+slider.value;render()}"+char(10)
    html=html+" canvas.onclick=btn.onclick=()=>set(!playing)"+char(10)
    html=html+" el('reset').onclick=()=>{time=0;fixed('');set(true)}"+char(10)
    html=html+" document.onvisibilitychange=()=>{last=performance.now()}"+char(10)
    html=html+" set(playing);render();requestAnimationFrame(loop)"+char(10)
    html=html+"}"+char(10)
    html=html+"if(typeof document!=='undefined')browser()"+char(10)
    html=html+"</script></html>"+char(10)
    return(subinstr(html,"~",char(34)))
}
void five_show()
{
    real scalar f,i,j,out
    real matrix Y,M,E
    real rowvector ix
    string colvector rowsjs
    string rowvector v
    string scalar html
    v=tokens(st_local("controls"))
    rowsjs=J(144,1,"")
    for(f=0;f<144;f++){
        Y=J(5,cols(v),.)
        for(i=1;i<=5;i++) Y[i,.]=five_motion(f,i)
        // Intercept-only least squares separately at each frame.
        M=J(5,1,1)*mean(Y)
        E=Y-M
        assert(max(abs(colsum(E)))<1e-9)
        assert(max(abs(M+E-Y))<1e-9)
        ix=(5*f+1)..(5*f+5)
        for(j=1;j<=cols(v);j++){
            st_store(ix',v[j],Y[.,j])
            st_store(ix',"mu_"+v[j],M[.,j])
            st_store(ix',"e_"+v[j],E[.,j])
        }
        rowsjs[f+1]="["+invtokens(strtrim(strofreal((M[1,.],vec(E')'),"%14.8f")),",")+"]"
    }
    html=subinstr(five_stage(),"/*MODEL*/","["+invtokens(rowsjs',",")+"]")
    out=fopen(st_local("stage"),"w")
    fwrite(out,html)
    fclose(out)
}
five_show()
mata drop five_motion() five_show() five_stage()
end
label variable arm_r "Right upper arm angle from downward vertical (degrees)"
label variable timing "Step phase offset (degrees)"
label variable stride "Step amplitude multiplier"
label data "Simulated movement | five dancers | 144 frames"
sort frame dancer
foreach c of local controls {
    quietly by frame: egen double check = mean(`c')
    assert abs(check-mu_`c') < 1e-9
    assert abs(mu_`c'+e_`c'-`c') < 1e-9
    drop check
}
format arm_r mu_arm_r e_arm_r %8.2f
list frame dancer arm_r mu_arm_r e_arm_r if frame==43, noobs
copy "`stage'" "Ensemble.html", replace
if `savedata' save "ensemble.dta"
restore
display "Open Ensemble.html in your browser."
