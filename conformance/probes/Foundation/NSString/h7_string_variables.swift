// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h7_string_variables(_ r: Recorder) {
    let first: String = "tea"
    let second: String = "milk"
    let result = NSString.localizedStringWithFormat("%@ with %@", first, second)
    r.record("result", result as String)
}
