// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.enumerateObjects(options:using:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_enumerateObjects_options_using(_ r: Recorder) {
    let f: (NSArray) -> (NSEnumerationOptions, (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = NSArray.enumerateObjects(options:using:)
    let g: (NSArray) -> Void = { $0.enumerateObjects(options: [], using: { _, _, _ in }) }
    _ = (f, g)
    r.record("compiled", true)
}
