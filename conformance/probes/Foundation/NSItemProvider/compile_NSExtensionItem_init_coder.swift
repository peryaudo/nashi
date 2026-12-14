// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSExtensionItem_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> NSExtensionItem? = NSExtensionItem.init(coder:)
    r.record("compiled", true)
}
