"""Odhad tempa hry: za kolik minut ma prumerny hrac jednotlive lode a rebirth."""
import random,statistics as st
W=[60,25,10,3.8,1,.2];F=[0,.5,1,1.5,2,2];V=[5,12,35,120,500,2500];ZM=[1,4,14,45]
B=[(0,36,4,1),(400,44,6,2),(6000,56,9,3),(40000,70,12,3),(300000,90,16,4)]
UP={'motor':(120,1.9),'basket':(180,2.0),'luck':(250,2.0),'net':(100,1.8),'pen':(300,2.3)}
EGG=[(40,1),(300,4),(1800,14),(9000,45)];RATE=[1,2,4,9,25,90]
SP=[210,250,280,290];D=[430,790,1160,1500];REB=1000000;SCALE=9
def run(seed,n):
    r=random.Random(seed);t=0;c=0;p=0;pets=[];seen=set();pen=0;out=[]
    for reb in range(n):
        k0=1+SCALE*reb;need=REB*k0*(1+.5*reb);b=0;u=dict.fromkeys(UP,0);u['pen']=pen;c=p=0;log={};t0=t
        while True:
            z=B[b][3]-1;sp=B[b][1]*(1+.05*u['motor']);cap=B[b][2]+u['basket'];L=1+.1*u['luck']+.05*reb
            w=[a*(1+(L-1)*f) for a,f in zip(W,F)];m=1+.5*reb
            dt=2*(D[z]-250)/sp+cap*(SP[z]/sp+3-.12*u['net'])+25
            t+=dt;slots=5+u['pen'];c+=dt*sum(sorted(pets,reverse=True)[:slots])*m
            for _ in range(cap):
                i=r.choices(range(6),w)[0];v=V[i]*ZM[z]*m*(1+.02*len(seen))*1.2
                if (z,i) not in seen: seen.add((z,i));v*=3
                p+=v
            for e in range(3,-1,-1):
                price,mult=EGG[e]
                worst=min(sorted(pets,reverse=True)[:slots]) if len(pets)>=slots else 0
                while p>=price and (2.0*mult>worst*.5 or worst==0):
                    p-=price;pets.append(RATE[r.choices(range(6),w)[0]]*mult)
                    worst=min(sorted(pets,reverse=True)[:slots]) if len(pets)>=slots else 0
            while True:
                if b<4 and c>=B[b+1][0]*k0: b+=1;c-=B[b][0]*k0;log[f'boat{b+1}']=(t-t0)/60;continue
                ks=[x for x in UP if u[x]<10]
                goal=B[b+1][0]*k0 if b<4 else need
                k=min(ks,key=lambda x:UP[x][0]*UP[x][1]**u[x],default=None)
                if k:
                    q=UP[k][0]*UP[k][1]**u[k]*k0
                    if q<=c and q<goal*.25: c-=q;u[k]+=1;continue
                break
            if b==4 and c>=need: break
            if t-t0>5*3600: break
        pen=u['pen'];log['rebirth']=(t-t0)/60;log['cps']=sum(sorted(pets,reverse=True)[:5+pen])*m;out.append(log)
    return out
R=[run(s,5) for s in range(150)]
for i in range(5): print(i,{k:round(st.median([x[i].get(k,999) for x in R]),1) for k in ['boat2','boat3','boat4','boat5','rebirth','cps']})
