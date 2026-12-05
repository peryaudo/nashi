// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.enumerateObjects(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_enumerateObjects(_ r: Recorder) {
    let f: (NSArray) -> ((Any, Int, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = NSArray.enumerateObjects(_:)
    _ = f
    r.record("compiled", true)
}
