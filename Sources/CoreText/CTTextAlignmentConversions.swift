// SPDX-License-Identifier: Apache-2.0

// docs/spec/CoreText/ParagraphStyles.md.

// UIKit is built below Core Text, so the conversions between the two alignments are here.
#if canImport(UIKit)
public import UIKit
internal import NashiRuntime

private let alignments: [(NSTextAlignment, CTTextAlignment)] = [
    (.left, .left), (.center, .center), (.right, .right), (.justified, .justified), (.natural, .natural),
]

extension CTTextAlignment {
    public init(_ nsTextAlignment: NSTextAlignment) {
        guard let found = alignments.first(where: { $0.0 == nsTextAlignment }) else {
            nashiUnimplemented("CTTextAlignment.init(_:)")
        }
        self = found.1
    }
}

extension NSTextAlignment {
    public init(_ ctTextAlignment: CTTextAlignment) {
        guard let found = alignments.first(where: { $0.1 == ctTextAlignment }) else {
            nashiUnimplemented("NSTextAlignment.init(_:)")
        }
        self = found.0
    }
}
#endif
