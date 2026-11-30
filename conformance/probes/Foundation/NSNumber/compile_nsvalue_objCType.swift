// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_objCType(_ r: Recorder) {
    let path: KeyPath<NSValue, UnsafePointer<CChar>> = \NSValue.objCType
    _ = path
    r.record("compiled", true)
}
