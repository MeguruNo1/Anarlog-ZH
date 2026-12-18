from pathlib import Path
import json,sys,subprocess,re
from translate import validate
root=Path('upstream/apps/desktop-gpui')
subprocess.run(['git','apply','--check',str(Path('ui.patch').resolve())],cwd='upstream',check=True)
subprocess.run(['git','apply',str(Path('ui.patch').resolve())],cwd='upstream',check=True)
def edit(file,old,new):
 p=root/'src'/file
 s=p.read_text()
 if s.count(old)!=1:raise ValueError(file+' changed: '+old)
 p.write_text(s.replace(old,new))
edit('native_events.rs','MenuItem::action(state.update.0.clone(), CheckUpdate).disabled(!state.update.1)', 'MenuItem::action(tr("Check for Updates…"), CheckUpdate)')
edit('native_events.rs','events.send(NativeEvent::Action(TrayAction::CheckUpdate))','if !zh_update(true) { events.send(NativeEvent::Action(TrayAction::CheckUpdate)) }')
edit('native_events.rs','pub fn app_menus(','''pub fn zh_update(manual: bool) -> bool {
    use objc2::{class,msg_send,runtime::AnyObject};
    // Only called on the UI thread. Load our bundled updater, never a remote path.
    unsafe {
        let main: *mut AnyObject = msg_send![class!(NSBundle), mainBundle];
        let frameworks: *mut AnyObject = msg_send![main, privateFrameworksPath];
        if frameworks.is_null() { return false; }
        let name: *mut AnyObject = msg_send![class!(NSString), stringWithUTF8String: c"AnarlogUpdater.bundle".as_ptr()];
        let path: *mut AnyObject = msg_send![frameworks, stringByAppendingPathComponent:name];
        let bundle: *mut AnyObject = msg_send![class!(NSBundle), bundleWithPath:path];
        if bundle.is_null() { return false; }
        let cls: *mut AnyObject = msg_send![bundle, principalClass];
        if cls.is_null() { return false; }
        let _: () = msg_send![cls, startWithManualCheck: objc2::runtime::Bool::new(manual)];
    }
    true
}

pub fn app_menus(''')
edit('main.rs','application.run(move |cx| {','application.run(move |cx| {\n        if std::env::args().len()==1 { desktop_gpui::native_events::zh_update(false); }')
d=json.loads(Path('zh.json').read_text())
p=root/'locales/zh/messages.po'
header=p.read_text().split('\n\n')[0]
out=[header]
for k,v in d.items():
 validate(k,v)
 out.append('msgid '+json.dumps(k,ensure_ascii=False)+'\nmsgstr '+json.dumps(v,ensure_ascii=False))
p.write_text('\n\n'.join(out)+'\n')
print(len(d),'validated')
