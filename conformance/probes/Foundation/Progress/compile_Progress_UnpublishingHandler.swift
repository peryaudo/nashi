// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_UnpublishingHandler(_ r: Recorder) {
    let f: Progress.UnpublishingHandler = {}; _ = f
    r.record("compiled", true)
}
