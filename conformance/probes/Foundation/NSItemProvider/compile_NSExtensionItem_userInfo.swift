// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSExtensionItem_userInfo(_ r: Recorder) {
    let _: ReferenceWritableKeyPath<NSExtensionItem, [AnyHashable : Any]?> = \NSExtensionItem.userInfo
    r.record("compiled", true)
}
