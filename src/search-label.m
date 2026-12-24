// The empty search field says "Search" instead of "Search or Ask".
#import "patch.h"

static NSString *(*original)(id, SEL, NSString *, NSString *, NSString *);

static NSString *localized(id self, SEL cmd, NSString *key, NSString *value, NSString *table) {
    NSString *text = original(self, cmd, key, value, table);
    return [text isEqualToString:@"Search or Ask"] ? @"Search" : text;
}

void SPInstallSearchLabel(void) {
    if (SPHook(NSBundle.class, @selector(localizedStringForKey:value:table:), "@40@0:8@16@24@32", (IMP)localized, (IMP *)&original))
        os_log(SPLog(), "search-label installed");
}
