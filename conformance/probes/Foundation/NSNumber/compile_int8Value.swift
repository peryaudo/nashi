// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_int8Value(_ r: Recorder) {
    let path: KeyPath<NSNumber, CChar> = \NSNumber.int8Value
    _ = path
    r.record("compiled", true)
}
