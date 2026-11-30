// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_doubleValue(_ r: Recorder) {
    let path: KeyPath<NSNumber, Double> = \NSNumber.doubleValue
    _ = path
    r.record("compiled", true)
}
