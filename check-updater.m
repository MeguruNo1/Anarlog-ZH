#import <Cocoa/Cocoa.h>
int main(int argc, char **argv) {
  @autoreleasepool {
    NSString *path = [NSString stringWithUTF8String:argv[1]];
    NSBundle *b = [NSBundle bundleWithPath:path];
    NSError *error=nil;
    if (![b loadAndReturnError:&error] || ![b.principalClass respondsToSelector:@selector(startWithManualCheck:)]) {
        NSLog(@"Updater unavailable: %@",error);return 1;
    }
    NSLog(@"Loaded %@",b.principalClass);
  }
}
