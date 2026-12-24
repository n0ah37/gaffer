// Shared by the features. Each one hooks only what it can recognise and otherwise leaves Siri AI as Apple ships it.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <os/log.h>

os_log_t SPLog(void);

/// Replaces a method if its type encoding is the one the feature was written against. The original is
/// stored before the replacement goes live. Returns NO, changing nothing, when the method is missing or different.
BOOL SPHook(Class cls, SEL sel, const char *types, IMP replacement, IMP *original);

void SPInstallSuffixes(void);
void SPInstallSearchLabel(void);
