// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_description_empty_name_nil_value(_ r: Recorder) {
    let item = NSURLQueryItem(name: "", value: nil)
    let masked = item.description.replacingOccurrences(of: "0x[0-9a-fA-F]+", with: "<addr>", options: .regularExpression)
    r.record("description", masked)
}
