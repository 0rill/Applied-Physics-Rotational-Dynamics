from pathlib import Path
import csv, math, statistics
ROOT=Path(__file__).resolve().parent

def read(name):
    with (ROOT/name).open(newline='',encoding='utf-8-sig') as f:
        data=[{k:float(v) for k,v in r.items()} for r in csv.DictReader(f)]
    if not all(math.isfinite(v) for r in data for v in r.values()):
        raise ValueError(f'Nilai tidak valid: {name}')
    return data

def save(name, rows):
    with (ROOT/name).open('w',newline='',encoding='utf-8') as f:
        writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)

def calc(p,w):
    if len(p)!=len(w) or not p: raise ValueError('Panjang data berbeda/kosong')
    e=[b-a for a,b in zip(p,w)]
    rmse=math.sqrt(statistics.mean(x*x for x in e))
    span=max(p)-min(p)
    return {'RMSE':rmse,'MAE':statistics.mean(map(abs,e)), 'max_abs_error':max(map(abs,e)), 'bias_Wokwi_minus_Python':statistics.mean(e),'NRMSE_range_percent':100*rmse/span if span else ''}

def col(data,key): return [r[key] for r in data]

w=read('wokwi.csv'); a=read('m1.csv'); b=read('m2.csv')
for d in (w,a,b):
    assert len(d)==801
    assert all(abs(r['t']-i*.02)<1e-6 for i,r in enumerate(d)), 'Grid waktu tidak sesuai'
assert all(x['ref']==y['reference']==z['reference'] for x,y,z in zip(w,a,b)), 'Setpoint berbeda'
assert max(abs(x['load']-z['load_torque']) for x,z in zip(w,b))<1e-5, 'Gangguan beban model berbeda'
assert all(0<=r[k]<=24 for r in w for k in ('voltage_m1','voltage_m2'))
spec=[('omega_internal_m1','rad/s',a,'omega','omega_m1'),('omega_internal_m2','rad/s',b,'omega','omega_m2'),('omega_encoder_m1','rad/s',a,'omega_measured','omega_filtered_m1'),('omega_encoder_m2','rad/s',b,'omega_measured','omega_filtered_m2'),('estimated_torque_m2','N.m',b,'estimated_torque','estimated_m2'),('voltage_m1','V',a,'voltage','voltage_m1'),('voltage_m2','V',b,'voltage','voltage_m2')]
metrics=[]; pairs=[{'t':r['t'],'reference':r['ref'],'load_wokwi':r['load'],'load_python_m2':z['load_torque']} for r,z in zip(w,b)]
for name,unit,d,pk,wk in spec:
    p=col(d,pk); q=col(w,wk)
    metrics.append({'variable':name,'unit':unit,'N':len(p),**calc(p,q)})
    for row,x,y in zip(pairs,p,q): row.update({name+'_python':x,name+'_wokwi':y,name+'_error':y-x})
save('metrics_crossplatform.csv',metrics); save('perbandingan_sampel.csv',pairs)
tracking=[]
for platform,d1,d2,ref,k1,k2 in [('Python',a,b,'reference','omega_measured','omega_measured'),('Wokwi',w,w,'ref','omega_filtered_m1','omega_filtered_m2')]:
    for mode,d,k in [('M1',d1,k1),('M2',d2,k2)]:
        sel=[r for r in d if 6<=r['t']<11]
        e=[r[ref]-r[k] for r in sel]
        tracking.append({'platform':platform,'mode':mode,'interval':'[6,11) s','N':len(e),'RMSE_rad_s':math.sqrt(statistics.mean(x*x for x in e)), 'MAE_rad_s':statistics.mean(map(abs,e)),'max_speed_drop_rad_s':max(e),'omega_final_rad_s':d[-1][k]})
save('metrics_control.csv',tracking)
torque=[]
for platform,d,actual,estimate in [('Python',b,'load_torque','estimated_torque'),('Wokwi',w,'load','estimated_m2')]:
    sel=[r for r in d if 6<=r['t']<16]; result=calc(col(sel,actual),col(sel,estimate)); result['bias_estimate_minus_load']=result.pop('bias_Wokwi_minus_Python'); torque.append({'platform':platform,'interval':'[6,16) s','N':len(sel),**result})
save('metrics_torque.csv',torque)
for r in metrics: print(r['variable'], 'RMSE=',format(r['RMSE'],'.8f'), 'NRMSE=',format(r['NRMSE_range_percent'],'.6f'),'%')
for i in (0,2):
    x,y=tracking[i:i+2]; print(x['platform'], 'Penurunan RMSE kontrol (%) =',100*(1-y['RMSE_rad_s']/x['RMSE_rad_s']))
print('Validasi selesai. Empat file CSV hasil tersimpan di folder ini.')
