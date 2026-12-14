// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSExtensionItem(_ r: Recorder) {
    let _: NSExtensionItem.Type = NSExtensionItem.self
    r.record("compiled", true)
}
