// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_description_nonempty_value(_ r: Recorder) {
    let item = NSURLQueryItem(name: "a", value: "b")
    let masked = item.description.replacingOccurrences(of: "0x[0-9a-fA-F]+", with: "<addr>", options: .regularExpression)
    r.record("description", masked)
}
