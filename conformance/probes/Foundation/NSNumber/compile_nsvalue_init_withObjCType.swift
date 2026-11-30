// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_init_withObjCType(_ r: Recorder) {
    let f: (UnsafeRawPointer, UnsafePointer<CChar>) -> NSValue = NSValue.init(_:withObjCType:)
    _ = f
    r.record("compiled", true)
}
