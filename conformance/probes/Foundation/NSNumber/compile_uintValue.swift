// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_uintValue(_ r: Recorder) {
    let path: KeyPath<NSNumber, UInt> = \NSNumber.uintValue
    _ = path
    r.record("compiled", true)
}
