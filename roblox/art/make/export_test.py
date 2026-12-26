import sys; sys.path.insert(0,'/home/claude/mesh')
from trees import *; import pack
M={}
for var in range(3):
    for lod in range(3):
        T,L=finish(*canopy(var,lod))
        if T.tris: M[f'Canopy{var}T{lod}']=T
        M[f'Canopy{var}C{lod}']=L; print(var,lod,T.tris,L.tris)
print(pack.write('/home/claude/jungle-island-tycoon/roblox/art/test.txt',M))
