// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_completionBlock(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Operation, (@Sendable () -> Void)?> = \Operation.completionBlock
    _ = path
    r.record("compiled", true)
}
