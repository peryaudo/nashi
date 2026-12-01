// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_options_forcedOrdering(_ r: Recorder) {
    let v: NSString.CompareOptions = NSString.CompareOptions.forcedOrdering
    _ = v
    r.record("compiled", true)
}
