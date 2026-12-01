// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p10_path_withComponents_empty_first(_ r: Recorder) {
    let parts: [String] = ["", "a"]
    r.record("path", NSString.path(withComponents: parts))
}
