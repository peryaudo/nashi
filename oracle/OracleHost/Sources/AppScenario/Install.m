// SPDX-License-Identifier: Apache-2.0
#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static Class nashiFixtureProtocolClass(void) {
    Class type = NSClassFromString(@"NashiFixtureProtocol");
    if (!type) abort();
    return type;
}
extern void nashiStartScenarioCapture(void);

static NSURLSessionConfiguration *fixtureConfiguration(id receiver, SEL selector,
                                                         IMP original) {
    NSURLSessionConfiguration *config =
        ((NSURLSessionConfiguration *(*)(id, SEL))original)(receiver, selector);
    config.protocolClasses = @[nashiFixtureProtocolClass()];
    return config;
}

__attribute__((constructor)) static void installScenario(void) {
    for (NSString *name in @[@"defaultSessionConfiguration", @"ephemeralSessionConfiguration"]) {
        SEL selector = NSSelectorFromString(name);
        Method method = class_getClassMethod(NSURLSessionConfiguration.class, selector);
        if (!method) abort();
        IMP original = method_getImplementation(method);
        method_setImplementation(method, imp_implementationWithBlock(^id(id receiver) {
            return fixtureConfiguration(receiver, selector, original);
        }));
    }
    [NSURLProtocol registerClass:nashiFixtureProtocolClass()];
    nashiStartScenarioCapture();
}
