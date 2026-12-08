// SPDX-License-Identifier: Apache-2.0
// The initializer of the string class from a literal,
// https://developer.apple.com/documentation/foundation/nsstring/init(stringliteral:).

import FoundationEssentials
internal import NashiRuntime

extension NSString: ExpressibleByStringLiteral {
    @nonobjc
    public required convenience init(stringLiteral value: StaticString) {
        self.init(string: value.description)
    }
}
