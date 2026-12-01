// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_x3_chain_other(_ r: Recorder) {
    let codes: [Int] = [7, 8, 9, 10]
    var current: NSError? = nil
    for code in codes.reversed() {
        let info: [String: Any]? = current.map { [NSUnderlyingErrorKey: $0] }
        current = NSError(domain: "probe.NSError.x3_chain_other", code: code, userInfo: info)
    }
    var level = 0
    var node = current
    while let n = node {
        let list = n.underlyingErrors
        r.record("level_\(level)", [n.code, list.count])
        node = list.first.map { $0 as NSError }
        level += 1
    }
}
