// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_available_identifiers_many_reads(_ r: Recorder) {
    var swiftOrders: [[String]] = []
    var nsOrders: [[String]] = []
    for _ in 0..<20 {
        swiftOrders.append(Locale.availableIdentifiers)
        nsOrders.append(NSLocale.availableLocaleIdentifiers)
    }
    // Only whether the reads go beyond two orders: the exact number of orders may vary by launch.
    r.record("swift_more_than_two_orders", Set(swiftOrders).count > 2)
    r.record("ns_more_than_two_orders", Set(nsOrders).count > 2)
}
