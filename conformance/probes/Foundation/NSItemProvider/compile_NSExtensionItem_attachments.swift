// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSExtensionItem_attachments(_ r: Recorder) {
    let _: ReferenceWritableKeyPath<NSExtensionItem, [NSItemProvider]?> = \NSExtensionItem.attachments
    r.record("compiled", true)
}
