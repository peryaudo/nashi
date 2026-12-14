// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSExtensionItem_attributedContentText(_ r: Recorder) {
    let _: ReferenceWritableKeyPath<NSExtensionItem, NSAttributedString?> = \NSExtensionItem.attributedContentText
    r.record("compiled", true)
}
