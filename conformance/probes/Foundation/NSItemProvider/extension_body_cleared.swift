// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_body_cleared(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attributedContentText = NSAttributedString(string: "body")
    item.attributedContentText = nil
    r.record("body", item.attributedContentText?.string)
}
