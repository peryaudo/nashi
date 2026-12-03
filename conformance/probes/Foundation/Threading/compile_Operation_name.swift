// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_name(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<Operation, String?> = \Operation.name
    _ = path
    r.record("compiled", true)
}
