// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p1_path_withComponents_empty_last_h(_ r: Recorder) {
    let parts: [String] = ["usr", "lib", ""]
    r.record("path", NSString.path(withComponents: parts))
}
