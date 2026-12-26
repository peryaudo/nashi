// SPDX-License-Identifier: Apache-2.0

// docs/spec/CoreText/ParagraphStyles.md.

// The conversions between Core Text's and UIKit's alignments are here, where both types are known.
import CoreText
internal import NashiRuntime

extension CTTextAlignment {
    public init(_ nsTextAlignment: NSTextAlignment) {
        nashiUnimplemented("CTTextAlignment.init(_:)")
    }
}

extension NSTextAlignment {
    public init(_ ctTextAlignment: CTTextAlignment) {
        nashiUnimplemented("NSTextAlignment.init(_:)")
    }
}
