// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_init(_ r: Recorder) {
    let _: () -> NSItemProvider = NSItemProvider.init
    r.record("compiled", true)
}
