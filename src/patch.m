// Loaded into Siri AI (com.apple.campo), which owns the macOS search bar. Installs the features named in
// GAFFER, a comma-separated list that launch.sh sets from the switches.
#import "patch.h"

os_log_t SPLog(void) {
    static os_log_t log;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ log = os_log_create("io.noahhuang.gaffer", "patch"); });
    return log;
}

BOOL SPHook(Class cls, SEL sel, const char *types, IMP replacement, IMP *original) {
    Method m = cls ? class_getInstanceMethod(cls, sel) : NULL;
    const char *found = m ? method_getTypeEncoding(m) : NULL;
    if (!found || strcmp(found, types) != 0) {
        os_log_error(SPLog(), "%{public}s is %{public}s, not hooked", sel_getName(sel), found ?: "missing");
        return NO;
    }
    *original = method_getImplementation(m);
    method_setImplementation(m, replacement);
    return YES;
}

__attribute__((constructor)) static void start(void) {
    const char *wanted = getenv("GAFFER");
    NSArray<NSString *> *features = [@(wanted ?: "") componentsSeparatedByString:@","];
    unsetenv("DYLD_INSERT_LIBRARIES");  // Siri AI's own children do not get the library.
    unsetenv("GAFFER");
    if ([features containsObject:@"search-label"]) SPInstallSearchLabel();  // before the search field is made
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([features containsObject:@"suffixes"]) SPInstallSuffixes();
    });
}
