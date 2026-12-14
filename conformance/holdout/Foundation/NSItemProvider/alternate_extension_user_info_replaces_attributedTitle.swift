// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_extension_user_info_replaces_attributedTitle(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attributedTitle = NSAttributedString(string: "heading")
    item.userInfo = ["k": "v"]
    r.record("after_unrelated_info", item.attributedTitle?.string)
    let donor = NSExtensionItem()
    donor.attributedTitle = NSAttributedString(string: "heading replacement")
    let encoded = donor.userInfo?[NSExtensionItemAttributedTitleKey]
    r.record("donor_has_key", encoded != nil)
    item.userInfo = encoded.map { [NSExtensionItemAttributedTitleKey: $0] }
    r.record("after_keyed_info", item.attributedTitle?.string)
}
