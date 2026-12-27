#import <Foundation/Foundation.h>
#import <dlfcn.h>
typedef struct {
 int frame; double time; int identity,state,finger,hand;
 float x,y,vx,vy,size; int unused;
 float angle,major,minor,mmX,mmY,mmVX,mmVY;
 int reserved[2]; float density;
} Contact;
_Static_assert(sizeof(Contact)==96,"Unexpected contact ABI");
typedef int (*Callback)(void*,Contact*,int,double,int);
static void *device;
static BOOL connectPad(Callback callback) {
 void *lib=dlopen("/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport",RTLD_NOW);
 if(!lib)return NO;
 void *(*create)(void)=dlsym(lib,"MTDeviceCreateDefault");
 void (*watch)(void*,Callback)=dlsym(lib,"MTRegisterContactFrameCallback");
 int (*start)(void*,int)=dlsym(lib,"MTDeviceStart");
 if(!create||!watch||!start||!(device=create()))return NO;
 watch(device,callback);
 int result=start(device,0); BOOL (*running)(void*)=dlsym(lib,"MTDeviceIsRunning"); return result==0 || (running && running(device));
}
