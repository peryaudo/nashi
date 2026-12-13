// SPDX-License-Identifier: Apache-2.0
// G2: countOf<Key> with objectIn<Key>AtIndex gives an array proxy.
import Foundation
import ProbeKit

private final class Arr: NSObject {
    @objc func countOfItems() -> Int { 3 }
    @objc func objectInItemsAtIndex(_ i: Int) -> Any { (i + 1) * 10 }
}

func probe_Foundation_KVC_g14_array_proxy(_ r: Recorder) {
    let v = Arr().value(forKey: "items")
    r.record("is_array", v is NSArray)
    let a = v as? NSArray
    r.record("count", a?.count)
    r.record("elements", a?.compactMap { $0 as? Int })
}
