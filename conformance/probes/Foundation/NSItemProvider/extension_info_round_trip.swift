// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_info_round_trip(_ r: Recorder) {
    let item = NSExtensionItem()
    item.userInfo = ["k": "value"]
    r.record("value", item.userInfo?["k"] as? String)
    item.userInfo = nil
    r.record("after_clearing", item.userInfo?.count)
}
