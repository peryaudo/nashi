// SPDX-License-Identifier: Apache-2.0
// G2: array proxy of another size.
import Foundation
import ProbeKit

private final class Arr: NSObject {
    @objc func countOfRows() -> Int { 2 }
    @objc func objectInRowsAtIndex(_ i: Int) -> Any { "r\(i)" }
}

func probe_Foundation_KVC_g14_array_proxy_other(_ r: Recorder) {
    let v = Arr().value(forKey: "rows")
    let a = v as? NSArray
    r.record("is_array", v is NSArray)
    r.record("count", a?.count)
    r.record("elements", a?.compactMap { $0 as? String })
}
