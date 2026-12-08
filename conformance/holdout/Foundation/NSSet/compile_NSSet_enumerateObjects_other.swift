// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.enumerateObjects(_:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_enumerateObjects_other(_ r: Recorder) {
    NSSet().enumerateObjects { (_: Any, _: UnsafeMutablePointer<ObjCBool>) in }
    r.record("compiled", true)
}
