// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_property_updates_info_attributedContentText(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attributedContentText = NSAttributedString(string: "c")
    r.record("dictionary_count", item.userInfo?.count)
    r.record("contains_key", item.userInfo?[NSExtensionItemAttributedContentTextKey] != nil)
}
