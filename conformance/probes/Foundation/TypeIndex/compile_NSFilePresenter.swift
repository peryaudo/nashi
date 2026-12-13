// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFilePresenter: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSFilePresenter(_ r: Recorder) {
    let type: Any.Type = (any NSFilePresenter).self
    _ = type
    r.record("compiled", true)
}
