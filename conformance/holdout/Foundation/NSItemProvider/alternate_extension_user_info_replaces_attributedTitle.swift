// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_extension_user_info_replaces_attributedTitle(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attributedTitle = NSAttributedString(string: "heading")
    item.userInfo = ["k": "v"]
    r.record("after_unrelated_info", item.attributedTitle?.string)
    item.userInfo = [NSExtensionItemAttributedTitleKey: NSAttributedString(string: "heading")]
    r.record("after_keyed_info", item.attributedTitle?.string)
}
