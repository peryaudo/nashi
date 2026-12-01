// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_floatValue(_ r: Recorder) {
    let path: KeyPath<NSString, Float> = \NSString.floatValue
    _ = path
    r.record("compiled", true)
}
