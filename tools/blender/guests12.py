src=open('people.py').read().split("#R=load('boss'")[0]; exec(src)
import sys
def keep(R,names):
    for o in list(R):
        if not any(o.name.startswith(n) for n in names): R.remove(o); bpy.data.objects.remove(o)
def cx(R):
    lo,hi=bb(R); return lo,hi
R=load('village',.0262); lo,hi=bb(R); print('Z village',lo,hi); move(R,(-(lo[0]+hi[0])/2,0,0)); armsdown(R,.20,1.38,28,1.1); top(R,1.58); cut(R,.46); out(R,'g_oldman')
R=load('pldoc',.0050); lo,hi=bb(R); move(R,(-(lo[0]+hi[0])/2,0,0)); top(R,1.74); cut(R,.46); out(R,'g_doctor')
R=load('richard',1.27); keep(R,('CC_Base','Cylinder001','Cylinder002','extractedGeo','Jeans','Line006','polySurface1','Tshirt')); lo,hi=bb(R); print('Z richard',lo,hi); move(R,(-(lo[0]+hi[0])/2,-(lo[1]+hi[1])/2,0)); top(R,1.52); out(R,'g_collector')

R=load('boss',.0096,drop=('Shoes','Bottoms')); armsdown(R,.17,1.42,74,.9); top(R,1.66); cut(R,.46); out(R,'g_boss')
R=load('soldier',.0108,drop=('Cube.004',)); top(R,1.56); cut(R,.46); out(R,'g_soldier')
R=load('gart',.93); armsdown(R,.17,.50,38,.6); top(R,1.53); cut(R,.46); out(R,'g_gart')
