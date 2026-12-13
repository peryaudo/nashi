// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFilePresenter: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSFilePresenter(_ r: Recorder) {
    func check<T: NSFilePresenter>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
