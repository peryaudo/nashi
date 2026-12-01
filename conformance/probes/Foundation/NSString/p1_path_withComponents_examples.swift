// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p1_path_withComponents_examples(_ r: Recorder) {
    r.record("absolute", NSString.path(withComponents: ["/", "tmp", "scratch"]))
    r.record("trailing", NSString.path(withComponents: ["tmp", "scratch", ""]))
}
