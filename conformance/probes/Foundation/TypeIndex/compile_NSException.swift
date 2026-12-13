// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSException: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSException(_ r: Recorder) {
    let type: AnyObject.Type = NSException.self
    _ = type
    r.record("compiled", true)
}
