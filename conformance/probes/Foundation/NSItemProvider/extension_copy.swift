// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_copy(_ r: Recorder) {
    let item = NSExtensionItem()
    let provider = NSItemProvider()
    item.attachments = [provider]
    let copy = item.copy() as! NSExtensionItem
    r.record("same_item", copy === item)
    r.record("same_provider", copy.attachments?.first === provider)
}
