// SPDX-License-Identifier: Apache-2.0
// Compile probe of AsyncUnicodeScalarSequence: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_AsyncUnicodeScalarSequence(_ r: Recorder) {
    let type: Any.Type = AsyncUnicodeScalarSequence<AsyncStream<UInt8>>.self
    _ = type
    r.record("compiled", true)
}
