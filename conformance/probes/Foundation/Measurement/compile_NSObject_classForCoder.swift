// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.classForCoder: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_NSObject_classForCoder(_ r: Recorder) {
    let k: KeyPath<NSObject, AnyClass> = \.classForCoder
    _ = k
    r.record("compiled", true)
}
