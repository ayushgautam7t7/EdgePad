#import <Cocoa/Cocoa.h>
static NSColor *rgb(int v){
 return [NSColor colorWithSRGBRed:(v>>16)/255. green:((v>>8)&255)/255. blue:(v&255)/255. alpha:1];
}
static NSBezierPath *roundBox(double x,double y,double w,double h,double r){
 return [NSBezierPath bezierPathWithRoundedRect:NSMakeRect(x,y,w,h) xRadius:r yRadius:r];
}
static void fill(NSBezierPath *p,int c){[rgb(c) setFill];[p fill];}
static void shade(NSBezierPath *p,int a,int b,int angle){
 [[[NSGradient alloc]initWithStartingColor:rgb(a) endingColor:rgb(b)]drawInBezierPath:p angle:angle];
}
static void draw(BOOL menu){
 if(menu){
  NSBezierPath *line=roundBox(56,152,912,720,170);
  line.lineWidth=94;[NSColor.blackColor setStroke];[line stroke];
  fill(roundBox(216,618,590,86,43),0);
  fill(roundBox(632,312,184,184,92),0);
  return;
 }
 NSBezierPath *tile=roundBox(100,100,824,824,188);
 [NSGraphicsContext saveGraphicsState];
 NSShadow *sh=[NSShadow new];sh.shadowOffset=NSMakeSize(0,-14);sh.shadowBlurRadius=21;sh.shadowColor=[NSColor colorWithWhite:0 alpha:.33];[sh set];fill(tile,0x122039);
 [NSGraphicsContext restoreGraphicsState];
 shade(tile,0x30507b,0x071125,-65);
 [NSGraphicsContext saveGraphicsState];[tile addClip];
 [[[NSGradient alloc]initWithStartingColor:rgb(0x19365e) endingColor:rgb(0x0a142b)]drawInBezierPath:roundBox(104,104,816,816,185) angle:-60];
 [NSGraphicsContext restoreGraphicsState];
 NSBezierPath *ring=roundBox(190,247,644,530,122);
 [ring appendBezierPath:roundBox(246,303,532,418,72)];
 ring.windingRule=NSWindingRuleEvenOdd;
 shade(ring,0x80ffda,0x3985ff,-51);
 for(int i=0;i<3;i++)fill(roundBox(300+i*150,598,124,49,24.5),i==0?0x7bf6e1:i==1?0x68ddf4:0x62bffc);
 shade(roundBox(648,345,58,198,29),0x163263,0x53e7ef,90);
 [NSGraphicsContext saveGraphicsState];
 sh.shadowOffset=NSZeroSize;sh.shadowBlurRadius=26;sh.shadowColor=[rgb(0x61f1ff) colorWithAlphaComponent:.7];[sh set];
 fill(roundBox(612,428,130,130,65),0xffffff);
 [NSGraphicsContext restoreGraphicsState];
}
int main(int argc,char **argv){@autoreleasepool{
 int size=atoi(argv[1]);
 NSBitmapImageRep *rep=[[NSBitmapImageRep alloc]initWithBitmapDataPlanes:NULL pixelsWide:size pixelsHigh:size bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
 NSGraphicsContext.currentContext=[NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
 NSAffineTransform *scale=[NSAffineTransform transform];[scale scaleBy:size/1024.];[scale concat];draw(argc>3);
 return ![[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}]writeToFile:@(argv[2]) atomically:YES];
}}
