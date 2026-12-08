// SPDX-License-Identifier: Apache-2.0
// The enumeration Formatter.Context, from
// https://developer.apple.com/documentation/foundation/formatter/context and the pages of its
// six cases and of init(rawValue:) (docs/spec/Foundation/DateFormatter.md, "Declarations").
// The pages give no raw value of a case, so the enumeration conforms to RawRepresentable by
// hand and both of its members wait for the implementer.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension Formatter {
    public enum Context: RawRepresentable, Sendable {
        case unknown
        case dynamic
        case standalone
        case listItem
        case beginningOfSentence
        case middleOfSentence

        public init?(rawValue: Int) {
            nashiUnimplemented("Formatter.Context.init(rawValue:)")
        }

        public var rawValue: Int {
            nashiUnimplemented("Formatter.Context.rawValue")
        }
    }
}
