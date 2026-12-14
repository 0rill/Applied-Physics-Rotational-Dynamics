#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <math.h>
namespace RotationModel {
const float PI2=6.28318530718f,J=.025f,B=.002f,TC=.035f,KQ=.00004f,KT=.1f,KE=.1f,R=1.2f,L=.035f,KP=.28f,KI=1.2f,G=8.f,VMAX=24.f,TF=.06f,DT=.02f;
const long CPR=2048;
struct State {float th,w,i;};
inline State add(State a,State b,float h){return {a.th+h*b.th,a.w+h*b.w,a.i+h*b.i};}
inline float friction(float w){return B*w+TC*tanhf(w/2)+KQ*w*fabsf(w);}
inline State rhs(State x,float v,float d){return {x.w,(KT*x.i-friction(x.w)-d*tanhf(x.w/2))/J,(v-R*x.i-KE*x.w)/L};}
struct Sample {float w,wf,i,v,d,dh,tau,energy,power;};
struct Motor {
 State x={0,0,0}; float z=0,q=0,wf=0; long last=0;
 Sample step(float ref,float d,bool compensate){
  long count=(long)floorf(x.th*CPR/PI2+.5f); float raw=(count-last)*PI2/CPR/DT; last=count;
  wf+=DT/(TF+DT)*(raw-wf); float dh=z-G*J*wf, e=ref-wf;
  float u=KP*e+q+(compensate? R/KT*dh:0), v=u<0?0:u>VMAX?VMAX:u;
  if((u>0&&u<VMAX)||(u>=VMAX&&e<0)||(u<=0&&e>0)) q+=KI*DT*e;
  z+=DT*G*(KT*x.i-friction(wf)-dh);
  Sample s={x.w,wf,x.i,v,d*tanhf(x.w/2),dh,KT*x.i,.5f*J*x.w*x.w,KT*x.i*x.w};
  const float h=DT/4;
  for(int k=0;k<4;k++){State a=rhs(x,v,d), b=rhs(add(x,a,h/2),v,d), c=rhs(add(x,b,h/2),v,d), f=rhs(add(x,c,h),v,d); x.th+=h*(a.th+2*b.th+2*c.th+f.th)/6; x.w+=h*(a.w+2*b.w+2*c.w+f.w)/6; x.i+=h*(a.i+2*b.i+2*c.i+f.i)/6;}
  return s;
 }
};
inline float autoRef(unsigned long n){return n<50?0:n<150?65:90;}
inline float autoLoad(unsigned long n){return n<300?.08f:n<550?.35f:.12f;}

}
using namespace RotationModel;
LiquidCrystal_I2C lcd(0x27,16,2);
Motor m1,m2; unsigned long n=0, nextTick=0; bool lastManual=false, csvMode=true;
void printHeader(){Serial.println(F("t,ref,omega_m1,omega_m2,load,estimated_m2,voltage_m2,omega_filtered_m1,omega_filtered_m2,voltage_m1"));}
void setup(){Serial.begin(115200); pinMode(2,INPUT_PULLUP); pinMode(9,OUTPUT); lcd.init(); lcd.backlight(); nextTick=millis(); printHeader();}
void loop(){
 if(Serial.available()){char c=Serial.read(); if(c=='c'){csvMode=true; printHeader();} if(c=='p') csvMode=false; if(c=='r'){m1=Motor();m2=Motor();n=0;nextTick=millis();if(csvMode)printHeader();}}
 if((long)(millis()-nextTick)<0)return; nextTick+=20;
 bool manual=digitalRead(2)==LOW;
 if(manual!=lastManual){m1=Motor();m2=Motor();n=0;lastManual=manual;}
 if(!manual && n>800)return;
 float ref=manual?analogRead(A0)*90.f/1023.f:autoRef(n), d=manual?analogRead(A1)*.45f/1023.f:autoLoad(n);
 Sample a=m1.step(ref,d,false), b=m2.step(ref,d,true);
 analogWrite(9,(int)(255*b.v/VMAX+.5f));
 if(csvMode){Serial.print(n*DT,3);Serial.print(',');Serial.print(ref,5);Serial.print(',');Serial.print(a.w,5);Serial.print(',');Serial.print(b.w,5);Serial.print(',');Serial.print(b.d,5);Serial.print(',');Serial.print(b.dh,5);Serial.print(',');Serial.print(b.v,5);Serial.print(',');Serial.print(a.wf,5);Serial.print(',');Serial.print(b.wf,5);Serial.print(',');Serial.println(a.v,5);}
 else {Serial.print(F("Ref:"));Serial.print(ref,2);Serial.print(F("\tPI:"));Serial.print(a.wf,2);Serial.print(F("\tPI_DOB:"));Serial.print(b.wf,2);Serial.print(F("\tLoad_x100:"));Serial.print(100*b.d,2);Serial.print(F("\tEstimate_x100:"));Serial.println(100*b.dh,2);}
 if(n%10==0){lcd.setCursor(0,0);lcd.print(manual?F("MAN "):F("AUTO"));lcd.print(F(" RPM:"));lcd.print(b.wf*60/PI2,0);lcd.print(F("    "));lcd.setCursor(0,1);lcd.print(F("T est:"));lcd.print(b.dh,3);lcd.print(F(" Nm   "));}
 n++;
}
