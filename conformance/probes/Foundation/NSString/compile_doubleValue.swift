// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_doubleValue(_ r: Recorder) {
    let path: KeyPath<NSString, Double> = \NSString.doubleValue
    _ = path
    r.record("compiled", true)
}
