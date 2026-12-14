// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSExtensionItem_attributedTitle(_ r: Recorder) {
    let _: ReferenceWritableKeyPath<NSExtensionItem, NSAttributedString?> = \NSExtensionItem.attributedTitle
    r.record("compiled", true)
}
