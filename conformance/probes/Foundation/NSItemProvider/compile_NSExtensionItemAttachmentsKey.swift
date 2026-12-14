// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSExtensionItemAttachmentsKey(_ r: Recorder) {
    _ = NSExtensionItemAttachmentsKey
    r.record("compiled", true)
}
