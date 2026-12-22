from pathlib import Path
import hashlib,struct,gzip,sys
p=Path(sys.argv[1])
a=p.read_bytes()
assert hashlib.sha256(a).hexdigest()=='ea601daa10d0220510235e00d50db89c6cf852685fdff63b833aaf85d7163b5c'
recipe=gzip.decompress((Path(__file__).parent/'patch.gz').read_bytes())
b=bytearray()
i=0
while i<len(recipe):
 off,n=struct.unpack_from('<ii',recipe,i);i+=8
 assert n>0 and -1<=off<=len(a)
 if off==-1:b.extend(recipe[i:i+n]);i+=n
 else:b.extend(a[off:off+n])
assert hashlib.sha256(b).hexdigest()==sys.argv[2]
print("AUDIT verified internal build SHA256",sys.argv[2])
p.write_bytes(b)
