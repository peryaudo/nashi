// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_bridge_to_object_description_nonempty_value(_ r: Recorder) {
    let item = URLQueryItem(name: "a", value: "b")
    let o = item as NSURLQueryItem
    let masked = o.description.replacingOccurrences(of: "0x[0-9a-fA-F]+", with: "<addr>", options: .regularExpression)
    r.record("description", masked)
}
