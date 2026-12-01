// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_options_caseInsensitive(_ r: Recorder) {
    let v: NSString.CompareOptions = NSString.CompareOptions.caseInsensitive
    _ = v
    r.record("compiled", true)
}
