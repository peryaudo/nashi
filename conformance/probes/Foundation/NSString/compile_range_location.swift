// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_range_location(_ r: Recorder) {
    let path: WritableKeyPath<NSRange, Int> = \NSRange.location
    _ = path
    r.record("compiled", true)
}
