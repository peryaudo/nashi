// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_qualityOfService(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Operation, QualityOfService> = \Operation.qualityOfService
    _ = path
    r.record("compiled", true)
}
