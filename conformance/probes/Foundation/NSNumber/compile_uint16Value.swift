// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_uint16Value(_ r: Recorder) {
    let path: KeyPath<NSNumber, UInt16> = \NSNumber.uint16Value
    _ = path
    r.record("compiled", true)
}
