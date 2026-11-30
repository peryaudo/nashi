// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_nsvalue_rangeValue(_ r: Recorder) {
    let path: KeyPath<NSValue, NSRange> = \NSValue.rangeValue
    _ = path
    r.record("compiled", true)
}
