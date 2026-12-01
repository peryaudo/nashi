// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x4_split_and_join(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let p = ns("/usr/local/bin")
    let pieces = p.components(separatedBy: "/")
    r.record("components", pieces)
    r.record("joined_components", NSString.path(withComponents: pieces))
    r.record("pathComponents", p.pathComponents)
    r.record("joined_pathComponents", NSString.path(withComponents: p.pathComponents))
}
