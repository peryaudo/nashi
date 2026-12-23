// SPDX-License-Identifier: Apache-2.0
// The Core Foundation dictionary type, toll-free bridged with NSDictionary
// (https://developer.apple.com/documentation/corefoundation/cfdictionary). A reference and the
// Foundation object made from it are one object. The class is Foundation's, which lies above this
// module. Swift code takes the type of a literal cast to it from NSDictionary's bridge to
// Dictionary.

#ifndef NASHI_CFDICTIONARY_H
#define NASHI_CFDICTIONARY_H

typedef const struct __attribute__((objc_bridge(NSDictionary))) __CFDictionary *CFDictionaryRef __attribute__((swift_attr("@Sendable")));

#endif
