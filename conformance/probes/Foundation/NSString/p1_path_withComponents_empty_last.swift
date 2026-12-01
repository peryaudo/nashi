// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p1_path_withComponents_empty_last(_ r: Recorder) {
    let parts: [String] = ["tmp", "scratch", ""]
    r.record("path", NSString.path(withComponents: parts))
}
