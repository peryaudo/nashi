// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p10_path_withComponents_root_inside(_ r: Recorder) {
    let parts: [String] = ["a", "/", "b"]
    r.record("path", NSString.path(withComponents: parts))
}
