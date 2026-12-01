// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_intValue(_ r: Recorder) {
    let path: KeyPath<NSString, Int32> = \NSString.intValue
    _ = path
    r.record("compiled", true)
}
