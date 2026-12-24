// "30K usd cny": expands K/M/B/T before Apple's parser runs, in +[Calculate evaluate:options:resultHandler:].
#import <dlfcn.h>
#import "expand.h"
#import "patch.h"

static id (*original)(id, SEL, NSString *, NSDictionary *, id);

static id evaluate(id self, SEL cmd, NSString *query, NSDictionary *options, id handler) {
    return original(self, cmd, SPExpand(query), options, handler);
}

void SPInstallSuffixes(void) {
    dlopen("/System/Library/PrivateFrameworks/Calculate.framework/Calculate", RTLD_NOW);
    Class calculate = objc_getClass("Calculate");
    if (SPHook(calculate ? object_getClass(calculate) : Nil, sel_registerName("evaluate:options:resultHandler:"),
               "@40@0:8@16@24@?32", (IMP)evaluate, (IMP *)&original))
        os_log(SPLog(), "suffixes installed");
}
