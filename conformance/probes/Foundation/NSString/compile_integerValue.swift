// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_integerValue(_ r: Recorder) {
    let path: KeyPath<NSString, Int> = \NSString.integerValue
    _ = path
    r.record("compiled", true)
}
