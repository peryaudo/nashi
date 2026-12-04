// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.enumerateKeysAndObjects(options:using:) and its default options: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_enumerateKeysAndObjects_options_using(_ r: Recorder) {
    let f: (NSDictionary) -> (NSEnumerationOptions, (Any, Any, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = NSDictionary.enumerateKeysAndObjects(options:using:)
    let g: (NSDictionary) -> Void = { $0.enumerateKeysAndObjects(using: { _, _, _ in }) }
    _ = (f, g)
    r.record("compiled", true)
}
