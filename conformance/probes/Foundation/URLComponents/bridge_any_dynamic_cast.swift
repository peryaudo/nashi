// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_bridge_any_dynamic_cast(_ r: Recorder) {
    let c = URLComponents(string: "https://example.com/p")!
    let any: Any = c
    let o = any as? NSURLComponents
    r.record("castToObject", o != nil)
    let anyObject: Any = c as NSURLComponents
    let v = anyObject as? URLComponents
    r.record("castToValue", v != nil)
    r.record("string", v?.string)
}
