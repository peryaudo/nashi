// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.numberOfCaptureGroups.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_numberOfCaptureGroups(_ r: Recorder) {
    let path: KeyPath<NSRegularExpression, Int> = \NSRegularExpression.numberOfCaptureGroups
    _ = path
    r.record("compiled", true)
}
