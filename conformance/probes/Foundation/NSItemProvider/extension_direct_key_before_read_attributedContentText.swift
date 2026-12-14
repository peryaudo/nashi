// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_direct_key_before_read_attributedContentText(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attributedContentText = NSAttributedString(string: "c")
    item.userInfo = ["k": "v"]
    item.userInfo = [NSExtensionItemAttributedContentTextKey: NSAttributedString(string: "c")]
    r.record("key_stores_attributed_string", item.userInfo?[NSExtensionItemAttributedContentTextKey] is NSAttributedString)
}
