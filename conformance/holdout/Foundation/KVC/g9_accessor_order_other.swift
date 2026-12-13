// SPDX-License-Identifier: Apache-2.0
// G1: accessor order with another key and another pair.
import Foundation
import ProbeKit

private final class Pair: NSObject {
    @objc func q() -> Int { 20 }
    @objc func isQ() -> Int { 30 }
}
private final class Under: NSObject {
    @objc func isQ() -> Int { 30 }
    @objc func _q() -> Int { 40 }
}

func probe_Foundation_KVC_g9_accessor_order_other(_ r: Recorder) {
    r.record("q_pair", Pair().value(forKey: "q") as? Int)
    r.record("q_underscore", Under().value(forKey: "q") as? Int)
}
