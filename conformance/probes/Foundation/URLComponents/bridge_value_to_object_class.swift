// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_bridge_value_to_object_class(_ r: Recorder) {
    let c = URLComponents(string: "https://u:p@example.com:8443/a?q=1#f")!
    let o = c as NSURLComponents
    r.record("className", NSStringFromClass(type(of: o)))
    r.record("isExactlyNSURLComponents", type(of: o) == NSURLComponents.self)
}
