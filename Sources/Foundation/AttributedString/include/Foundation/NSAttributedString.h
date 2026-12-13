// SPDX-License-Identifier: Apache-2.0
// The string-backed key of NSAttributedString (docs/spec/Foundation/NSAttributedString.md,
// K1-K3, U38-U40). Swift exposes it under NSAttributedString.Key.

#ifndef _FOUNDATION_NSATTRIBUTEDSTRING_H_
#define _FOUNDATION_NSATTRIBUTEDSTRING_H_

#include <Foundation/NSString.h>

#if defined(__OBJC__)
typedef NSString *NSAttributedStringKey __attribute__((swift_newtype(struct), swift_private));
#endif

#endif
