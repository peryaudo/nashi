// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_boolValue(_ r: Recorder) {
    let path: KeyPath<NSNumber, Bool> = \NSNumber.boolValue
    _ = path
    r.record("compiled", true)
}
