// Runs Apple's own Spotlight calculator query (SPKCalculatorQuery), the class the search bar uses, and prints
// one result line per argument. Run with bin/gaffer.dylib in DYLD_INSERT_LIBRARIES to test the patch.
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/message.h>

static void wait_until(BOOL (^done)(void), double seconds) {
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow:seconds];
    while (!done() && end.timeIntervalSinceNow > 0)
        [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.02]];
}

static NSString *get(id object, NSString *key) {
    @try { return [[object valueForKey:key] description]; } @catch (id e) { return nil; }
}

int main(int argc, char **argv) {
    dlopen("/System/Library/PrivateFrameworks/Spotlight.framework/Spotlight", RTLD_NOW);
    // Live exchange rates, as a long-running Siri AI already has them.
    id cache = ((id (*)(id, SEL))objc_msgSend)(NSClassFromString(@"Calculate.StocksKitCurrencyCache"), NSSelectorFromString(@"shared"));
    ((BOOL (*)(id, SEL))objc_msgSend)(cache, NSSelectorFromString(@"refreshSynchronously"));
    wait_until(^{ return NO; }, 0.2);
    Class Query = NSClassFromString(@"SPKCalculatorQuery");
    for (int i = 1; i < argc; i++) {
        id query = ((id (*)(id, SEL, id, NSUInteger, NSUInteger, id))objc_msgSend)([Query alloc],
            NSSelectorFromString(@"initWithUserQuery:queryGroupId:options:queryContext:"), @(argv[i]), i, 0, nil);
        __block BOOL answered = NO;
        ((void (*)(id, SEL, id))objc_msgSend)(query, NSSelectorFromString(@"setClientResponseHandler:"), ^(__unused id response) { answered = YES; });
        ((void (*)(id, SEL))objc_msgSend)(query, NSSelectorFromString(@"start"));
        wait_until(^{ return (BOOL)(answered || [[query valueForKey:@"results"] count] > 0); }, 3);
        id result = [[query valueForKey:@"results"] firstObject];
        printf("%s\n", [NSString stringWithFormat:@"%@ [%@]", get(result, @"displayName"), get(result, @"sectionHeader")].UTF8String);
    }
}
