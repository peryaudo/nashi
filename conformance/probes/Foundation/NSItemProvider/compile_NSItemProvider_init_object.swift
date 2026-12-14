// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_init_object(_ r: Recorder) {
    let _: (any NSItemProviderWriting) -> NSItemProvider = NSItemProvider.init(object:)
    r.record("compiled", true)
}
