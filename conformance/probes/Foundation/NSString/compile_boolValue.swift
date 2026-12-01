// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_boolValue(_ r: Recorder) {
    let path: KeyPath<NSString, Bool> = \NSString.boolValue
    _ = path
    r.record("compiled", true)
}
