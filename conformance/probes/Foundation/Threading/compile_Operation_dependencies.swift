// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_dependencies(_ r: Recorder) {
    let path: KeyPath<Operation, [Operation]> = \Operation.dependencies
    _ = path
    r.record("compiled", true)
}
