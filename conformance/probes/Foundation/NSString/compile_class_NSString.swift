// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_class_NSString(_ r: Recorder) {
    let type: NSString.Type = NSString.self
    _ = type
    r.record("compiled", true)
}
