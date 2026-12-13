// SPDX-License-Identifier: Apache-2.0
// Compile probe of UndoManager: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UndoManager(_ r: Recorder) {
    let type: AnyObject.Type = UndoManager.self
    _ = type
    r.record("compiled", true)
}
