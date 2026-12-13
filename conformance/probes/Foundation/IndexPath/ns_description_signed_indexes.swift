// SPDX-License-Identifier: Apache-2.0
// Unspecified (U41): description of NSIndexPath with negative and extreme indexes.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_description_signed_indexes(_ r: Recorder) {
    func normalize(_ s: String) -> String {
        s.split(separator: " ", omittingEmptySubsequences: false)
            .map { $0.hasPrefix("0x") ? "<addr>>" : String($0) }
            .joined(separator: " ")
    }
    let objs: [NSIndexPath] = [NSIndexPath(index: -1), NSIndexPath(indexes: [Int.min, Int.max], length: 2)]
    r.record("description", objs.map { normalize($0.description) })
    r.record("debugDescription", objs.map { normalize($0.debugDescription) })
}
