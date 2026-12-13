// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSException as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSException_other(_ r: Recorder) {
    let type: Any.Type = NSException.self
    r.record("isType", type == type)
}
