#import <QuartzCore/QuartzCore.h>
#import <Cocoa/Cocoa.h>
#import <IOKit/hidsystem/ev_keymap.h>
#import "Touch.h"
#import "Gesture.h"
#import "Hold.h"
static Gesture gesture;
static BOOL enabled=YES,connected,practice,twice;
static double width=.10,step=.055,px,py,lastFrame;
static int fingers,lit;
static NSView *pad;
static NSTextField *feedback;
static CFMachPortRef tap;
static NSColor *color(int rgb);
static unsigned required;
static BOOL held, touching;
static NSPanel *overlay;
static NSTextField *keyStatus;
static NSUInteger flash;
static _Atomic unsigned commandSide;
static unsigned flagsNow(void){
 // Some keyboard drivers expose generic modifiers without the device-side bits.
 unsigned flags=(unsigned)CGEventSourceFlagsState(kCGEventSourceStateCombinedSessionState);
 static const CGKeyCode codes[]={54,61,62,60,63,55,58,59,56};
 for(int i=0;i<9;i++){
  if(!(flags&keys[i]) && (CGEventSourceKeyState(kCGEventSourceStateCombinedSessionState,codes[i]) ||
      CGEventSourceKeyState(kCGEventSourceStateHIDSystemState,codes[i])))flags|=keys[i];
 }
 if(flags & kCGEventFlagMaskCommand)flags |= commandSide;
 return flags;
}
static void applyFlags(unsigned flags){
 BOOL next=enabled && connected && matches(flags,required);
 if(!transition(&gesture,held,next,touching))return;
 held=next;lit=fingers=0;flash++;
 feedback.stringValue=held?@"Key held":@"Standby";
 keyStatus.stringValue=held?@"Active":@"Hold to activate";
 keyStatus.textColor=color(held?0x79e5c7:0xbcbec9);
 pad.needsDisplay=YES;
 if(held){
  NSRect area=NSScreen.mainScreen.visibleFrame;
  [overlay setFrameOrigin:NSMakePoint(round(NSMidX(area)-188),NSMinY(area)+28)];
  overlay.contentView.needsDisplay=YES;
  [overlay orderFrontRegardless];
 }else [overlay orderOut:nil];
}
static void updateHold(void){applyFlags(flagsNow());}
static void sendKey(int action){
 int codes[]={0,NX_KEYTYPE_PREVIOUS,NX_KEYTYPE_PLAY,NX_KEYTYPE_NEXT,
 action>0?NX_KEYTYPE_BRIGHTNESS_UP:NX_KEYTYPE_BRIGHTNESS_DOWN,
 action>0?NX_KEYTYPE_SOUND_UP:NX_KEYTYPE_SOUND_DOWN};
 for(int state=10;state<=11;state++){
 NSEvent *e=[NSEvent otherEventWithType:NSEventTypeSystemDefined location:NSZeroPoint modifierFlags:state<<8 timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:0 context:nil subtype:8 data1:(codes[abs(action)]<<16)|(state<<8) data2:-1];
 CGEventPost(kCGHIDEventTap,e.CGEvent);
 }
}
static CGEventRef mouse(CGEventTapProxy p,CGEventType type,CGEventRef e,void *info){
 if(type==kCGEventTapDisabledByTimeout){CGEventTapEnable(tap,true);return e;}
 if(type==kCGEventTapDisabledByUserInput){CGEventTapEnable(tap,true);return e;}
 if(type==kCGEventFlagsChanged){
  unsigned flags=(unsigned)CGEventGetFlags(e);
  CGKeyCode code=(CGKeyCode)CGEventGetIntegerValueField(e,kCGKeyboardEventKeycode);
  commandSide=commandState(commandSide,flags,code);
  applyFlags(flags | flagsNow());
  return e;
 }
 if(lockPointer(enabled,connected,(unsigned)CGEventGetFlags(e)|flagsNow(),required))return NULL;
 return e;
}
static void installTap(void){
 if(tap||!AXIsProcessTrusted())return;
 CGEventMask motion=CGEventMaskBit(kCGEventFlagsChanged)|CGEventMaskBit(kCGEventMouseMoved) | CGEventMaskBit(kCGEventLeftMouseDragged) |
                    CGEventMaskBit(kCGEventRightMouseDragged) | CGEventMaskBit(kCGEventOtherMouseDragged);
 tap=CGEventTapCreate(kCGSessionEventTap,kCGHeadInsertEventTap,kCGEventTapOptionDefault,motion,mouse,NULL);
 if(tap){CFRunLoopSourceRef src=CFMachPortCreateRunLoopSource(NULL,tap,0);CFRunLoopAddSource(CFRunLoopGetMain(),src,kCFRunLoopCommonModes);CFRelease(src);}
}
static int frame(void*d,Contact*c,int n,double t,int f){
 int count=0,id=0;double x=0,y=0;
 for(int i=0;i<n;i++)if(c[i].state==3||c[i].state==4){count++;id=c[i].identity;x=c[i].x;y=c[i].y;}
 unsigned flags=flagsNow();
 dispatch_async(dispatch_get_main_queue(),^{
 updateHold();
 touching=count>0;
 if(!held||!matches(flags,required)){
  gesture=(Gesture){.zone=touching?Ignore:Idle};return;
 }
 double now=CACurrentMediaTime();
 if(now-lastFrame>.6 && gesture.zone!=Ignore)gesture=(Gesture){0};
 lastFrame=now;px=x;py=y;fingers=count;
 int a=feed(&gesture,count,id,x,y,t,width,step,twice);
 if(a){
 if(!practice&&AXIsProcessTrusted())sendKey(a);
 lit=abs(a);
 feedback.stringValue=[@[@"",@"Previous track",@"Play / Pause",@"Next track",@"Brightness",@"Volume"][lit] stringByAppendingString:lit<4?@"":a>0?@" ↑":@" ↓"];
 NSUInteger token=++flash;
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,250*NSEC_PER_MSEC),dispatch_get_main_queue(),^{if(token==flash){lit=0;pad.needsDisplay=YES;overlay.contentView.needsDisplay=YES;}});
 }
 overlay.contentView.needsDisplay=YES;
 if(pad.window.visible)pad.needsDisplay=YES;
 });
 return 0;
}
static NSColor *color(int rgb){return [NSColor colorWithSRGBRed:(rgb>>16)/255. green:((rgb>>8)&255)/255. blue:(rgb&255)/255. alpha:1];}
static void box(NSRect r,int rgb,CGFloat radius){
 NSBezierPath *p=[NSBezierPath bezierPathWithRoundedRect:r xRadius:radius yRadius:radius];
 [color(rgb) setFill];[p fill];[[NSColor.whiteColor colorWithAlphaComponent:.11]setStroke];[p stroke];
}
static void center(NSString*s,CGFloat x,CGFloat y,int size,int rgb){
 NSDictionary *a=@{NSFontAttributeName:[NSFont systemFontOfSize:size weight:NSFontWeightMedium],NSForegroundColorAttributeName:color(rgb)};
 NSSize dim=[s sizeWithAttributes:a];[s drawAtPoint:NSMakePoint(x-dim.width/2,y-dim.height/2) withAttributes:a];
}
@interface Pad:NSView @end
@implementation Pad
-(void)drawRect:(NSRect)dirty{
 CGFloat w=self.bounds.size.width,h=self.bounds.size.height,b=w*width,k=h*.82;
 box(NSInsetRect(self.bounds,1,1),0x202126,24);
 for(int i=1;i<=5;i++){
 NSRect r=i<=3?NSMakeRect((i-1)*w/3+5,k+3,w/3-10,h-k-10):NSMakeRect(i==4?6:w-b+1,7,b-7,k-11);
 BOOL active=enabled&&(lit==i||gesture.zone==i);
 box(r,active?0x26594f:0x36373e,13);
 NSString *symbol=@[@"",@"backward.fill",@"playpause.fill",@"forward.fill",@"sun.max.fill",@"speaker.wave.2.fill"][i];
 NSImage *im=[NSImage imageWithSystemSymbolName:symbol accessibilityDescription:nil];
 im=[im imageWithSymbolConfiguration:[NSImageSymbolConfiguration configurationWithPaletteColors:@[NSColor.whiteColor]]];
 CGFloat x=NSMidX(r),y=NSMidY(r);
 CGFloat scale=MIN(21/im.size.width,17/im.size.height);
 NSSize s=NSMakeSize(im.size.width*scale,im.size.height*scale);
 [im drawInRect:NSMakeRect(x-s.width/2,y-s.height/2+(i<=3?8:0),s.width,s.height)];
 if(i<=3)center(@[@"",@"Previous",@"Play / Pause",@"Next"][i],x,y-11,11,0xf2f2f5);
 else{center(@"↑",x,y+37,16,0xbcbec8);center(@"↓",x,y-37,16,0xbcbec8);}
 }
 box(NSMakeRect(b+5,7,w-2*b-10,k-11),0x292a30,14);
 center(held?(tap && CGEventTapIsEnabled(tap)?@"Pointer locked":@"Pointer unlocked"):@"Hold to lock the pointer",w/2,k/2,13,0xaaaeb9);
 if(enabled&&fingers==1){[color(0x75f4ce)setFill];[[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(px*w-6,py*h-6,12,12)]fill];}
}
@end
@interface App:NSObject<NSApplicationDelegate,NSWindowDelegate>
@property NSStatusItem *item;
@property NSWindow *window;
@property NSTextField *status;
@property NSButton *access,*test,*toggle;
@end
@implementation App
-(NSTextField*)label:(NSString*)s at:(int)y size:(int)size{
 NSTextField *l=[NSTextField labelWithString:s];l.frame=NSMakeRect(24,y,474,size+8);
 l.font=[NSFont systemFontOfSize:size weight:size>18?NSFontWeightBold:NSFontWeightRegular];
 l.textColor=color(size>18?0xffffff:0xbcbec9);[self.window.contentView addSubview:l];return l;
}
-(NSButton*)button:(NSString*)s x:(int)x y:(int)y action:(SEL)a check:(BOOL)c{
 NSButton *b=c?[NSButton checkboxWithTitle:s target:self action:a]:[NSButton buttonWithTitle:s target:self action:a];
 [b sizeToFit];[b setFrameOrigin:NSMakePoint(x,y)];[self.window.contentView addSubview:b];return b;
}
-(void)refresh{
 BOOL trust=AXIsProcessTrusted();
 if(trust)installTap();
 BOOL ready=trust && tap && CGEventTapIsEnabled(tap);
 self.status.stringValue=!connected?@"Trackpad unavailable. Reopen with a trackpad connected.":!enabled?@"Controls paused":!trust?@"Allow Accessibility to lock the pointer and send controls.":!ready?@"Pointer lock unavailable. Quit and reopen EdgePad.":practice?@"Practice mode · Media and display controls are off":@"Hold the activation key(s) to lock the pointer.";
 self.status.textColor=color(connected&&enabled&&ready?0x79e5c7:0xf1c278);
 self.access.hidden=trust;
 self.item.button.appearsDisabled=!enabled;
 self.item.button.toolTip=[@"EdgePad · " stringByAppendingString:self.status.stringValue];
}
-(void)show:(id)sender{
 [NSApp activateIgnoringOtherApps:YES];[self.window makeKeyAndOrderFront:nil];[self refresh];
}
-(BOOL)applicationShouldHandleReopen:(NSApplication*)app hasVisibleWindows:(BOOL)visible{[self show:nil];return YES;}
-(void)permission:(id)sender{
 AXIsProcessTrustedWithOptions((__bridge CFDictionaryRef)@{(__bridge NSString*)kAXTrustedCheckOptionPrompt:@YES});
 [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"]];
}
-(void)change:(NSButton*)b{
 if(b==self.test)practice=b.state==1;
 else if(b==self.toggle)enabled=b.state==1;
 else{twice=b.state==1;[NSUserDefaults.standardUserDefaults setBool:twice forKey:@"double"];}
 gesture=(Gesture){.zone=touching?Ignore:Idle};fingers=0;feedback.stringValue=@"Standby";[self refreshHold];pad.needsDisplay=YES;[self refresh];
}
-(void)refreshHold{updateHold();}
-(void)choose:(NSButton*)sender{
 unsigned bit=keys[sender.tag];
 required^=bit;
 if(!required){required=bit;sender.state=NSControlStateValueOn;return;}
 [NSUserDefaults.standardUserDefaults setInteger:required forKey:@"holdMask"];
 updateHold();
}
-(void)adjust:(NSSlider*)slider{
 if(slider.tag==1)width=slider.doubleValue;else step=slider.doubleValue;
 [NSUserDefaults.standardUserDefaults setDouble:slider.doubleValue forKey:slider.tag==1?@"width":@"step"];pad.needsDisplay=YES;
}
-(void)applicationDidFinishLaunching:(NSNotification*)note{
 NSUserDefaults *prefs=NSUserDefaults.standardUserDefaults;
 [prefs registerDefaults:@{@"width":@.10,@"step":@.055}];
 width=[prefs doubleForKey:@"width"];step=[prefs doubleForKey:@"step"];twice=[prefs boolForKey:@"double"];
 self.item=[NSStatusBar.systemStatusBar statusItemWithLength:NSSquareStatusItemLength];
 NSImage *mark=[NSImage imageNamed:@"EdgePadMenu"];
 mark.size=NSMakeSize(18,18);mark.template=YES;mark.accessibilityDescription=@"EdgePad";
 self.item.button.image=mark;
 self.item.button.target=self;self.item.button.action=@selector(show:);
 self.window=[[NSWindow alloc]initWithContentRect:NSMakeRect(0,0,520,690) styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskMiniaturizable backing:NSBackingStoreBuffered defer:NO];
 self.window.releasedWhenClosed=NO;self.window.title=@"EdgePad";self.window.titlebarAppearsTransparent=YES;
 self.window.appearance=[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];self.window.backgroundColor=color(0x17181c);[self.window center];
 NSImageView *logo=[[NSImageView alloc]initWithFrame:NSMakeRect(18,636,50,50)];
 logo.image=NSApp.applicationIconImage;[self.window.contentView addSubview:logo];
 [self label:@"EdgePad" at:644 size:25].frame=NSMakeRect(74,644,240,33);
 self.toggle=[self button:@"Enabled" x:406 y:650 action:@selector(change:) check:YES];self.toggle.state=1;
 self.status=[self label:@"" at:619 size:13];
 required=(unsigned)[prefs integerForKey:@"holdMask"];
 if(!required || required==NX_COMMANDMASK)required=keys[0]|keys[5];
 keyStatus=[self label:@"Hold to activate" at:595 size:13];
 [self label:@"Both ⌘ selected? Either works." at:595 size:12].frame=NSMakeRect(252,595,250,20);
 NSArray *names=@[@"Right ⌘",@"Right ⌥",@"Right ⌃",@"Right ⇧",@"fn",@"Left ⌘",@"Left ⌥",@"Left ⌃",@"Left ⇧"];
 NSArray *descriptions=@[@"Right Command",@"Right Option",@"Right Control",@"Right Shift",@"Function",@"Left Command",@"Left Option",@"Left Control",@"Left Shift"];
 for(int i=0;i<9;i++){
  NSButton *button=[NSButton buttonWithTitle:names[i] target:self action:@selector(choose:)];
  [button setButtonType:NSButtonTypePushOnPushOff];button.bezelStyle=NSBezelStyleRounded;
  button.tag=i;button.state=(required&keys[i])!=0;button.toolTip=descriptions[i];
  [button setAccessibilityLabel:descriptions[i]];
  button.frame=NSMakeRect(20+98*(i%5),559-32*(i/5),i==4?86:98,32);
  [self.window.contentView addSubview:button];
 }
 overlay=[[NSPanel alloc]initWithContentRect:NSMakeRect(0,0,376,238) styleMask:NSWindowStyleMaskBorderless|NSWindowStyleMaskNonactivatingPanel backing:NSBackingStoreBuffered defer:NO];
 overlay.opaque=NO;overlay.backgroundColor=NSColor.clearColor;overlay.ignoresMouseEvents=YES;
 overlay.hidesOnDeactivate=NO;overlay.level=NSStatusWindowLevel;overlay.animationBehavior=NSWindowAnimationBehaviorNone;
 overlay.collectionBehavior=NSWindowCollectionBehaviorCanJoinAllSpaces|NSWindowCollectionBehaviorFullScreenAuxiliary|NSWindowCollectionBehaviorIgnoresCycle;
 overlay.contentView=[[Pad alloc]initWithFrame:NSMakeRect(0,0,376,238)];
 pad=[[Pad alloc]initWithFrame:NSMakeRect(24,219,472,296)];[self.window.contentView addSubview:pad];
 [self label:@"Slide on the left for brightness or the right for volume." at:189 size:13];
 [self label:@"Tap along the top for playback. Use one finger." at:169 size:13];
 self.test=[self button:@"Practice mode" x:24 y:137 action:@selector(change:) check:YES];
 [self button:@"Double-tap for playback" x:187 y:137 action:@selector(change:) check:YES].state=twice;
 [self label:@"Edge width" at:101 size:13];[self label:@"Step distance" at:72 size:13];
 for(int i=1;i<=2;i++){
 NSSlider *s=[NSSlider sliderWithValue:i==1?width:step minValue:i==1?.075:.03 maxValue:i==1?.18:.10 target:self action:@selector(adjust:)];
 s.tag=i;s.frame=NSMakeRect(153,i==1?101:72,337,22);[self.window.contentView addSubview:s];
 }
 feedback=[self label:@"Standby" at:24 size:13];feedback.textColor=color(0x79e5c7);[feedback setFrameSize:NSMakeSize(165,22)];
 self.access=[self button:@"Allow Accessibility…" x:191 y:19 action:@selector(permission:) check:NO];
 [self button:@"Quit" x:432 y:19 action:@selector(quit:) check:NO];
 connected=connectPad(frame);
 NSTimer *poll=[NSTimer timerWithTimeInterval:1./40 repeats:YES block:^(NSTimer*t){updateHold();}];
 [NSRunLoop.mainRunLoop addTimer:poll forMode:NSRunLoopCommonModes];[self show:nil];
 [NSTimer scheduledTimerWithTimeInterval:1 repeats:YES block:^(NSTimer*t){[self refresh];}];
}
-(void)quit:(id)sender{[NSApp terminate:nil];}
@end
int main(){@autoreleasepool{NSApplication *a=NSApplication.sharedApplication;App *delegate=[App new];a.delegate=delegate;[a run];return 0;}}
