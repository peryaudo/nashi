// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProviderRepresentationVisibility_ownProcess(_ r: Recorder) {
    _ = NSItemProviderRepresentationVisibility.ownProcess
    r.record("compiled", true)
}
