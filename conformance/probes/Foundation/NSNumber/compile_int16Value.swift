// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_int16Value(_ r: Recorder) {
    let path: KeyPath<NSNumber, Int16> = \NSNumber.int16Value
    _ = path
    r.record("compiled", true)
}
