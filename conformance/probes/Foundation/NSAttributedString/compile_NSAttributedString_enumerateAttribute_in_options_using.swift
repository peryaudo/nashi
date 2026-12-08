// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.enumerateAttribute(_:in:options:using:) and its default options: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_enumerateAttribute_in_options_using(_ r: Recorder) {
    let f: (NSAttributedString) -> (NSAttributedString.Key, NSRange, NSAttributedString.EnumerationOptions, (Any?, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = NSAttributedString.enumerateAttribute(_:in:options:using:)
    let g: (NSAttributedString) -> Void = { $0.enumerateAttribute(NSAttributedString.Key("k"), in: NSRange(location: 0, length: 0)) { _, _, _ in } }
    _ = (f, g)
    r.record("compiled", true)
}
