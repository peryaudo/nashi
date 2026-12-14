// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProviderReading(_ r: Recorder) {
    let _: (any NSItemProviderReading).Type = (any NSItemProviderReading).self
    r.record("compiled", true)
}
