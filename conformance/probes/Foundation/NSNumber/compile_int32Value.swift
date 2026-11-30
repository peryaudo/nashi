// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_int32Value(_ r: Recorder) {
    let path: KeyPath<NSNumber, Int32> = \NSNumber.int32Value
    _ = path
    r.record("compiled", true)
}
