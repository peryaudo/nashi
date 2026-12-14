// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_defaults(_ r: Recorder) {
    let item = NSExtensionItem()
    r.record("attachments", item.attachments?.count)
    r.record("title", item.attributedTitle?.string)
    r.record("body", item.attributedContentText?.string)
    r.record("info", item.userInfo?.count)
}
