// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p4_dot_components_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["x/./y/.", "../x/..", "./", "../", "..."]
    r.record("pathComponents", texts.map { ns($0).pathComponents })
    r.record("lastPathComponent", texts.map { ns($0).lastPathComponent })
    r.record("pathExtension", texts.map { ns($0).pathExtension })
    r.record("deletingLastPathComponent", texts.map { ns($0).deletingLastPathComponent })
}
