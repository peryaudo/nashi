// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p10_path_withComponents_separator_in_component(_ r: Recorder) {
    let parts: [String] = ["a/", "b"]
    r.record("path", NSString.path(withComponents: parts))
}
