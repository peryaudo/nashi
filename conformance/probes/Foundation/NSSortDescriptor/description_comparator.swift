// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_description_comparator(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "age", ascending: true, comparator: { ($0 as! NSNumber).compare($1 as! NSNumber) })
    func removeAddresses(_ text: String) -> String {
        text.replacingOccurrences(of: "0x[0-9a-fA-F]+", with: "<address>", options: .regularExpression)
    }
    r.record("description", removeAddresses(descriptor.description))
    r.record("debug_description", removeAddresses(descriptor.debugDescription))
    r.record("string_describing", removeAddresses(String(describing: descriptor)))
}
