// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_options_literal(_ r: Recorder) {
    let v: NSString.CompareOptions = NSString.CompareOptions.literal
    _ = v
    r.record("compiled", true)
}
