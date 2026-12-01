// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_class_NSMutableString(_ r: Recorder) {
    let type: NSMutableString.Type = NSMutableString.self
    let base: NSString.Type = type
    _ = base
    r.record("compiled", true)
}
