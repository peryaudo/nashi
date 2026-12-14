// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_extension_attachment_order(_ r: Recorder) {
    let item = NSExtensionItem()
    let a = NSItemProvider()
    let b = NSItemProvider(object: "two" as NSString)
    item.attachments = [b, a]
    let originals = [b, a]
    r.record("count", item.attachments?.count)
    r.record("original_identity_by_index", item.attachments.map { zip($0, originals).map { $0.0 === $0.1 } })
}
