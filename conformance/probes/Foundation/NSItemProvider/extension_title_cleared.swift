// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_title_cleared(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attributedTitle = NSAttributedString(string: "title")
    item.attributedTitle = nil
    r.record("title", item.attributedTitle?.string)
}
