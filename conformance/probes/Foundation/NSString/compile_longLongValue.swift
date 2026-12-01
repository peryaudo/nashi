// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_longLongValue(_ r: Recorder) {
    let path: KeyPath<NSString, Int64> = \NSString.longLongValue
    _ = path
    r.record("compiled", true)
}
