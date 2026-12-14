// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_extension_user_info_replaces_attributedContentText(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attributedContentText = NSAttributedString(string: "body")
    item.userInfo = ["k": "v"]
    r.record("after_unrelated_info", item.attributedContentText?.string)
    item.userInfo = [NSExtensionItemAttributedContentTextKey: NSAttributedString(string: "body")]
    r.record("after_keyed_info", item.attributedContentText?.string)
}
