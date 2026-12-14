// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSExtensionItem_Hashable(_ r: Recorder) {
    func require<T: Hashable>(_: T.Type) {}
    require(NSExtensionItem.self)
    r.record("compiled", true)
}
