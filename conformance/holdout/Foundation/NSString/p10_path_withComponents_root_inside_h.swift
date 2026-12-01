// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p10_path_withComponents_root_inside_h(_ r: Recorder) {
    let parts: [String] = ["x", "/", "y"]
    r.record("path", NSString.path(withComponents: parts))
}
