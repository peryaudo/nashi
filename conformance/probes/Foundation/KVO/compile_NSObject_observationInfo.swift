// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.observationInfo: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_observationInfo(_ r: Recorder) {
    let get: (NSObject) -> UnsafeMutableRawPointer? = { $0.observationInfo }
    let set: (NSObject, UnsafeMutableRawPointer?) -> Void = { $0.observationInfo = $1 }
    _ = (get, set)
    r.record("compiled", true)
}
