// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p10_path_withComponents_two_roots(_ r: Recorder) {
    let parts: [String] = ["/", "/"]
    r.record("path", NSString.path(withComponents: parts))
}
