// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.enumerateBytes(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_enumerateBytes(_ r: Recorder) {
    let f: (NSData) -> Void = {
        $0.enumerateBytes { (_: UnsafeRawPointer, _: NSRange, _: UnsafeMutablePointer<ObjCBool>) in }
    }
    _ = f
    r.record("compiled", true)
}
