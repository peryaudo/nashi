// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_user_info_replaces_attachments(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attachments = [NSItemProvider()]
    item.userInfo = ["k": "v"]
    r.record("after_unrelated_info", item.attachments?.count)
    item.userInfo = [NSExtensionItemAttachmentsKey: [NSItemProvider()]]
    r.record("after_keyed_info", item.attachments?.count)
}
