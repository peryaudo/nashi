// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_extension_copies_attributedTitle(_ r: Recorder) {
    let item = NSExtensionItem()
    let source = NSMutableAttributedString(string: "before")
    item.attributedTitle = source
    r.record("same", item.attributedTitle === source)
    r.record("assigned", item.attributedTitle?.string)
    source.mutableString.setString("after")
    r.record("after_mutation", item.attributedTitle?.string)
}
