// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p10_path_withComponents_empty_first_h(_ r: Recorder) {
    let parts: [String] = ["", "x"]
    r.record("path", NSString.path(withComponents: parts))
}
