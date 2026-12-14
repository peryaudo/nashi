// SPDX-License-Identifier: Apache-2.0
// Raw values and open enum behavior from docs/spec/Foundation/URLCredential.md (U-K1).

#ifndef NASHI_NSURLCREDENTIALPERSISTENCE_H
#define NASHI_NSURLCREDENTIALPERSISTENCE_H

#include <Foundation/NSObject.h>

typedef enum __attribute__((enum_extensibility(open), swift_private))
    NSURLCredentialPersistence : NSUInteger NSURLCredentialPersistence;
enum NSURLCredentialPersistence : NSUInteger {
    NSURLCredentialPersistenceNone __attribute__((swift_name("none"))) = 0,
    NSURLCredentialPersistenceForSession __attribute__((swift_name("forSession"))) = 1,
    NSURLCredentialPersistencePermanent __attribute__((swift_name("permanent"))) = 2,
    NSURLCredentialPersistenceSynchronizable __attribute__((swift_name("synchronizable"), availability(ios, introduced=6.0))) = 3,
};

#endif
