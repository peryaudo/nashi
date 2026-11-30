// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_intValue(_ r: Recorder) {
    let path: KeyPath<NSNumber, Int> = \NSNumber.intValue
    _ = path
    r.record("compiled", true)
}
