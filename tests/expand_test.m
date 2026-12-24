// The rewrite on its own: what changes, and what must stay exactly as typed.
#import "../src/expand.h"

int main(void) {
    NSDictionary *cases = @{
        @"30K usd cny": @"30000 usd cny",      @"30k usd cad": @"30000 usd cad",
        @"5B cad cny": @"5000000000 cad cny",  @"1.5m usd to cny": @"1500000 usd to cny",
        @"30 K USD in CNY": @"30000 USD in CNY", @"2T jpy usd": @"2000000000000 jpy usd",
        @"1,250.5k usd cny": @"1250500 usd cny", @".5m usd cny": @"500000 usd cny",
        @" 30K  usd  cny ": @"30000 usd cny",  @"0.0001k usd cny": @"0.1 usd cny",
    };
    NSArray *untouched = @[@"30 usd cny", @"300 K to C", @"5 m to ft", @"5 mb to gb", @"30K", @"30K usd",
        @"30K usd cn", @"30K usd xyz", @"5 m usd", @"30K to usd cny", @"1,2,3k usd cny", @"1.2.3k usd cny",
        @"30Kg usd cny", @"30K usd cny eur", @"-30K usd cny", @"safari", @"", @"5 t oz lb", @"30K usd cny to"];
    int failures = 0;
    for (NSString *q in cases) if (![SPExpand(q) isEqual:cases[q]]) {
        printf("FAIL %s -> %s, want %s\n", q.UTF8String, SPExpand(q).UTF8String, [cases[q] UTF8String]); failures++; }
    for (NSString *q in untouched) if (![SPExpand(q) isEqual:q]) {
        printf("FAIL %s changed to %s\n", q.UTF8String, SPExpand(q).UTF8String); failures++; }
    printf("expand: %lu cases, %d failures\n", cases.count + untouched.count, failures);
    return failures != 0;
}
