// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProviderWriting(_ r: Recorder) {
    let _: (any NSItemProviderWriting).Type = (any NSItemProviderWriting).self
    r.record("compiled", true)
}
