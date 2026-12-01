// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p10_path_withComponents_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let lists: [[String]] = [["/", "usr", "lib", "x"], ["x", "y", "z"], ["x", "", ""], ["", ""], ["", "x", ""], ["x", "//", "y"], ["//"], ["x//", "/y"]]
    r.record("paths", lists.map { NSString.path(withComponents: $0) })
    r.record("round_trip", lists.prefix(2).map { ns(NSString.path(withComponents: $0)).pathComponents == $0 })
}
