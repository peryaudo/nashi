// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_NSCondition_name(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NSCondition, String?> = \NSCondition.name
    _ = path
    r.record("compiled", true)
}
