// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_int64Value(_ r: Recorder) {
    let path: KeyPath<NSNumber, Int64> = \NSNumber.int64Value
    _ = path
    r.record("compiled", true)
}
