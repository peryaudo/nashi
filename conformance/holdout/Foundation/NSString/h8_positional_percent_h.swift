// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h8_positional_percent_h(_ r: Recorder) {
    let result = NSString.localizedStringWithFormat("%%%3$@ %1$@ %2$@%%", "k", "l", "m")
    r.record("result", result as String)
}
