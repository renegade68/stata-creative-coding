* Dancing with Residuals | run in this folder. Replaces Regression.html only.
version 16
* The browser renderer is included below. No input files or add-ons needed.
tempfile mwstage
* Change to 1 to draw the same scatterplot and fitted line in Stata.
local showplot 0
preserve
clear
quietly set obs 2695
* One simulated observation per particle. Restore the caller's RNG state.
local oldrng = c(rngstate)
set seed 20261225
generate double x = 10*runiform()
generate double y = 2.4 + .52*x + 2.3*(runiform()+runiform()-1)
set rngstate `oldrng'
generate double fitted = .
capture mata: mata drop mw_fit()
capture mata: mata drop mw_stage()
capture mata: mata drop mw_s()
capture mata: mata drop mw_window()
capture mata: mata drop mw_pose()
capture mata: mata drop mw_show()
mata:
real scalar mw_s(real scalar x) {
    x=max((0,min((1,x))))
    return(x*x*(3-2*x))
}
real scalar mw_window(real scalar t,real scalar a,real scalar b,real scalar r) {
    return(mw_s((t-a)/r)*mw_s((b-t)/r))
}
real rowvector mw_pose(real scalar t, real scalar j) {
    real scalar pi,step,u,q,p,spin,yaw,x,y,r,h,a,b,w,k,f,g,m,beat,ang,tip,lift,side,phase,lean,reach,finish,solo
    real scalar shuffle,turn,run,cross,fly,air,sink,enter,zoom,twist,walk,rock,stance,drop,hop,swivel,heel,slide,axis,wind,landing,glide,press
    real rowvector hip,ankle,toe,knee,shoulder,elbow,hand,neck,head,d,front,across,up,shoe
    real matrix bones
    pi=pi()
    solo=(j==0)
    zoom=solo*mw_window(t,2.5,19,2.1)
    r=1.91-.14*abs(j)+1.10*zoom
    // Four one-second glides and six half-second glides.
    step=max((0,min((10,t-5+max((0,t-9))))))
    u=step-floor(step)
    q=mw_s(u)
    m=solo*(1-mw_s((t-12)/.48))
    shuffle=solo*mw_window(t,12,15.2,.35)
    swivel=max((0,min((10,(t-12.25)*4))))
    rock=floor(swivel)+mw_s(swivel-floor(swivel))
    twist=cos(pi*rock)
    slide=24*r*cos(.49)
    x=540+solo*slide*(5-floor(step)-q+rock/2)
    enter=mw_s((t-17-.32*(2-abs(j)))/2.1)
    glide=(1-solo)*mw_window(t,17,20,.42)
    beat=2*pi*(t-20)
    phase=beat-j*.77*mw_window(t,24,31,1)
    run=mw_window(t,19.6,25.35,.5)
    cross=mw_window(t,24.8,30.45,.48)
    turn=t-30-.53*(j+2)
    spin=solo*mw_s((t-15)/1.13)+mw_s(turn/1.15)
    axis=solo*mw_window(t,14.72,16.36,.28)+mw_window(turn,-.22,1.42,.23)
    press=solo*mw_window(t,16.08,17.4,.29)
    finish=mw_s((t-35.53)/.52)
    fly=max((0,min((1,(t-34.67)/.83))))
    air=4*fly*(1-fly)
    sink=mw_window(t,34.04,34.67,.31)
    landing=mw_window(t,35.5,36,.23)
    g=mw_s((t-17)/1.1)*(1-mw_s((t-33.5)/.6))
    w=sin(phase)*g
    yaw=pi/2+(.49-pi/2)*m+2*pi*spin+.35*w*(1-axis)-.88*run+.24*shuffle*twist
    front=(cos(yaw),0,sin(yaw))
    across=(sin(yaw),0,-cos(yaw))
    up=(0,1,0)
    x=x+j*(181+12*sin(beat/4)*g)+sign(j)*(1-enter)*(480-abs(j)*181)
    x=x+r*axis*(9*(sin(yaw)-1)-10*cos(yaw))+cross*21*sin(phase)
    y=811-32*abs(j)+99*zoom+abs(j)*43*sin((t-20)*pi/6)*g
    h=87-6*sin(pi*u)^2*m-7*g*(1-axis)*sin(phase)^2+8*press-18*sink-16*landing-6*finish-7*shuffle*twist^2
    lean=m*(6+3*sin(pi*step))+run*9+sink*14
    neck=front*lean+up*(h+54)+across*(w*8+shuffle*twist*7)
    head=neck+up*14+front*(3+m*2)
    bones=(0,h,0)\neck\head\(head+front*10)\(head+up*16-across*3)\(head+up*12-across*19)
    for(k=-1;k<=1;k=k+2) {
        hip=k*across*9+up*h
        side=k*(-1)^floor(step)
        tip=10+side*24*(q-.5)
        lift=(side==1 ? 1 : 0)*sin(pi*u)^.48
        // Alternate heel and toe pivots. Opposite feet take the weight.
        heel=shuffle*max((0,-k*sin(pi*swivel)))
        hop=max((0,k*cos(phase)))
        stance=18-5*m+9*finish+8*air-9*axis+glide*11*sin(beat)+4*shuffle
        stance=stance-26*cross*hop^2
        walk=m*tip+(1-m)*(12+5*k*w)+run*k*24*sin(phase)+cross*k*11*cos(phase)
        walk=walk*(1-axis)+axis*10
        drop=run*40*hop^1.5+cross*18*hop^2+axis*(k==1)*34+glide*7*hop
        ang=.32+lift*1.03*m+shuffle*max((0,k*sin(pi*swivel)))*.78+press*1.02+axis*.78*(1-press)+run*hop*.49+air*.54
        shoe=front*cos(.82*twist*shuffle*k)+across*sin(.82*twist*shuffle*k)
        toe=across*(k*stance+9*shuffle*k*twist)+front*walk+up*drop
        ankle=toe-shoe*19*cos(ang)+up*19*sin(ang)
        toe=toe+up*10*heel
        d=ankle-hip
        f=sqrt(d*d')
        assert(f<=92)
        d=d/f
        d=front-(front*d')*d
        knee=(hip+ankle)/2+d*sqrt(46^2-(f/2)^2)/sqrt(d*d')
        shoulder=neck-up*6+across*k*19
        reach=.5+.5*sin(phase/2+k*.95)
        wind=m+run
        a=wind*(.32+.92*k*(m*sin(pi*step+.3)-run*cos(phase)))+(1-wind)*(.41+1.83*reach)
        b=wind*(1.14+.39*k*cos(pi*step))+(1-wind)*(.72+.64*cos(phase/2+k))
        a=a*(1-axis)+axis*.75
        b=b*(1-axis)+axis*2.54
        a=a*(1-press)+press*(k==1 ? 2.86 : .38)
        b=b*(1-press)+press*.28
        a=a*(1-air)+air*2.53
        b=b*(1-air)+air*.2
        a=a*(1-finish)+finish*(k==1 ? 2.42 : .63)
        b=b*(1-finish)+finish*(k==1 ? .06 : 1.48)
        d=front*wind+across*k*(1-wind)
        d=d/sqrt(d*d')
        elbow=shoulder+31*(d*sin(a)-up*cos(a))
        hand=elbow+29*(d*sin(a+b)-up*cos(a+b))
        bones=bones\hip\knee\ankle\toe\shoulder\elbow\hand
    }
    bones[.,2]=bones[.,2]:+air*56
    return((round((x,y,r*100),.1),round(vec(bones')',.1)))
}
string scalar mw_fit() {
    real matrix X,D
    real colvector y,b,e
    real scalar r2,i
    string colvector points
    X=(J(st_nobs(),1,1),st_data(.,"x"))
    y=st_data(.,"y")
    b=qrsolve(X,y)
    e=y-X*b
    r2=1-quadcross(e,e)/quadcross(y:-mean(y),y:-mean(y))
    st_store(.,"fitted",X*b)
    D=(X[.,2],y,X*b)
    points=J(rows(D),1,"")
    for(i=1;i<=rows(D);i++) {
        points[i]="["+invtokens(strtrim(strofreal(D[i,.],"%15.10f")),",")+"]"
    }
    return("[["+invtokens(strtrim(strofreal((b',r2),"%15.10f")),",")+"],["+invtokens(points',",")+"]]")
}
string scalar mw_stage() {
    string scalar html
    html=""
    html=html+"<!doctype html><html lang=~en~><meta charset=~utf-8~><meta name=~viewport~ content=~width=device-width, initial-scale=1~>"+char(10)
    html=html+"<title>Dancing with Residuals · Stata and Mata</title>"+char(10)
    html=html+"<style>*{box-sizing:border-box}body{margin:0;background:#050819;color:#ffe8b1;text-align:center;font:14px system-ui}canvas{width:min(100vw,calc(100svh - 148px));display:block;margin:auto;cursor:pointer}nav{display:flex;gap:16px;align-items:center;justify-content:center;height:46px}button,select{color:inherit;border:1px solid #64546c;border-radius:22px;background:#0c1131;font:inherit;padding:7px 14px}input{width:min(39vw,330px);accent-color:#ffc470}button,select{cursor:pointer}output{font-variant-numeric:tabular-nums;color:#9fdae1}@media(max-width:530px){nav{gap:7px;font-size:12px}button,select{padding:7px 9px}input{width:29vw}}</style>"+char(10)
    html=html+"<canvas width=~1080~ height=~1080~ aria-label=~A dancer becomes a scatterplot. Points move to the fitted line, glide along it, then reassemble.~></canvas>"+char(10)
    html=html+"<nav><button id=~play~>Pause</button><input aria-label=~Seconds~ type=~range~ min=~0~ max=~47.99~ step=~.001~ value=~0~><output id=~clock~>0:00</output><button id=~reset~>Replay</button></nav>"+char(10)
    html=html+"<nav aria-label=~Practice controls~><select id=~jump~ aria-label=~Jump to a move~>"+char(10)
    html=html+"<option value=~~>Jump to a scene</option>"+char(10)
    html=html+"<option value=~0~>Moonwalk</option><option value=~7~>Shuffle</option>"+char(10)
    html=html+"<option value=~11.5~>Scatterplot</option><option value=~14.2~>Fit the line</option>"+char(10)
    html=html+"<option value=~16.5~>Shrink residuals</option><option value=~19~>Glide</option>"+char(10)
    html=html+"<option value=~22.5~>Reassemble</option><option value=~28~>Group dance</option>"+char(10)
    html=html+"<option value=~42~>Finale</option></select>"+char(10)
    html=html+"<select aria-label=~Playback speed~ id=~rate~><option value=~1~>1× speed</option><option value=~.5~>0.5× speed</option><option value=~.25~>0.25× speed</option></select></nav>"+char(10)
    html=html+"<nav><label for=~res~>Residual size</label><input type=~range~ min=~0~ max=~100~ id=~res~ value=~100~><output id=~pct~>100%</output></nav>"+char(10)
    html=html+"<script>"+char(10)
    html=html+"const poses=/*POSES*/"+char(10)
    html=html+"const [fit,sample]=/*DATA*/"+char(10)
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
    html=html+"if(sample.length!==cloud.length)throw Error('One observation per particle is required')"+char(10)
    html=html+"const residualAt=s=>1-smooth((s-16.5)/2.5)+smooth((s-21)/1.35)"+char(10)
    html=html+"function draw(s,dot,text,manual=null){"+char(10)
    html=html+" const t=s<11.5?s+5:s<24.5?16.5:s-8"+char(10)
    html=html+" const graph=smooth((s-11.5)/2)*(1-smooth((s-22.5)/2))"+char(10)
    html=html+" const line=smooth((s-14.2)/1.5)*(1-smooth((s-22.5)/1.2))"+char(10)
    html=html+" const keep=manual===null?residualAt(s):manual"+char(10)
    html=html+" const envelope=smooth((s-19)/.5)*(1-smooth((s-20.5)/.5))"+char(10)
    html=html+" const stage=1-graph*.96"+char(10)
    html=html+" const X=x=>160+76*x,Y=y=>833-56*y"+char(10)
    html=html+" const originalDot=dot"+char(10)
    html=html+" dot=(x,y,r,c,a)=>{if(stage>.06)originalDot(x,y,r,c,a*stage)}"+char(10)
    html=html+""+char(10)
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
    html=html+"  let x=540+s*452"+char(10)
    html=html+"  for(let i=0;i<970;i++){"+char(10)
    html=html+"   let u=i/970,b=u*47+t*.32,l=sky[i][2],r=u*117*(.62+.38*l)"+char(10)
    html=html+"   dot(x+cos(b)*r,307+421*u+sin(b)*r*.16,.82+l*1.16,i%9?6:2,(.13+.26*l)*(.75+.25*sin(b)))"+char(10)
    html=html+"   if(i%6===0)dot(x+cos(b)*117*u,307+421*u+sin(b)*u*20,2.6,1,.8)"+char(10)
    html=html+"  }"+char(10)
    html=html+"  star(x,302,19+3*cos(t*4),.95)"+char(10)
    html=html+" }"+char(10)
    html=html+" for(let i=-16;i<=16;i++)for(let j=0;j<120;j++){"+char(10)
    html=html+"  let u=j/120;dot(540+i*42*(1+u*1.2),700+u*380,.95,4,.17)"+char(10)
    html=html+" }"+char(10)
    html=html+" for(let i=0;i<12;i++)for(let j=0;j<540;j++)dot(2*j,700+10*i+1.95*i*i,1,4,.13)"+char(10)
    html=html+" dot=originalDot"+char(10)
    html=html+" const end=smooth((t-36.9)/1.7),fade=1-smooth((t-39.2)/.8)"+char(10)
    html=html+" text('D A N C I N G   W I T H   R E S I D U A L S',540,156,32,0,(1-end)*fade)"+char(10)
    html=html+" text('M A T A    ·    C H R I S T M A S    2 0 2 6',540,199,17,3,(1-end)*fade*(1-smooth(graph*3)))"+char(10)
    html=html+" if(graph>0){"+char(10)
    html=html+"   const g=graph"+char(10)
    html=html+"   text('2,695 simulated observations',540,214,25,3,smooth((g-.36)/.64))"+char(10)
    html=html+"   for(let k=0;k<=10;k+=2){"+char(10)
    html=html+"     for(let i=0;i<=380;i++)dot(160+i*2,Y(k),.89,4,g*(k?.21:.78))"+char(10)
    html=html+"     for(let i=0;i<=280;i++)dot(X(k),833-i*2,.89,4,g*(k?.21:.78))"+char(10)
    html=html+"     text(String(k),X(k),870,22,7,g*.88)"+char(10)
    html=html+"     text(String(k),123,Y(k)+7,22,7,g*.88)"+char(10)
    html=html+"   }"+char(10)
    html=html+"   text('x',965,844,29,0,g);text('y',159,248,29,0,g)"+char(10)
    html=html+"   if(line>0){"+char(10)
    html=html+"     for(let i=0;i<760*line;i++){"+char(10)
    html=html+"      const q=i/76"+char(10)
    html=html+"      dot(X(q),Y(fit[0]+q*fit[1]),1.55,0,line*(.07+.29*keep))"+char(10)
    html=html+"     }"+char(10)
    html=html+"     text('Original fit     y = '+fit[0].toFixed(3)+' + '+fit[1].toFixed(3)+' x     ·     R² = '+fit[2].toFixed(3),540,943,27,0,g*line)"+char(10)
    html=html+"   }"+char(10)
    html=html+"   const currentR2=fit[2]/(fit[2]+keep*keep*(1-fit[2]))"+char(10)
    html=html+"   const caption=manual!==null?'Residual size   '+Math.round(100*keep)+'%     ·     Current R² = '+currentR2.toFixed(3):s<14.2?'One point per observation':s<16.5?'Above the line   /   Below the line':s<19?'Residuals shrink vertically':s<21?'A glide along the fitted line':s<22.5?'Back to the original observations':'Back to the dance'"+char(10)
    html=html+"   if(manual===null&&s>=14.2&&s<16.5){"+char(10)
    html=html+"     text('Positive residuals',370,1002,26,3,g)"+char(10)
    html=html+"     text('Negative residuals',710,1002,26,5,g)"+char(10)
    html=html+"   }else text(caption,540,1002,26,3,g)"+char(10)
    html=html+" }"+char(10)
    html=html+" const frame=max(60,min(912,floor(t*24)))"+char(10)
    html=html+" const pose=(i,j)=>poses[i<408?i-60:348+(i-408)*5+j+2]"+char(10)
    html=html+" const foot=(b,k)=>[b[0]+b[2]*b[k]/100,b[1]-b[2]*b[k+1]/100]"+char(10)
    html=html+" for(let j=-2;j<=2;j++){"+char(10)
    html=html+"  if(j&&frame<408)continue"+char(10)
    html=html+"  const B=pose(frame,j),scale=B[2]*.01"+char(10)
    html=html+"  const col=[9,3,1,6,5][j+2],rise=j?(t-17-.22*(2-abs(j)))/.61:(t-2.5)/2.4"+char(10)
    html=html+"  if(j&&rise<0)continue"+char(10)
    html=html+"  const power=(1-graph)*smooth(rise)*(1-smooth((t-36.6)/.7))"+char(10)
    html=html+"  const altitude=max(0,min(B[31],B[52]))"+char(10)
    html=html+"  for(let k of [30,51]){"+char(10)
    html=html+"   let [x,y]=foot(B,k)"+char(10)
    html=html+"   for(let z=0;z<100;z++){"+char(10)
    html=html+"    const l=T*z/100"+char(10)
    html=html+"    dot(x+cos(l)*scale*(8+altitude*.14),B[1]+2+sin(l)*4,1.3,col,power*.08/(1+altitude*.06))"+char(10)
    html=html+"   }"+char(10)
    html=html+"   for(let i=1;i<=6&&frame-i>=(j?408:60);i++){"+char(10)
    html=html+"    const [a,b]=foot(pose(frame-i,j),k),len=Math.hypot(x-a,y-b)"+char(10)
    html=html+"    const light=power*(1-i/7)*min(1,len/11)"+char(10)
    html=html+"    for(let q=0;q<len;q+=1.65){"+char(10)
    html=html+"     const u=q/len"+char(10)
    html=html+"     dot(x+(a-x)*u,y+(b-y)*u,2.2,1,light*.57)"+char(10)
    html=html+"     dot(x+(a-x)*u,y+(b-y)*u+4,1.3,0,light*.32)"+char(10)
    html=html+"    }"+char(10)
    html=html+"    x=a;y=b"+char(10)
    html=html+"   }"+char(10)
    html=html+"   // Emit sparks from a newly planted shoe. Sample past poses for seeking."+char(10)
    html=html+"   for(let i=0;i<10&&frame-i-1>=(j?408:60);i++){"+char(10)
    html=html+"    const b=pose(frame-i,j),p=pose(frame-i-1,j)"+char(10)
    html=html+"    const hit=frame-i===852"+char(10)
    html=html+"    if(!hit&&!(b[k+1]<.4&&p[k+1]>=.4)&&!(frame-i>=144&&frame-i<=288&&(frame-i)%(frame-i<=216?24:12)===0))continue"+char(10)
    html=html+"    const [sx,sy]=foot(b,k),age=i/10"+char(10)
    html=html+"    for(let z=0;z<(hit?44:13);z++){"+char(10)
    html=html+"     let [v,w,h]=sky[z+k]"+char(10)
    html=html+"     dot(sx+(v-.5)*age*(hit?275:140),sy-age*(1-age)*(60+180*h)*(hit?1.65:1),1.1+w*1.4,z%2, power*(1-age))"+char(10)
    html=html+"    }"+char(10)
    html=html+"   }"+char(10)
    html=html+"  }"+char(10)
    html=html+"  if(t>=35.5&&t<36.7)for(let z=0;z<230;z++){"+char(10)
    html=html+"   const q=(t-35.5)/1.2,l=z*T/230"+char(10)
    html=html+"   dot(B[0]+cos(l)*(30+156*q),B[1]+sin(l)*(6+39*q),1.55,col,.42*(1-q))"+char(10)
    html=html+"  }"+char(10)
    html=html+"  let n=0"+char(10)
    html=html+"  for(let [a,b,u,dx,dy,c,v,w,h] of cloud){"+char(10)
    html=html+"   n++;a=3+3*a;b=3+3*b"+char(10)
    html=html+"   const mix=smooth((rise-.27*v)/.73),burst=smooth((t-36.7-.65*w)/1.35)"+char(10)
    html=html+"   let x=B[0]+scale*(B[a]*(1-u)+B[b]*u+dx),y=B[1]-scale*(B[a+1]*(1-u)+B[b+1]*u+dy)"+char(10)
    html=html+"   let z=B[a+2]*(1-u)+B[b+2]*u"+char(10)
    html=html+"   const ox=j?540+Math.sign(j)*(480+w*120):178+724*w,oy=j?840+100*v:360+350*v+-154*(w-.5)"+char(10)
    html=html+"   x+=(1-mix)*(ox-x+22*sin(T*h+t))+burst*490*cos(T*h)*w"+char(10)
    html=html+"   y+=(1-mix)*(oy-y+18*cos(T*v+t))-burst*(200+530*v)"+char(10)
    html=html+"   let alpha=(c===2?.37:c===0?.49:.73)*(j?smooth(rise*4):1)*(.26+.55*h)*(.76+.24*Math.tanh(z/14))*(1-burst)"+char(10)
    html=html+"   if(b===30||b===51)alpha*=1.54"+char(10)
    html=html+"   let color=c===10?(v>.86?7:col):c"+char(10)
    html=html+"   alpha*=1+.35*smooth((scale-2)/1.2)"+char(10)
    html=html+"   let r=(.87+w*.92)*(.91+.145*scale)"+char(10)
    html=html+"   if(graph>0){"+char(10)
    html=html+"     const [xx,yy,pred]=sample[n-1],e=yy-pred"+char(10)
    html=html+"     const shift=1.8*envelope*sin(PI*xx/10)*sin(T*(s-19)+T*v)"+char(10)
    html=html+"     const tx=X(xx+shift),ty=Y(pred+fit[1]*shift+e*keep)"+char(10)
    html=html+"     const m=smooth((s-11.5-.54*w)/1.46)*(1-smooth((s-22.5-.5*h)/1.5))"+char(10)
    html=html+"     x+=(tx-x)*m+sin(PI*m)*80*sin(T*v)"+char(10)
    html=html+"     y+=(ty-y)*m-95*sin(PI*m)*(1.3-h)"+char(10)
    html=html+"     const sign=e>=0?3:5"+char(10)
    html=html+"     if(m>.5)color=sign"+char(10)
    html=html+"     alpha=alpha*(1-m)+m*(.024+.66*keep)"+char(10)
    html=html+"     r+=(1.1+.93*keep-r)*m"+char(10)
    html=html+"     if(n%103===0&&keep<.3){"+char(10)
    html=html+"       const light=1-keep/.3"+char(10)
    html=html+"       dot(tx,ty,4,sign,light*.92)"+char(10)
    html=html+"       dot(tx,ty,2,7,light)"+char(10)
    html=html+"       if(n%412===0)star(tx,ty,10,light*.85)"+char(10)
    html=html+"     }"+char(10)
    html=html+"     if(n%97===0&&abs(e)>.8&&line>.98&&keep>0){"+char(10)
    html=html+"       for(let q=0;q<abs(e)*56*keep;q+=3)dot(tx,Y(pred)-Math.sign(e)*q,1.12,sign,.7*graph)"+char(10)
    html=html+"       dot(tx,Y(pred),2,0,.8*graph)"+char(10)
    html=html+"       dot(tx,ty,3.8,sign,.81*graph)"+char(10)
    html=html+"     }"+char(10)
    html=html+"   }"+char(10)
    html=html+"   dot(x,y,r,color,alpha)"+char(10)
    html=html+"   if(n%3===1&&mix>.95&&y<=B[1]+6)dot(x+3*sin(y*.26+t*6),B[1]+(B[1]-y)*.59,r*1.24,color,alpha*stage*.55/(1+altitude*.06)*smooth(1-(B[1]-y)/290))"+char(10)
    html=html+"   if(graph===0&&n%157===0&&mix>.8)star(x,y,7,alpha*(.5+.45*cos(t*9+n)))"+char(10)
    html=html+"  }"+char(10)
    html=html+" }"+char(10)
    html=html+" text('Merry Christmas',540,513,115,0,end*fade)"+char(10)
    html=html+" text('F R O M   K O R E A   T O   S T A T A L I S T',540,598,21,3,end*fade)"+char(10)
    html=html+"}"+char(10)
    html=html+"function browser(){"+char(10)
    html=html+" const canvas=document.querySelector('canvas'),c=canvas.getContext('2d'),slider=document.querySelector('input'),btn=document.querySelector('#play')"+char(10)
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
    html=html+" const rate=document.querySelector(~#rate~),jump=document.querySelector(~#jump~),clock=document.querySelector(~#clock~)"+char(10)
    html=html+" const res=document.querySelector(~#res~),pct=document.querySelector(~#pct~)"+char(10)
    html=html+" let manual=null,time=0,last=performance.now(),playing=!matchMedia('(prefers-reduced-motion: reduce)').matches"+char(10)
    html=html+" function render(){"+char(10)
    html=html+"  c.globalAlpha=1;c.globalCompositeOperation='source-over';c.fillStyle=bg;c.fillRect(0,0,1080,1080)"+char(10)
    html=html+"  c.globalCompositeOperation='lighter';draw(time,dot,text,manual);res.value=Math.round(100*(manual===null?residualAt(time):manual));pct.textContent=res.value+~%~;slider.value=time;clock.textContent=~0:~+String(floor(time)).padStart(2,~0~)+~ / 0:48~"+char(10)
    html=html+" }"+char(10)
    html=html+" function loop(now){if(playing&&now-last>=40){time=(time+(now-last)*Number(rate.value)/1000)%48;last=now;render()}requestAnimationFrame(loop)}"+char(10)
    html=html+" function set(on){if(on&&manual!==null){let lo=16.5,hi=19;for(let i=0;i<26;i++){const mid=(lo+hi)/2;if(residualAt(mid)>manual)lo=mid;else hi=mid}time=(lo+hi)/2;manual=null}playing=on;last=performance.now();btn.textContent=on?'Pause':'Play'}"+char(10)
    html=html+" jump.onchange=()=>{if(jump.value!==~~){manual=null;time=Number(jump.value);jump.value=~~;set(true);render()}}"+char(10)
    html=html+" res.oninput=()=>{set(false);manual=+res.value/100;time=16.5;render()}"+char(10)
    html=html+" slider.oninput=()=>{manual=null;set(false);time=+slider.value;render()}"+char(10)
    html=html+" canvas.onclick=btn.onclick=()=>set(!playing)"+char(10)
    html=html+" document.querySelector('#reset').onclick=()=>{manual=null;time=0;set(true);render()}"+char(10)
    html=html+" document.onvisibilitychange=()=>{last=performance.now()}"+char(10)
    html=html+" if(!playing)time=16"+char(10)
    html=html+" set(playing);render();requestAnimationFrame(loop)"+char(10)
    html=html+"}"+char(10)
    html=html+"if(typeof document!=='undefined')browser()"+char(10)
    html=html+"</script></html>"+char(10)
    return(subinstr(html,"~",char(34)))
}
void mw_show() {
    real scalar i,j,f
    string scalar tpl,rows,sep
    tpl=mw_stage()
    assert(strpos(tpl,"/*POSES*/")>0)
    tpl=subinstr(tpl,"/*DATA*/",mw_fit())
    rows=""
    for(i=0;i<960;i++) {
        sep=""
        for(j=-2;j<=2;j++) {
            if((i<408 & j!=0) | i<60 | i>912) continue
            rows=rows+sep+"["+invtokens(strtrim(strofreal(mw_pose(i/24,j),"%9.1f")),",")+"]"
            sep=","
        }
        if(sep!="") rows=rows+","
    }
    f=fopen(st_local("mwstage"),"w")
    fwrite(f,subinstr(tpl,"/*POSES*/","["+substr(rows,1,strlen(rows)-1)+"]"))
    fclose(f)
}
mw_show()
mata drop mw_fit() mw_show() mw_pose() mw_s() mw_stage() mw_window()
end
quietly regress y x
assert abs(fitted-(_b[_cons]+_b[x]*x)) < 1e-9
display "Mata and regress agree. N = " e(N) ", intercept = " _b[_cons] ", slope = " _b[x] ", R-squared = " e(r2)
if `showplot' {
    twoway (scatter y x, msize(tiny)) (lfit y x), legend(off) title("Dancing with Residuals")
}
restore
copy "`mwstage'" "Regression.html", replace
display "Open Regression.html in your browser."
