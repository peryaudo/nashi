// SPDX-License-Identifier: Apache-2.0
// Compile probe of supportsContinuationStreams: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_supportsContinuationStreams(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, Bool> = \NSUserActivity.supportsContinuationStreams
    _ = f
    r.record("compiled", true)
}
