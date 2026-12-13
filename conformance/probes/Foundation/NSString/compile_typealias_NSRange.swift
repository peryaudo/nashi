// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_typealias_NSRange(_ r: Recorder) {
    let type: NSRange.Type = NSRange.self
    _ = type
    r.record("compiled", true)
}
