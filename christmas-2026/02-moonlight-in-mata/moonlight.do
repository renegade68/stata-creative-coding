* Moonlight in Mata. A Christmas postcard about numerical error.
* Run the entire file in a writable folder. No data, packages or shell needed.
* Set zoom to 1 for a smaller file. Delay is in hundredths of a second.
version 16
local output "Moonlight_Mata.gif"
local frames 120
local zoom 2
local delay 8
* Keep existing GIFs. Choose the first free filename on repeat runs.
local number 1
capture confirm new file "`output'"
while _rc & `number'<100 {
    local ++number
    local output "Moonlight_Mata_`number'.gif"
    capture confirm new file "`output'"
}
confirm new file "`output'"

* Reset only the functions defined by this do-file.
foreach fn in xmas_pet xmas_limb xmas_poly xmas_panel xmas_type xmas_test ///
    xmas_draw xmas_lzw xmas_block xmas_bytes xmas_le ///
    xmas_frame xmas_init xmas_word xmas_tree xmas_gift ///
    xmas_land xmas_house xmas_pine xmas_spark xmas_line ///
    xmas_disk xmas_box xmas_r xmas_scene {
    capture mata: mata drop `fn'()
}

mata:

struct xmas_scene {
    real matrix img, rgb, lights, flakes, stars
    real scalar seed
}

real scalar xmas_r(struct xmas_scene scalar s)
{
    s.seed=mod(16807*s.seed,2147483647)
    return(s.seed/2147483647)
}

void xmas_box(struct xmas_scene scalar s, x,y,w,h,c)
{
    real scalar l,r,t,b
    l=max((1,round(x)+1)); r=min((cols(s.img),round(x+w)))
    t=max((1,round(y)+1)); b=min((rows(s.img),round(y+h)))
    if (r>=l & b>=t) s.img[|t,l \ b,r|]=J(b-t+1,r-l+1,c)
}

void xmas_disk(struct xmas_scene scalar s, x,y,r,c)
{
    real scalar j,u
    for (j=-floor(r);j<=r;j++) {
        u=floor(sqrt(r*r-j*j))
        xmas_box(s,x-u,y+j,2*u+1,1,c)
    }
}

void xmas_line(struct xmas_scene scalar s, x,y,u,v,c)
{
    real scalar n,i
    n=max((1,abs(round(u-x)),abs(round(v-y))))
    for (i=0;i<=n;i++) xmas_box(s,x+(u-x)*i/n,y+(v-y)*i/n,1,1,c)
}

void xmas_spark(struct xmas_scene scalar s,x,y,r,c)
{
    xmas_box(s,x-r,y,2*r+1,1,c)
    xmas_box(s,x,y-r,1,2*r+1,c)
    if (r>=4) xmas_disk(s,x,y,1.5,c)
}

void xmas_pine(struct xmas_scene scalar s,x,y,h,c,d)
{
    real scalar i,w,j
    xmas_box(s,x-1,y-h,2,h,c)
    for (i=1;i<h*.95;i++) {
        w=(.08+.14*i/h)*i*(.63+.37*mod(i,h*.14)/(h*.14))
        w=w*(.76+.44*xmas_r(s))
        j=(i<.7*h & mod(i,h*.14)<2 ? d : c)
        xmas_box(s,x-w,y-h+i,2*w+1,1,j)
    }
}

void xmas_house(struct xmas_scene scalar s,x,y)
{
    real scalar j,i
    xmas_box(s,x+8,y-41,6,15,11)
    xmas_box(s,x+7,y-42,8,3,16)
    xmas_box(s,x-20,y-20,56,23,12)
    xmas_box(s,x-20,y-20,32,23,40)
    for (j=0;j<21;j++) {
        xmas_box(s,x-4-j,y-40+j,2*j+1,1,40)
        xmas_box(s,x-4+j,y-40+j,25,1,15)
        xmas_box(s,x-4-j,y-41+j,2,3,17)
    }
    xmas_box(s,x+12,y-21,29,3,17)
    for (i=0;i<=3;i++) {
        j=x-16+i*14
        xmas_box(s,j,y-15,9,11,11)
        xmas_box(s,j+1,y-14,7,9,33)
        xmas_box(s,j+1,y-13,6,7,34)
        xmas_box(s,j+4,y-14,1,9,40)
        xmas_box(s,j+1,y-10,7,1,40)
    }
    xmas_box(s,x-6,y-27,4,5,34)
}

void xmas_land(struct xmas_scene scalar s)
{
    real scalar x,y,i,h
    for (x=0;x<480;x++) {
        h=215+20*sin(x*.032)+7*cos(x*.07)+3*sin(x*.17)+3*xmas_r(s)
        xmas_box(s,x,h,1,100,13)
        xmas_box(s,x,h,1,3+6*(1+sin(x*.22)),15)
    }
    for (i=0;i<210;i++) {
        x=i*2.4
        xmas_pine(s,x,273+10*sin(x/35),18+42*xmas_r(s),14,15)
    }
    for (x=0;x<480;x++) {
        y=262+9*sin(x/48)
        xmas_box(s,x,y,1,110,16)
        xmas_box(s,x,y+3,1,45,15)
    }
    for (i=0;i<52;i++) {
        x=i*9.6
        xmas_pine(s,x,285+5*cos(x/30),32+62*xmas_r(s),12,14)
    }
    xmas_house(s,393,278)
    for (x=0;x<480;x++) {
        y=286+10*sin((x+55)/46)
        xmas_box(s,x,y,1,100,16)
        xmas_box(s,x,y+3,1,70,15)
        xmas_box(s,x,y+11+6*sin(x/30),1,38,14)
    }
    for (i=0;i<14;i++) {
        x=(i<8 ? 12*i : 426+11*(i-8))
        xmas_pine(s,x,307+10*xmas_r(s),60+100*xmas_r(s),11,13)
    }
    for (x=0;x<480;x++) {
        y=307+10*sin((x-100)/74)+6*cos(x/41)
        xmas_box(s,x,y,1,90,15)
        xmas_box(s,x,y+4,1,75,14)
        y=337+10*sin((x-120)/65)
        xmas_box(s,x,y,1,120,13)
        xmas_box(s,x,y+4,1,120,12)
        xmas_box(s,x,y+10,1,120,10)
    }
    for (i=0;i<9;i++) {
        x=(i<5 ? i*15-4 : 480-13*(i-5))
        xmas_pine(s,x,356+16*xmas_r(s),85+75*xmas_r(s),10,12)
    }
    for (i=0;i<90;i++) {
        x=140+200*xmas_r(s)
        y=323+7*xmas_r(s)
        xmas_box(s,x,y,8+10*xmas_r(s),1,12)
    }
}

void xmas_gift(struct xmas_scene scalar s,x,y,w,h,c,d)
{
    real scalar m,i
    m=round(x+w*.48)
    xmas_box(s,x-1,y-h-1,w+2,h+2,10)
    xmas_box(s,x,y-h,w,h,c)
    xmas_box(s,x+w*.7,y-h,.3*w,h,d)
    xmas_box(s,x,y-h+5,w,2,d)
    xmas_box(s,x-1,y-h,w+2,5,c)
    xmas_box(s,m-2,y-h,4,h,33)
    xmas_box(s,m-1,y-h,2,h,34)
    xmas_box(s,x-1,y-h,w+2,1,35)
    for (i=-1;i<=1;i=i+2) {
        xmas_line(s,m,y-h,m+i*5,y-h-5,34)
        xmas_box(s,m+i*6-1,y-h-5,3,4,33)
        xmas_line(s,m+i*6,y-h-2,m,y-h,34)
    }
}

void xmas_tree(struct xmas_scene scalar s)
{
    real scalar i,x,y,w,l,h,j,k,d,t,q,u,v,r,c
    xmas_box(s,230,252,20,74,40)
    for (l=8;l>=0;l--) {
        h=51+24*l
        w=21+11.4*l
        for (j=0;j<53;j++) {
            r=w*(j+8)/61
            xmas_box(s,240-r,h+j,2*r+1,1,18)
        }
        for (j=0;j<23;j++) {
            t=(j-11)/11
            x=240+t*w
            y=h+51+11*(1-t*t)+5*sin(j*1.91)
            for (i=0;i<15;i++) {
                q=i/14
                u=240+t*w*(.53+.47*q)
                v=y-31*(1-q)
                xmas_disk(s,u,v,(1-q)*8+1.4,18)
            }
        }
        for (k=0;k<3;k++) {
            for (j=0;j<=2*l+7;j++) {
                t=2*j/(2*l+7)-1
                x=240+t*w*(1-.16*k)
                y=h+49+11*(1-t*t)-11*k+4*sin(2.37*j+l)
                for (i=0;i<24;i++) {
                    q=i/23
                    u=x-(1-q)*t*w*.42
                    v=y-(1-q)*(22+7*abs(t))+3*sin(q*pi())
                    r=(1-q)*6+1
                    c=19+k+(t<0)+floor(2*xmas_r(s))
                    xmas_box(s,u-r,v,2*r+1,2,c)
                    if (i>4 & mod(i,2)==0) {
                        d=(xmas_r(s)>.5 ? 1 : -1)
                        xmas_line(s,u,v,u+d*(r+1),v+4,c+1)
                    }
                    if (i>10 & i<22 & k==1 & mod(j+l,3)!=1) {
                        xmas_box(s,u-r*.6,v-2,2+r,2,(i<16 ? 25 : 26))
                    }
                }
            }
        }
    }
    for (i=0;i<30;i++) {
        y=52+i
        xmas_box(s,240-i*.43,y,1+.86*i,1,22)
    }
    s.lights=J(0,3,.)
    for (l=0;l<7;l++) {
        w=16+l*13.7
        for (i=-floor(w);i<=floor(w);i++) {
            t=i/w
            x=240+i
            y=87+33*l+14*(1-t*t)+(-1)^l*8*t+3*sin(t*4)
            xmas_box(s,x,y,1,2,31)
            xmas_box(s,x,y,1,1,33)
            if (mod(i+floor(w),11)==0) s.lights=s.lights \ (x,round(y),xmas_r(s))
        }
    }
    for (l=0;l<=6;l++) {
        for (i=0;i<l+2;i++) {
            t=2*(i+.45+.17*xmas_r(s))/(l+2)-1
            x=round(240+(23+l*13.6)*t)
            y=round(103+33*l+14*(1-t*t)+(-1)^l*8*t+3*sin(t*4))
            if (y>308) continue
            c=(mod(i+l,3)==1 ? 32 : 28)
            xmas_box(s,x-1,y-6,3,3,34)
            xmas_disk(s,x,y,5,18)
            xmas_disk(s,x,y,4.5,c)
            xmas_disk(s,x-1,y-1,3.3,c+1)
            xmas_box(s,x-2,y-3,2,2,35)
        }
    }
    xmas_gift(s,154,325,31,29,29,28)
    xmas_gift(s,181,333,41,23,23,20)
    xmas_gift(s,142,333,21,18,32,31)
    xmas_gift(s,270,327,26,32,23,20)
    xmas_gift(s,291,331,39,23,29,28)
    xmas_gift(s,260,334,20,15,32,31)
}

void xmas_word(struct xmas_scene scalar s, string scalar txt, y,z,g,c)
{
    real matrix font
    real scalar i,j,k,p,x
    string scalar abc
    abc="MERY CHISTAL"
    font=(17,27,21,21,17,17,17 \ 31,16,16,30,16,16,31 \ 
        30,17,17,30,20,18,17 \ 17,17,10,4,4,4,4 \ 
        0,0,0,0,0,0,0 \ 15,16,16,16,16,16,15 \
        17,17,17,31,17,17,17 \ 31,4,4,4,4,4,31 \
        15,16,16,14,1,1,30 \ 31,4,4,4,4,4,4 \
        14,17,17,31,17,17,17 \ 16,16,16,16,16,16,31)
    x=round((480-strlen(txt)*(5*z+g)+g)/2)
    for (i=1;i<=strlen(txt);i++) {
        p=strpos(abc,substr(txt,i,1))
        for (j=1;j<=7;j++) for (k=0;k<5;k++) {
            if (mod(floor(font[p,j]/2^(4-k)),2)) {
                xmas_box(s,x+z*k,y+(j-1)*z,z,z,c)
            }
        }
        x=x+5*z+g
    }
}

void xmas_init(struct xmas_scene scalar s)
{
    real scalar i,j,x,y,r
    s.seed=251226
    s.img=J(517,480,0)
    s.rgb=(8,17,42 \ 10,24,53 \ 13,31,66 \ 16,40,79 \ 22,51,93 \
        31,64,109 \ 47,78,123 \ 73,94,138 \ 116,114,151 \ 183,143,164 \
        7,20,40 \ 11,33,55 \ 18,49,76 \ 36,73,103 \ 60,102,136 \ 
        109,154,186 \ 170,207,224 \ 227,246,251 \
        4,35,42 \ 4,52,52 \ 6,65,61 \ 9,79,69 \ 13,97,78 \ 20,119,92 \
        44,145,111 \ 91,172,156 \ 165,220,200 \ 212,245,225 \
        145,26,50 \ 227,50,57 \ 255,102,74 \ 147,81,35 \ 226,142,44 \
        255,189,64 \ 255,221,126 \ 255,248,204 \ 255,255,248 \
        120,90,47 \ 90,74,45 \ 64,67,44 \ 81,45,44 \
        218,224,205 \ 246,235,190 \
        232,148,62 \ 177,88,38 \ 109,50,29 \ 127,161,183 \ 56,80,113 \ 35,55,82 \ 255,152,110)
    for (i=0;i<448;i++) {
        r=min((9,i/26))
        xmas_box(s,0,i,480,1,floor(r))
        if (mod(r,1)>.84 & mod(i,2) & i<214) {
            for (j=mod(i,4);j<480;j=j+4) xmas_box(s,j,i,1,1,ceil(r))
        }
    }
    xmas_disk(s,383,71,32,4)
    xmas_disk(s,383,71,25,5)
    // Nearly full moon with a narrow shaded rim and soft lunar markings.
    xmas_disk(s,383,71,18.5,41)
    for (j=-18;j<=18;j++) {
        r=floor(sqrt(18.5^2-j^2))
        xmas_box(s,383-r,71+j,2*r+1-round(.09*r),1,35)
    }
    xmas_disk(s,376,65,4,42)
    xmas_disk(s,380,63,3,42)
    xmas_disk(s,374,70,2,42)
    xmas_disk(s,389,67,2.5,42)
    xmas_disk(s,391,76,3.5,42)
    xmas_disk(s,387,79,2,42)
    xmas_disk(s,378,81,1.5,42)
    s.stars=J(0,3,.)
    for (i=1;i<=145;i++) {
        x=round(478*xmas_r(s)); y=round(198*xmas_r(s))
        if ((x-383)^2+(y-71)^2<1300 | abs(x-240)<y*.44+14) continue
        if (mod(i,6)) xmas_box(s,x,y,1,1,15)
        else s.stars=s.stars \ (x,y,xmas_r(s))
    }
    xmas_land(s)
    xmas_tree(s)
    xmas_word(s,"MERRY CHRISTMAS",372,4,4,31)
    xmas_word(s,"MERRY CHRISTMAS",370,4,4,35)
    xmas_word(s,"STATALIST",414,2,8,16)
    for (i=-1;i<=1;i=i+2) {
        xmas_box(s,240+i*118-21,420,43,1,14)
        xmas_spark(s,240+i*91,420,3,33)
    }
    s.flakes=J(220,4,.)
    for (i=1;i<=220;i++) s.flakes[i,.]=(480*xmas_r(s),360*xmas_r(s),xmas_r(s),1+mod(i,2))
}

void xmas_frame(struct xmas_scene scalar s, t)
{
    real scalar i,x,y,p,r,j,a,b,u,v
    // Short comet crossing the western sky.
    if (t>.12 & t<.40) {
        p=(t-.12)/.28
        x=180-135*p
        y=23+72*p
        r=round(39*sin(p*pi()))
        for (j=r;j>=0;j--) {
            xmas_box(s,x+j,y-j*.53,1,1,(j<r*.28 ? 35 : (j<r*.64 ? 16 : 14)))
        }
        xmas_spark(s,x,y,round(3*sin(p*pi())),36)
    }
    for (i=1;i<=rows(s.stars);i++) {
        p=sin(2*pi()*(t+s.stars[i,3]))
        xmas_spark(s,s.stars[i,1],s.stars[i,2],1+round(1+p),(p>0 ? 35 : 16))
    }
    for (i=1;i<=rows(s.lights);i++) {
        x=s.lights[i,1]; y=s.lights[i,2]
        p=(1+cos(2*pi()*(s.lights[i,3]+2*t)))/2
        if (p>.61) xmas_disk(s,x,y,3+floor(2*p),37)
        xmas_disk(s,x,y,2.2,32+round(2*p))
        xmas_disk(s,x,y,1,34+round(2*p))
        if (p>.96) xmas_spark(s,x,y,3,35)
    }
    for (i=1;i<=rows(s.flakes);i++) {
        p=s.flakes[i,3]
        y=mod(s.flakes[i,2]+360*t*s.flakes[i,4],360)
        x=mod(480+s.flakes[i,1]+6*sin(2*pi()*(t+p)),480)
        if (y>341 & y<360 & p<.6) continue
        if (p>.965) xmas_spark(s,x,y,2,17)
        else xmas_box(s,x,y,1+(p>.56),1+(p>.56),(p>.5 ? 17 : 16))
    }
    p=(1+cos(4*pi()*t))/2
    for (i=0;i<8;i++) {
        a=i*pi()/4
        r=(mod(i,2) ? 15 : 23)+4*p
        xmas_line(s,240+sin(a)*13,45+cos(a)*13,240+sin(a)*r,45+cos(a)*r,33)
    }
    for (j=0;j<=2;j++) {
        for (i=0;i<=9;i++) {
            a=pi()*i/5; b=pi()*(i+1)/5
            r=(mod(i,2) ? 8 : 18)-j*2
            u=(mod(i,2) ? 18 : 8)-j*2
            for (v=0;v<=24;v++) {
                x=(sin(a)*r*(24-v)+sin(b)*u*v)/24
                y=(cos(a)*r*(24-v)+cos(b)*u*v)/24
                xmas_line(s,240,45,240+x,45-y,32+j)
            }
        }
    }
    xmas_spark(s,240,45,5+round(p*4),36)
}

string scalar xmas_le(n)
{
    return(char(mod(n,256))+char(floor(n/256)))
}

string scalar xmas_bytes(real rowvector a)
{
    real scalar j
    string scalar out
    out=""
    for (j=1;j<=cols(a);j++) out=out+char(a[j])
    return(out)
}

void xmas_block(fh,real rowvector data)
{
    real scalar i,b
    for (i=1;i<=cols(data);i=i+255) {
        b=min((255,cols(data)-i+1))
        fwrite(fh,char(b)+xmas_bytes(data[|i\i+b-1|]))
    }
}

void xmas_lzw(fh,real matrix a,z)
{
    real scalar i,j,h,u,v,m,w,n,bits,acc,code
    real matrix tab,seq
    real rowvector buf
    seq=vec((a#J(z,z,1))')
    tab=J(4096,64,0)
    n=66; w=7; bits=7; acc=64
    buf=J(1,65536,0); m=0
    u=seq[1]
    for (i=2;i<=rows(seq)+2;i++) {
        if (i<=rows(seq)) {
            v=seq[i]
            h=tab[u+1,v+1]
            if (h) {
                u=h
                continue
            }
            tab[u+1,v+1]=n
        }
        else v=65
        code=u
        for (j=1;j<=2;j++) {
            acc=acc+code*2^bits
            bits=bits+w
            while (bits>=8) {
                buf[++m]=mod(acc,256)
                acc=floor(acc/256)
                bits=bits-8
            }
            if (m>65000) {
                xmas_block(fh,buf[|1\m|])
                m=0
            }
            if (j==2) {
                tab=J(4096,64,0)
                w=7; n=66
                break
            }
            if (n==2^w & w<12) w++
            n++
            if (n<4096 | i==rows(seq)+2) break
            code=64
        }
        u=v
    }
    if (bits) buf[++m]=acc
    if (m) xmas_block(fh,buf[|1\m|])
    fwrite(fh,char(0))
}

// Solve X*A=A two ways. Measure the largest absolute departure from I.
// All entries of A are exactly representable. The two rows differ in scale.
// This is an illustration, not a universal error bound or solution strategy.
real rowvector xmas_test()
{
    real matrix A,P,Q
    real rowvector e
    A=(7e12,3e12 \ 2,4)
    P=A*luinv(A)
    Q=lusolve(A',A')'
    e=(max(abs(P-I(2))),max(abs(Q-I(2))))
    printf("A\n")
    A
    printf("A*luinv(A) minus I\n")
    P-I(2)
    printf("lusolve(A',A')' minus I\n")
    Q-I(2)
    assert(!hasmissing(e))
    printf("Maximum absolute errors: %12.6e and %12.6e\n",e[1],e[2])
    return(e)
}

// Tiny type for the live numerical readout.
void xmas_type(struct xmas_scene scalar s, string scalar txt,x0,y,c)
{
    real matrix f
    real scalar x,i,j,k,p
    string scalar abc
    abc="0123456789.-+e Aluinvso()*',MAXER"
    f=(14,17,19,21,25,17,14 \ 4,12,4,4,4,4,14 \ 14,17,1,2,4,8,31 \
       30,1,1,14,1,1,30 \ 2,6,10,18,31,2,2 \ 31,16,30,1,1,17,14 \
       6,8,16,30,17,17,14 \ 31,1,2,4,8,8,8 \ 14,17,17,14,17,17,14 \
       14,17,17,15,1,2,12 \ 0,0,0,0,0,6,6 \ 0,0,0,31,0,0,0 \
       0,4,4,31,4,4,0 \ 0,0,14,17,31,16,14 \ 0,0,0,0,0,0,0 \
       14,17,17,31,17,17,17 \ 12,4,4,4,4,4,14 \ 0,0,17,17,17,19,13 \
       4,0,12,4,4,4,14 \ 0,0,22,25,17,17,17 \ 0,0,17,17,17,10,4 \
       0,0,15,16,14,1,30 \ 0,0,14,17,17,17,14 \ 2,4,8,8,8,4,2 \
       8,4,2,2,2,4,8 \ 0,4,21,14,21,4,0 \ 6,6,4,0,0,0,0 \
       0,0,0,0,0,6,4 \ 17,27,21,21,17,17,17 \ 31,16,16,30,16,16,31 \
       17,17,10,4,10,17,17 \ 31,16,16,30,16,16,31 \ 30,17,17,30,20,18,17)
    x=x0
    for (i=1;i<=strlen(txt);i++) {
        p=strpos(abc,substr(txt,i,1))
        if (p) {
            for (j=1;j<=7;j++) for (k=0;k<5;k++) {
                if (mod(floor(f[p,j]/2^(4-k)),2)) xmas_box(s,x+2*k,y+2*j-2,2,2,c)
            }
        }
        x=x+12
    }
}

void xmas_panel(struct xmas_scene scalar s,mode,err)
{
    real scalar i,c,y
    string scalar txt,val
    xmas_box(s,0,448,480,69,10)
    xmas_box(s,22,448,436,1,13)
    for (i=1;i<=2;i++) {
        y=461+(i-1)*26
        c=(i==mode ? (err[i]>1e-8 ? 34 : 27) : 15)
        if (i==mode) {
            xmas_box(s,22,y-5,436,24,11)
            xmas_spark(s,37,y+7,5,c)
        }
        txt=(i==1 ? "A * luinv(A)" : "lusolve(A',A')'")
        val=(err[i]==0 ? "0" : strtrim(strofreal(err[i],"%9.2e")))
        xmas_type(s,txt,56,y,c)
        xmas_type(s,"MAX ERR",246,y,(i==mode ? 16 : 15))
        xmas_type(s,val,348,y,c)
    }
}

// A filled polygon in sprite coordinates.
void xmas_poly(struct xmas_scene scalar s,real matrix pts,c)
{
    real scalar i,j,y,a,b,v
    real rowvector hits
    for (y=min(pts[.,2]);y<max(pts[.,2]);y++) {
        hits=J(1,0,.)
        j=rows(pts)
        for (i=1;i<=rows(pts);i++) {
            a=pts[i,2]; b=pts[j,2]
            if ((a<=y & b>y) | (a>y & b<=y)) {
                v=pts[i,1]+(y-a)*(pts[j,1]-pts[i,1])/(b-a)
                hits=hits,round(v)
            }
            j=i
        }
        if (cols(hits)) {
            hits=sort(hits',1)'
            for (i=1;i<cols(hits);i=i+2) xmas_box(s,hits[i],y,hits[i+1]-hits[i]+1,1,c)
        }
    }
}

void xmas_limb(struct xmas_scene scalar p, x,y,u,v,r,c)
{
    real scalar i,q,n
    n=max((abs(u-x),abs(v-y),1))
    for (i=0;i<=n;i=i+1.5) {
        q=i/n
        xmas_disk(p,x+q*(u-x),y+q*(v-y),r,c)
    }
}

void xmas_pet(struct xmas_scene scalar s, t, err)
{
    struct xmas_scene scalar p
    real scalar i,j,x,y,w,dx,dir,phase,mode,fur,shade,tip,ear,run,hop
    real scalar a,xc,yc,foot,knee,bob,ang,turn,head,flap,q,tail,z
    real matrix tile,mask,edge,under
    // The costume is selected by the measured error, not by the time.
    phase=mod(2*t,1)
    mode=(t<.5 ? 2 : 1)
    dir=(mode==2 ? 1 : -1)
    w=(err[mode]>1e-8)
    xmas_panel(s,mode,err)
    fur=(w ? 46 : 43); shade=(w ? 47 : 44); tip=(w ? 17 : 35)
    ear=(w ? 48 : 45)
    q=min((1,max((0,(phase-.11)/.78))))
    run=min((1,8*q,8*(1-q)))
    xc=round(240-dir*164*cos(pi()*q))
    ang=2*pi()*5*q
    hop=run*max((0,sin(ang)))^2
    bob=round(-2*run*cos(2*ang)+sin(4*pi()*phase))
    yc=round(301-17*hop-bob)
    p.img=J(100,122,63)
    // Tail, with an arched white tip on the puppy.
    tail=round(5*sin(ang+phase*4*pi()))
    if (w) {
        xmas_poly(p,(47,40\35,39\20,46\5,45+tail\14,52+tail\10,54+tail\24,56\45,49),shade)
        xmas_poly(p,(42,40\31,41\18,47\7,46+tail\18,51+tail\30,49),fur)
        xmas_poly(p,(5,45+tail\12,46+tail\17,54+tail\10,54+tail\14,52+tail),16)
    }
    else {
        xmas_limb(p,46,44,32,37,5,fur)
        xmas_limb(p,32,37,29+tail,24,5,fur)
        xmas_limb(p,29+tail,24,34+tail,22,4,tip)
    }
    // Far and near pairs. The fore and hind paws swing in opposition.
    for (j=0;j<=1;j++) {
        for (i=-1;i<=1;i=i+2) {
            a=ang+.95*(1-j)
            x=58+i*(13+3*w)+(j==0 ? 3 : -1)
            dx=round(i*run*(13*sin(a)+2)-i*(1-j)*3)
            foot=65+round(bob*(1-hop)-run*max((0,-cos(a)))*6-3*hop)
            knee=x+round(dx*.44)-i*4
            xmas_limb(p,x,47,knee,55,4,(j ? fur : shade))
            xmas_limb(p,knee,55,x+dx,foot-2,3,(j ? fur : shade))
            xmas_box(p,x+dx-3,foot-3,9,5,(j ? tip : 15))
        }
        if (j) break
        for (i=-15-3*w;i<=15+3*w;i++) {
            xmas_disk(p,58+i,43,10+abs(i)*.15,fur)
            xmas_disk(p,58+i,49,5, (w ? 16 : 42))
        }
        xmas_disk(p,73,41,13,tip)
        if (w) {
            xmas_poly(p,(38,36\51,31\67,31\84,22\76,42\68,39\66,43\50,38),shade)
            xmas_poly(p,(72,33\84,34\82,48\75,56\70,44),17)
        }
    }
    // Red scarf and brass bell, shared by both silhouettes.
    flap=round(3*sin(ang+.5))
    xmas_poly(p,(76,32\58,30+flap\44,24+flap\46,29+flap\41,31+flap\67,38),29)
    xmas_limb(p,69,31,81,39,3,28)
    xmas_limb(p,70,30,82,38,2,29)
    xmas_disk(p,83,42,3,33)
    xmas_box(p,82,40,2,2,35)
    head=round(2*run*sin(ang))
    if (w) {
        xmas_poly(p,(69,29\64,7\80,16\87,5\91,22\100,26\111,28\106,35\85,40\72,33\60,34),shade)
        xmas_poly(p,(67,12\76,18\70,24),15)
        xmas_poly(p,(68,27\78,16\89,17\95,25\108,28\95,34\80,35\68,33\62,34),fur)
        xmas_poly(p,(78,28\85,31\92,27\109,30\105,35\87,39\77,35\70,36),17)
        xmas_poly(p,(79,21\93,23\88,28\84,27),10)
        xmas_box(p,86,23,4,3,33)
        xmas_box(p,87,23,2,3,10)
        xmas_box(p,106,27,6,4,10)
        xmas_line(p,95,34,104,33,11)
    }
    else {
        xmas_disk(p,83,24,15,fur)
        xmas_disk(p,90,29,11,tip)
        xmas_disk(p,97,30,7,tip)
        xmas_disk(p,86,23,4,10)
        xmas_box(p,86,21,2,2,36)
        xmas_box(p,99,25,6,5,10)
        xmas_line(p,92,33,99,33,40)
        xmas_disk(p,95,36,2.5,30)
        xmas_limb(p,74,15,63+head,28-6*hop,7,ear)
        xmas_disk(p,64+head,29-6*hop,6,44)
        xmas_box(p,89,28,4,2,49)
    }
    // Drop shadow, outline, then the sprite.
    for (i=-3;i<=3;i++) xmas_box(s,xc-38+2*i*i,349+i,76-4*i*i,1,10)
    if (dir==1) tile=p.img[|2,2 \ 76,117|]
    else tile=p.img[2..76,117..2]
    mask=(tile:!=63)
    edge=(mask[2..75,.] \ J(1,116,0)) :+ (J(1,116,0) \ mask[1..74,.])
    edge=edge:+(mask[.,2..116],J(75,1,0)):+(J(75,1,0),mask[.,1..115])
    x=xc-(dir==1 ? 58 : 57)+1
    y=yc-18+1
    under=s.img[|y,x \ y+74,x+115|]
    under=under:+(edge:>0):*(10:-under)
    s.img[|y,x \ y+74,x+115|]=under:+mask:*(tile:-under)
    // Snow puff at the turn.
    turn=min((phase,1-phase))
    if (turn<.085) {
        z=turn/.085
        for (i=1;i<=14;i++) {
            a=i*2*pi()/14
            x=xc+round((11+51*z)*cos(a))
            y=yc+16+round((8+38*z)*sin(a))
            if (z<.36) xmas_disk(s,x,y,round(28-77*z),17)
            xmas_spark(s,x,y,round(5*(1-z)),(mod(i,2) ? 35 : 36))
        }
    }
}

void xmas_draw(string scalar path,frames,z,delay)
{
    struct xmas_scene scalar s
    real matrix base,prev,d
    real scalar i,fh
    real rowvector err
    err=xmas_test()
    xmas_init(s)
    base=prev=s.img
    fh=fopen(path,"w")
    fwrite(fh,"GIF89a"+xmas_le(480*z)+xmas_le(517*z)+char(245)+char(0)+char(0))
    fwrite(fh,xmas_bytes(vec(s.rgb')')+char(0)*(3*(64-rows(s.rgb))))
    fwrite(fh,"!"+char(255)+char(11)+"NETSCAPE2.0"+char(3)+char(1)+char(0)*3)
    for (i=0;i<frames;i++) {
        s.img=base
        xmas_frame(s,mod(2*i/frames,1))
        xmas_pet(s,mod(i/frames+.25,1),err)
        d=s.img
        if (i) d=d:+(d:==prev):*(63:-d)
        prev=s.img
        fwrite(fh,"!"+char(249)+char(4)+char(5)+xmas_le(delay)+char(63)+char(0))
        fwrite(fh,","+char(0)*4+xmas_le(480*z)+xmas_le(517*z)+char(0)+char(6))
        xmas_lzw(fh,d,z)
        if (mod(i,10)==0) printf("Frame %g of %g\n",i+1,frames)
    }
    fwrite(fh,";")
    fclose(fh)
}
xmas_draw(st_local("output"),strtoreal(st_local("frames")),strtoreal(st_local("zoom")),strtoreal(st_local("delay")))
end
display "Saved `output'"
