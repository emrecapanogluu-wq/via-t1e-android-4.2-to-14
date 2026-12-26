# 1280x512 logoyu ham RGB dosyasina ve 1920x1200 onizlemeye cevirir (ek kutuphane gerekmez)
import sys,zlib,struct
d=open(sys.argv[1],'rb').read(); p=8; idat=b''
while p<len(d):
    n,t=struct.unpack('>I4s',d[p:p+8]); b=d[p+8:p+8+n]
    if t==b'IHDR': w,h,bd,ct,_,_,il=struct.unpack('>IIBBBBB',b)
    if t==b'IDAT': idat+=b
    p+=12+n
assert bd==8 and ct in(2,6) and il==0,(bd,ct,il)
c=3 if ct==2 else 4; raw=zlib.decompress(idat); st=w*c; prev=bytearray(st); rows=[]
for y in range(h):
    f=raw[y*(st+1)]; r=bytearray(raw[y*(st+1)+1:(y+1)*(st+1)])
    for i in range(st):
        a=r[i-c] if i>=c else 0; u=prev[i]; q=prev[i-c] if i>=c else 0
        if f==1: r[i]=(r[i]+a)&255
        elif f==2: r[i]=(r[i]+u)&255
        elif f==3: r[i]=(r[i]+(a+u)//2)&255
        elif f==4:
            e=a+u-q; pa,pb,pc=abs(e-a),abs(e-u),abs(e-q)
            r[i]=(r[i]+(a if pa<=pb and pa<=pc else u if pb<=pc else q))&255
    prev=r; rows.append(bytes(r) if c==3 else b''.join(bytes(r[i:i+3]) for i in range(0,st,4)))
open('cybervisir-logo.rgb','wb').write(b'CVS1'+struct.pack('<II',w,h)+b''.join(rows))
print(w,h,'yazildi; kose pikselleri',rows[0][:3].hex(),rows[-1][-3:].hex())
