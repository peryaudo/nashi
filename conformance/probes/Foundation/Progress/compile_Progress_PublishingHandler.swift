// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_compile_Progress_PublishingHandler(_ r: Recorder) {
    let f: Progress.PublishingHandler = { _ in nil }; _ = f
    r.record("compiled", true)
}
