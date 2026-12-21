// SPDX-License-Identifier: Apache-2.0
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <stdlib.h>
#include <fcntl.h>
#include <stdio.h>
#include <unistd.h>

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
    const char *exchange = getenv("NASHI_SCENARIO_EXCHANGE");
    if (exchange) {
        if (getenv("NASHI_SCENARIO_LOGS")) {
            NSString *stdoutPath = [@(exchange) stringByAppendingPathComponent:@"app-stdout.txt"];
            int stdoutFD = open(stdoutPath.fileSystemRepresentation, O_WRONLY | O_CREAT | O_APPEND, 0600);
            if (stdoutFD < 0 || dup2(stdoutFD, STDOUT_FILENO) < 0) abort();
            if (stdoutFD != STDOUT_FILENO && close(stdoutFD) < 0) abort();
            if (setvbuf(stdout, NULL, _IOLBF, 0) != 0) abort();
        }
        NSString *path = [@(exchange) stringByAppendingPathComponent:@"app-stderr.txt"];
        int fd = open(path.fileSystemRepresentation, O_WRONLY | O_CREAT | O_APPEND, 0600);
        if (fd < 0) {
            perror("Opening scenario standard error file");
        } else {
            if (dup2(fd, STDERR_FILENO) < 0) perror("Redirecting scenario standard error");
            if (fd != STDERR_FILENO && close(fd) < 0) perror("Closing scenario standard error file");
        }
    }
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
