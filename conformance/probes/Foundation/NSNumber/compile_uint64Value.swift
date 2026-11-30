// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_uint64Value(_ r: Recorder) {
    let path: KeyPath<NSNumber, UInt64> = \NSNumber.uint64Value
    _ = path
    r.record("compiled", true)
}
