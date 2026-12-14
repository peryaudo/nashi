// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_direct_key_before_read_attributedTitle(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attributedTitle = NSAttributedString(string: "t")
    item.userInfo = ["k": "v"]
    item.userInfo = [NSExtensionItemAttributedTitleKey: NSAttributedString(string: "t")]
    r.record("key_stores_attributed_string", item.userInfo?[NSExtensionItemAttributedTitleKey] is NSAttributedString)
}
