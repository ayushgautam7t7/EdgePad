#include "Gesture.h"
#include <assert.h>
#include <stdio.h>
static void testHold(void);
int main(){
 testHold();
 Gesture g={0};
 #define F(n,x,y,t) feed(&g,n,1,x,y,t,.1,.05,0)
 for(int i=1;i<=3;i++){F(1,i*.33-.15,.92,0);assert(F(0,0,0,.12)==i);}
 F(1,.5,.9,0);F(1,.6,.9,.1);assert(!F(0,0,0,.2));
 F(1,.5,.9,0);assert(!F(0,0,0,.5));
 F(1,.04,.4,0);assert(F(1,.04,.46,.1)==Brightness);F(0,0,0,.2);
 F(1,.95,.5,0);assert(F(1,.96,.43,.1)==-Volume);
 F(2,.95,.5,.2);assert(!F(1,.95,.7,.3));F(0,0,0,.4);
 F(1,.5,.5,0);F(1,.02,.5,.1);assert(!F(1,.02,.7,.2));F(0,0,0,.3);
 for(int i=0;i<2;i++){feed(&g,1,1,.5,.9,i*.2,.1,.05,1);assert(feed(&g,0,1,0,0,i*.2+.1,.1,.05,1)==i*Play);}
 puts("Gesture tests passed");
}
#include "Hold.h"
static void testHold(void){
 assert(commandState(0,NX_COMMANDMASK,54)==keys[0]);
 assert(commandState(keys[0],0,54)==0);
 assert(commandState(0,NX_COMMANDMASK,55)==keys[5]);
 assert(commandState(keys[0],NX_COMMANDMASK,56)==keys[0]);
 assert(commandState(keys[0],NX_COMMANDMASK|keys[5],54)==keys[5]);
 Gesture g={.zone=Volume,.sliding=1,.lastTap=Play};
 assert(lockPointer(1,1,keys[0],keys[0]));
 assert(!lockPointer(1,1,0,keys[0]));
 assert(!lockPointer(1,1,keys[5],keys[0]));
 assert(!lockPointer(0,1,keys[0],keys[0]));
 assert(!lockPointer(1,0,keys[0],keys[0]));
 assert(lockPointer(1,1,keys[0]|keys[3],keys[0]|keys[3]));
 assert(!lockPointer(1,1,keys[0],keys[0]|keys[3]));
 unsigned both=keys[0]|keys[5];
 assert(lockPointer(1,1,NX_COMMANDMASK,both));
 assert(lockPointer(1,1,keys[0],both)&&lockPointer(1,1,keys[5],both));
 assert(!lockPointer(1,1,0,both));
 assert(!matches(keys[0],both|keys[3]));
 assert(matches(keys[5]|keys[3],both|keys[3]));
 puts("Pointer lock tests passed");
 assert(!matches(0,keys[0]) && !matches(keys[5],keys[0]));
 for(int i=0;i<9;i++){
  assert(matches(keys[i],keys[i]));
  for(int j=0;j<9;j++)if(j!=i){
   assert(matches(keys[i],keys[i]|keys[j]) == ((i==0&&j==5)||(i==5&&j==0)));
   assert(matches(keys[i]|keys[j],keys[i]|keys[j]));
  }
 }
 assert(transition(&g,1,0,1)&&!g.zone&&!g.sliding&&!g.lastTap);
 assert(transition(&g,0,1,1)&&g.zone==Ignore);
 assert(!F(1,.99,.2,.1));assert(!F(0,0,0,.2));
 F(1,.5,.5,.3);assert(!F(0,0,0,.4));
 F(1,.5,.95,.5);transition(&g,1,0,1);assert(!F(0,0,0,.6));
 puts("Hold, combination, release and center tests passed");
}
