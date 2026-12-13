// SPDX-License-Identifier: Apache-2.0
// Compile probe of AsyncCharacterSequence: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_AsyncCharacterSequence(_ r: Recorder) {
    let type: Any.Type = AsyncCharacterSequence<AsyncStream<UInt8>>.self
    _ = type
    r.record("compiled", true)
}
