// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_extension_copies_attributedContentText(_ r: Recorder) {
    let item = NSExtensionItem()
    let source = NSMutableAttributedString(string: "before")
    item.attributedContentText = source
    r.record("same", item.attributedContentText === source)
    r.record("assigned", item.attributedContentText?.string)
    source.mutableString.setString("after")
    r.record("after_mutation", item.attributedContentText?.string)
}
