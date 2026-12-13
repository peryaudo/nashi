// SPDX-License-Identifier: Apache-2.0
// G1: the getter takes get<Key>, <key>, is<Key>, _<key> in this order.
import Foundation
import ProbeKit

private final class AllFour: NSObject {
    @objc func getK() -> Int { 1 }
    @objc func k() -> Int { 2 }
    @objc func isK() -> Int { 3 }
    @objc func _k() -> Int { 4 }
}
private final class NoGet: NSObject {
    @objc func k() -> Int { 2 }
    @objc func isK() -> Int { 3 }
    @objc func _k() -> Int { 4 }
}
private final class IsAndUnderscore: NSObject {
    @objc func isK() -> Int { 3 }
    @objc func _k() -> Int { 4 }
}
private final class UnderscoreOnly: NSObject {
    @objc func _k() -> Int { 4 }
}

func probe_Foundation_KVC_g9_accessor_order(_ r: Recorder) {
    r.record("all_four", AllFour().value(forKey: "k") as? Int)
    r.record("without_get", NoGet().value(forKey: "k") as? Int)
    r.record("is_and_underscore", IsAndUnderscore().value(forKey: "k") as? Int)
    r.record("underscore_only", UnderscoreOnly().value(forKey: "k") as? Int)
}
