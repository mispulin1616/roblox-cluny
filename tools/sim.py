"""Odhad tempa hry: za kolik minut ma dobry hrac jednotlive lode a rebirth. Cisla cte z Config.luau, takze staci menit Config."""
import random,re,pathlib,statistics as st
T=(pathlib.Path(__file__).resolve().parent.parent/"src/shared/Config.luau").read_text(encoding="utf-8")
num=lambda k,s: float(re.search(k+r" = ([\d.]+)",s)[1])
def block(name): a=T.index(f"Config.{name} = {{"); return T[a:T.index("\n}",a)].split("\n")[1:]
RA=[l for l in block("RARITIES") if "weight" in l]; W=[num("weight",l) for l in RA];F=[num("luck",l) for l in RA];V=[num("value",l) for l in RA]
Z=[l for l in block("ZONES") if "inner" in l];ZM=[num("mult",l) for l in Z];D=[(num("inner",l)+num("outer",l))/2 for l in Z]
SP=[((num("outer",l)**2-num("inner",l)**2)*3.14/num("slots",l))**.5*1.05 for l in Z]; ZB=[int(num("boat",l)) for l in Z]
B=[dict(reb=int(num('rebirth',m[0]) if 'rebirth =' in m[0] else 0),price=num("price",m[0]),speed=num("speed",m[0]),basket=num("basket",m[0]),fit={k:[float(x) for x in v.split(",")] for k,v in re.findall(r"(\w+) = \{ ([\d, ]+) \}",m[1])}) for m in re.finditer(r"\{ name[^\n]*\n\t\tfit = \{(.*)\} \},",T[T.index("Config.BOATS = {"):T.index("Config.FIT_ORDER")])]
U={m[1]:(float(m[2]),float(m[3])) for m in re.finditer(r"(luck|pen) = \{ name.*?base = (\d+), growth = ([\d.]+)",T)}
EGG=[(num("price",l),num("mult",l)) for l in block("EGGS") if "price" in l]; RATE=[float(x) for x in re.search(r"PET_RATES = \{ ([^}]+) \}",T)[1].split(",")]
G=lambda k: num("Config."+k,T); SHARE=G("CATCH_SHARE"); VO=[(int(num("boat",l)),num("scale",l),float(re.search(r"price = ([\de.]+)",l)[1])) for l in block("VOYAGES") if "scale" in l]; ZR=[int(m[1]) if (m:=re.search(r"rebirth = (\d+)",l)) else 0 for l in Z]
def run(seed,n):
    r=random.Random(seed);t=0;pets=[];seen=set();pen=0;out=[]
    for reb in range(n):
        top=max(i for i,x in enumerate(B) if reb>=x['reb']);first,k0,need=VO[min(reb,len(VO)-1)];b=first-1;fit={};u={'luck':0,'pen':pen};c=p=0;log={};t0=t
        while True:
            g=lambda k: fit.get(k,0)
            z=max(i for i,q in enumerate(ZB) if b+1>=q and reb>=ZR[i]);sp=B[b]["speed"]*(1+.05*g('motor'));cap=int(B[b]["basket"]+g('basket'));L=1+.1*u['luck']+.05*reb
            w=[a*(1+(L-1)*f) for a,f in zip(W,F)];m=1+.5*reb
            dt=2*(D[z]-250)/sp+cap*(SP[z]/sp+3-.12*g('net'))+25
            t+=dt;slots=5+u['pen']+min(reb,3);c+=dt*sum(sorted(pets,reverse=True)[:slots])*m
            for _ in range(cap):
                i=r.choices(range(6),w)[0];v=V[i]*ZM[z]*m*(1+.02*len(seen));p+=v*SHARE
                if (z,i) not in seen: seen.add((z,i));v*=3
                p+=v
            for e in range(len(EGG)-1,-1,-1):
                price,mult=EGG[e]
                worst=min(sorted(pets,reverse=True)[:slots]) if len(pets)>=slots else 0
                while p>=price and (2.0*mult>worst*.5 or worst==0):
                    p-=price;pets.append(RATE[r.choices(range(6),w)[0]]*mult)
                    worst=min(sorted(pets,reverse=True)[:slots]) if len(pets)>=slots else 0
            while True:
                if b<top and c>=B[b+1]["price"]*k0: b+=1;c-=B[b]["price"]*k0;fit={};log[f'boat{b+1}']=(t-t0)/60;continue
                goal=B[b+1]["price"]*k0 if b<top else need
                ch=[(v[g(k)],k) for k,v in B[b]["fit"].items() if g(k)<len(v)]+[(U[k][0]*U[k][1]**u[k],k) for k in U if u[k]<10]
                if ch:
                    q,k=min(ch);q*=k0
                    if q<=c and q<goal*.25:
                        c-=q
                        if k in u: u[k]+=1
                        else: fit[k]=g(k)+1
                        continue
                break
            if b==top and c>=need: break
            if t-t0>5*3600: break
        pen=u['pen'];log['rebirth']=(t-t0)/60;log['cps']=sum(sorted(pets,reverse=True)[:5+pen])*m;out.append(log)
    return out
R=[run(s,4) for s in range(100)]
for i in range(4): print(i,{k:round(st.median([x[i].get(k,999) for x in R]),1) for k in ['boat2','boat3','boat4','boat5','boat6','boat7','rebirth','cps']})
