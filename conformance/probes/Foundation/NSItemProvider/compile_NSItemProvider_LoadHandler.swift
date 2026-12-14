// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_LoadHandler(_ r: Recorder) {
    let _: NSItemProvider.LoadHandler.Type = NSItemProvider.LoadHandler.self
    r.record("compiled", true)
}
