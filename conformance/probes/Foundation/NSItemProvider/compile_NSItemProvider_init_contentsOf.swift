// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_init_contentsOf(_ r: Recorder) {
    let _: (URL?) -> NSItemProvider? = NSItemProvider.init(contentsOf:)
    r.record("compiled", true)
}
