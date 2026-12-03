// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_isAsynchronous(_ r: Recorder) {
    let path: KeyPath<Operation, Bool> = \Operation.isAsynchronous
    _ = path
    r.record("compiled", true)
}
