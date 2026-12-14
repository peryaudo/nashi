// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_empty_attachments(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attachments = [NSItemProvider()]
    item.attachments = []
    r.record("count", item.attachments?.count)
}
