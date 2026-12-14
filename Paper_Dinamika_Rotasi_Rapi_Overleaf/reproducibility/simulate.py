import numpy as np
from pathlib import Path
import csv
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'results'; OUT.mkdir(exist_ok=True)
J=.025; B=.002; TC=.035; KQ=.00004; KT=.1; KE=.1; R=1.2; L=.035; KP=.28; KI=1.2; G=8.; VMAX=24.; TF=.06

def scenario(t): return (0 if t<1 else 65 if t<3 else 90), (0.08 if t<6 else .35 if t<11 else .12)
def friction(w): return B*w+TC*np.tanh(w/2)+KQ*w*abs(w)
def rhs(x,v,d):
    th,w,i=x
    return np.array([w,(KT*i-friction(w)-d*np.tanh(w/2))/J,(v-R*i-KE*w)/L])
def run(mode=1, cpr=2048, dt=.02, sub=4):
    x=np.zeros(3); z=0.; q=0.; wf=0.; last=0; rows=[]
    for n in range(round(16/dt)+1):
        t=n*dt; ref,d=scenario(t); th,w,i=x
        count=int(np.floor(th*cpr/(2*np.pi)+.5)); raw=(count-last)*2*np.pi/cpr/dt; last=count
        wf+=dt/(TF+dt)*(raw-wf)
        dh=z-G*J*wf
        e=ref-wf; ff=R/KT*dh if mode==2 else 0.
        u=KP*e+q+ff; v=np.clip(u,0,VMAX)
        if (0<u<VMAX) or (u>=VMAX and e<0) or (u<=0 and e>0): q+=KI*dt*e
        z+=dt*G*(KT*i-friction(wf)-dh)
        actual=d*np.tanh(w/2)
        rows.append([t,ref,w,wf,i,v,actual,dh,KT*i,.5*J*w*w,KT*i*w,ref-w])
        h=dt/sub
        for _ in range(sub):
            a=rhs(x,v,d); b=rhs(x+h*a/2,v,d); c=rhs(x+h*b/2,v,d); f=rhs(x+h*c,v,d); x+=h*(a+2*b+2*c+f)/6
    return np.array(rows)
HEADER='t,reference,omega,omega_measured,current,voltage,load_torque,estimated_torque,motor_torque,energy,mechanical_power,error'
def metrics(a):
    mask=(a[:,0]>=6)&(a[:,0]<11); steady=(a[:,0]>=5)&(a[:,0]<6); obs=(a[:,0]>=6)&(a[:,0]<16)
    return [np.sqrt(np.mean(a[mask,11]**2)),90-np.min(a[mask,2]),np.sqrt(np.mean((a[obs,6]-a[obs,7])**2)),np.mean(a[steady,2]),np.sqrt(np.mean((a[:,2]-a[:,3])**2))]
if __name__=='__main__':
    for mode in [1,2]:
        a=run(mode); np.savetxt(OUT/f'm{mode}.csv',a,delimiter=',',header=HEADER,comments='',fmt='%.8f'); print(mode,metrics(a))
    with open(OUT/'sweep.csv','w',newline='') as f:
        wr=csv.writer(f); wr.writerow(['cpr','sampling_s','mode','rmse_speed_disturbance','max_speed_drop','rmse_torque','mean_speed_pre','rmse_encoder'])
        for cpr in [128,256,512,1024,2048]:
            for dt in [.01,.02,.04,.08]:
                for mode in [1,2]: wr.writerow([cpr,dt,mode,*metrics(run(mode,cpr,dt,sub=max(4,round(dt/.005))))])
