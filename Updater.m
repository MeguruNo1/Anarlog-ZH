#import <Cocoa/Cocoa.h>
#import <Sparkle/Sparkle.h>
#import <CoreAudio/CoreAudio.h>
#import <sqlite3.h>
#import <unistd.h>

static BOOL usingInput(void) {
    AudioObjectPropertyAddress addr = { kAudioHardwarePropertyTranslatePIDToProcessObject,
        kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMain };
    pid_t pid = getpid();
    AudioObjectID obj = kAudioObjectUnknown;
    UInt32 n = sizeof(obj);
    if (AudioObjectGetPropertyData(kAudioObjectSystemObject,&addr,sizeof(pid),&pid,&n,&obj) != noErr) return YES;
    if (obj == kAudioObjectUnknown) return NO;
    addr.mSelector = kAudioProcessPropertyIsRunningInput;
    UInt32 active = 0;
    return AudioObjectGetPropertyData(obj,&addr,0,NULL,&n,&active) != noErr || active;
}
static BOOL backup(void) {
    NSString *root = [NSHomeDirectory() stringByAppendingPathComponent:@".anarlog-gpui-sandbox"];
    NSString *db = [root stringByAppendingPathComponent:@"library.sqlite"];
    NSString *folder = [root stringByAppendingPathComponent:@"backups"];
    NSFileManager *fm = NSFileManager.defaultManager;
    if (![fm fileExistsAtPath:db]) return YES;
    if (![fm createDirectoryAtPath:folder withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions:@0700} error:NULL]) return NO;
    NSString *dest = [folder stringByAppendingPathComponent:[NSUUID.UUID.UUIDString stringByAppendingString:@".sqlite"]];
    sqlite3 *src=NULL,*dst=NULL;
    BOOL ok=NO;
    if (sqlite3_open_v2(db.fileSystemRepresentation,&src,SQLITE_OPEN_READONLY,NULL)==SQLITE_OK &&
        sqlite3_open(dest.fileSystemRepresentation,&dst)==SQLITE_OK) {
        sqlite3_backup *b=sqlite3_backup_init(dst,"main",src,"main");
        if (b) {
            int code=sqlite3_backup_step(b,-1);
            ok=sqlite3_backup_finish(b)==SQLITE_OK && code==SQLITE_DONE;
        }
    }
    sqlite3_close(src); sqlite3_close(dst);
    return ok;
}

@interface AnarlogZHUpdater : NSObject<SPUUpdaterDelegate>
@end
@implementation AnarlogZHUpdater
static SPUStandardUpdaterController *controller;
static AnarlogZHUpdater *delegate;
+ (void)startWithManualCheck:(BOOL)manual {
    if (!controller) {
        delegate=[self new];
        controller=[[SPUStandardUpdaterController alloc] initWithStartingUpdater:YES updaterDelegate:delegate userDriverDelegate:nil];
    }
    if (manual) [controller checkForUpdates:nil];
}
- (BOOL)updater:(SPUUpdater *)updater shouldProceedWithUpdate:(SUAppcastItem *)item updateCheck:(SPUUpdateCheck)check error:(NSError **)error {
    BOOL busy=usingInput();
    if (!busy && backup()) return YES;
    if (error) *error=[NSError errorWithDomain:@"AnarlogZH" code:1 userInfo:@{NSLocalizedDescriptionKey: busy ? @"请先结束录音，再更新。" : @"备份数据库失败，已暂停更新。"}];
    return NO;
}
- (BOOL)updaterShouldRelaunchApplication:(SPUUpdater *)updater { return !usingInput(); }
@end
