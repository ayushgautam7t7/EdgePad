#include <math.h>
enum {Idle, Previous, Play, Next, Brightness, Volume, Ignore};
typedef struct {
 int zone,id,lastTap;
 double x,y,anchor,time,lastTime;
 int sliding;
} Gesture;
static int feed(Gesture *g,int count,int id,double x,double y,double t,double width,double step,int twice){
 if(!count){
  int z=g->zone;
  g->zone=Idle; g->sliding=0;
  if(z>=Previous && z<=Next && t-g->time>=.025 && t-g->time<.31){
   if(!twice || (z==g->lastTap && t-g->lastTime<.42)){
    g->lastTap=0;return z;
   }
   g->lastTap=z;g->lastTime=t;
  }else if(z)g->lastTap=0;
  return 0;
 }
 if(count!=1 || !(x>=0&&x<=1&&y>=0&&y<=1) || (g->zone && g->id!=id)){
  g->zone=Ignore;g->sliding=0;return 0;
 }
 if(!g->zone){
  g->id=id;g->x=x;g->anchor=g->y=y;g->time=t;
  g->zone=y>=.82?(x<1./3?Previous:x<2./3?Play:Next):x<=width?Brightness:x>=1-width?Volume:Ignore;
  return 0;
 }
 int z=g->zone;
 if(z<=Next){
  if(hypot((x-g->x)*1.55,y-g->y)>.045)g->zone=Ignore;
 }else if(z==Brightness||z==Volume){
  if((z==Brightness?x:1-x)>width+.035 || (!g->sliding && fabs(x-g->x)>.035)){
   g->zone=Ignore;g->sliding=0;
  }else if(fabs(y-g->anchor)>=step){
   int dir=y>g->anchor?1:-1;
   g->sliding=1;g->anchor+=step*dir;
   if(fabs(y-g->anchor)>step*2)g->anchor=y;
   return dir*z;
  }
 }
 return 0;
}
