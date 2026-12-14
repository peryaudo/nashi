// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_description_selector(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "name", ascending: true, selector: NSSelectorFromString("localizedStandardCompare:"))
    func removeAddresses(_ text: String) -> String {
        text.replacingOccurrences(of: "0x[0-9a-fA-F]+", with: "<address>", options: .regularExpression)
    }
    r.record("description", removeAddresses(descriptor.description))
    r.record("debug_description", removeAddresses(descriptor.debugDescription))
    r.record("string_describing", removeAddresses(String(describing: descriptor)))
}
