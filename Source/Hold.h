#include <IOKit/hidsystem/IOLLEvent.h>
static const unsigned keys[]={NX_DEVICERCMDKEYMASK,NX_DEVICERALTKEYMASK,NX_DEVICERCTLKEYMASK,NX_DEVICERSHIFTKEYMASK,NX_SECONDARYFNMASK,NX_DEVICELCMDKEYMASK,NX_DEVICELALTKEYMASK,NX_DEVICELCTLKEYMASK,NX_DEVICELSHIFTKEYMASK};
static int matches(unsigned flags,unsigned required){
 const unsigned both=NX_DEVICELCMDKEYMASK|NX_DEVICERCMDKEYMASK;
 if((required&both)==both){
  if(!(flags&(both|NX_COMMANDMASK)))return 0;
  required &= ~both;
  return (flags&required)==required;
 }
 return required && (flags & required)==required;
}
static int transition(Gesture *g,int wasHeld,int held,int touching){
 if(wasHeld==held)return 0;
 *g=(Gesture){.zone=held&&touching?Ignore:Idle};
 return 1;
}
// Evaluate each motion event immediately, including before the first touch frame.
static int lockPointer(int enabled,int connected,unsigned flags,unsigned required){
 return enabled && connected && matches(flags,required);
}
// Preserve which Command key went down when only the aggregate flag is available.
static unsigned commandState(unsigned prior,unsigned flags,unsigned code){
 unsigned sides=NX_DEVICERCMDKEYMASK|NX_DEVICELCMDKEYMASK;
 if(!(flags&NX_COMMANDMASK))return 0;
 if(flags&sides)return flags&sides;
 if(code==54)return prior^NX_DEVICERCMDKEYMASK;
 if(code==55)return prior^NX_DEVICELCMDKEYMASK;
 return prior;
}
