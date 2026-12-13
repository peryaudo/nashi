// SPDX-License-Identifier: Apache-2.0
// Compile probe of FileHandle as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_FileHandle_other(_ r: Recorder) {
    let type: Any.Type = FileHandle.self
    r.record("isType", type == type)
}
