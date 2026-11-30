// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_compile_uint32Value(_ r: Recorder) {
    let path: KeyPath<NSNumber, UInt32> = \NSNumber.uint32Value
    _ = path
    r.record("compiled", true)
}
