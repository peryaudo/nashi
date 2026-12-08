// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.enumerateAttributes(in:options:using:) and its default options: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_enumerateAttributes_in_options_using(_ r: Recorder) {
    let f: (NSAttributedString) -> (NSRange, NSAttributedString.EnumerationOptions, ([NSAttributedString.Key: Any], NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = NSAttributedString.enumerateAttributes(in:options:using:)
    let g: (NSAttributedString) -> Void = { $0.enumerateAttributes(in: NSRange(location: 0, length: 0)) { _, _, _ in } }
    _ = (f, g)
    r.record("compiled", true)
}
