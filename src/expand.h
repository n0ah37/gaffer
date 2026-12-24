// Turns "30K usd cny" into "30000 usd cny". Returns the input unchanged unless it is
// <number><K|M|B|T> <currency code> [to|in] <currency code>, so "300 K to C" and "5 m to ft" stay Apple's.
#import <Foundation/Foundation.h>

static NSString *SPExpand(NSString *query) {
    static NSRegularExpression *re;
    static NSSet<NSString *> *codes;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        re = [NSRegularExpression regularExpressionWithPattern:
              @"^\\s*((?:\\d{1,3}(?:,\\d{3})+|\\d+)(?:\\.\\d+)?|\\.\\d+)\\s*([KMBT])\\s+([A-Z]{3})\\s+(?:(TO|IN)\\s+)?([A-Z]{3})\\s*$"
              options:NSRegularExpressionCaseInsensitive error:nil];
        codes = [NSSet setWithArray:NSLocale.commonISOCurrencyCodes];
    });
    if (![query isKindOfClass:NSString.class] || query.length > 64) return query;
    NSTextCheckingResult *m = [re firstMatchInString:query options:0 range:NSMakeRange(0, query.length)];
    if (!m) return query;
    NSString *(^group)(NSUInteger) = ^NSString *(NSUInteger i) {
        NSRange r = [m rangeAtIndex:i];
        return r.location == NSNotFound ? nil : [query substringWithRange:r];
    };
    NSString *from = group(3), *to = group(5), *joiner = group(4);
    if (![codes containsObject:from.uppercaseString] || ![codes containsObject:to.uppercaseString]) return query;

    short power = [@{@"K": @3, @"M": @6, @"B": @9, @"T": @12}[group(2).uppercaseString] shortValue];
    NSString *digits = [group(1) stringByReplacingOccurrencesOfString:@"," withString:@""];
    NSDecimalNumber *n = [NSDecimalNumber decimalNumberWithString:digits
                                                          locale:@{NSLocaleDecimalSeparator: @"."}];
    if ([n isEqual:NSDecimalNumber.notANumber]) return query;
    n = [n decimalNumberByMultiplyingByPowerOf10:power];
    NSString *plain = [n descriptionWithLocale:@{NSLocaleDecimalSeparator: @"."}];
    return joiner ? [NSString stringWithFormat:@"%@ %@ %@ %@", plain, from, joiner, to]
                  : [NSString stringWithFormat:@"%@ %@ %@", plain, from, to];
}
