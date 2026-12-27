import pathlib, struct, sys
folder=pathlib.Path(sys.argv[1])
def chunk(name, data):
    return name.encode()+struct.pack(">I",len(data)+8)+data
icons=[]
for n, normal, retina in [(16,'icp4','ic11'),(32,'icp5','ic12'),(128,'ic07','ic13'),(256,'ic08','ic14'),(512,'ic09','ic10')]:
    for suffix,code in [('',normal),('@2x',retina)]:
        data=(folder/f'icon_{n}x{n}{suffix}.png').read_bytes()
        assert struct.unpack('>II',data[16:24])==(n*(2 if suffix else 1),)*2
        icons.append(chunk(code,data))
pathlib.Path(sys.argv[2]).write_bytes(chunk('icns',b''.join(icons)))
