// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSExtensionItem_NSCoding(_ r: Recorder) {
    func require<T: NSCoding>(_: T.Type) {}
    require(NSExtensionItem.self)
    r.record("compiled", true)
}
