// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h7_three_objects_h(_ r: Recorder) {
    let result = NSString.localizedStringWithFormat("[%@|%@|%@]", "one", NSString(string: "two"), "")
    r.record("result", result as String)
}
