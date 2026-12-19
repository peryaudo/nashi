// SPDX-License-Identifier: Apache-2.0
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <stdlib.h>

static Class nashiFixtureProtocolClass(void) {
    Class type = NSClassFromString(@"NashiFixtureProtocol");
    if (!type) abort();
    return type;
}
extern void nashiStartScenarioCapture(void);

static void configureFixtures(NSURLSessionConfiguration *config) {
    config.protocolClasses = @[nashiFixtureProtocolClass()];
}

static Method requiredClassMethod(Class type, SEL selector) {
    Method method = class_getClassMethod(type, selector);
    if (!method) abort();
    return method;
}

static void interceptSessionCreation(void) {
    SEL selector = @selector(sessionWithConfiguration:);
    Method method = requiredClassMethod(NSURLSession.class, selector);
    IMP original = method_getImplementation(method);
    method_setImplementation(method, imp_implementationWithBlock(^NSURLSession *(id receiver, NSURLSessionConfiguration *config) {
        configureFixtures(config);
        return ((NSURLSession *(*)(id, SEL, NSURLSessionConfiguration *))original)(receiver, selector, config);
    }));

    SEL delegateSelector = @selector(sessionWithConfiguration:delegate:delegateQueue:);
    Method delegateMethod = requiredClassMethod(NSURLSession.class, delegateSelector);
    IMP delegateOriginal = method_getImplementation(delegateMethod);
    method_setImplementation(delegateMethod, imp_implementationWithBlock(
        ^NSURLSession *(id receiver, NSURLSessionConfiguration *config, id delegate, NSOperationQueue *queue) {
            configureFixtures(config);
            return ((NSURLSession *(*)(id, SEL, NSURLSessionConfiguration *, id, NSOperationQueue *))
                    delegateOriginal)(receiver, delegateSelector, config, delegate, queue);
        }));
}

__attribute__((constructor)) static void installScenario(void) {
    // This process is the application under UI control, not the unit test host.
    if (unsetenv("XCTestConfigurationFilePath") != 0) abort();
    for (NSString *name in @[@"defaultSessionConfiguration", @"ephemeralSessionConfiguration"]) {
        SEL selector = NSSelectorFromString(name);
        Method method = requiredClassMethod(NSURLSessionConfiguration.class, selector);
        IMP original = method_getImplementation(method);
        method_setImplementation(method, imp_implementationWithBlock(^id(id receiver) {
            NSURLSessionConfiguration *config =
                ((NSURLSessionConfiguration *(*)(id, SEL))original)(receiver, selector);
            configureFixtures(config);
            return config;
        }));
    }
    interceptSessionCreation();
    [NSURLProtocol registerClass:nashiFixtureProtocolClass()];
    nashiStartScenarioCapture();
}
