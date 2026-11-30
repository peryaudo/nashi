// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_floatValue(_ r: Recorder) {
    let path: KeyPath<NSNumber, Float> = \NSNumber.floatValue
    _ = path
    r.record("compiled", true)
}
