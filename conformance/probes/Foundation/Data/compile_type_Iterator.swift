// SPDX-License-Identifier: Apache-2.0
// Compile probe: Data.Iterator is an iterator of bytes that can be sent.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_type_Iterator(_ r: Recorder) {
    func need<T: IteratorProtocol & Sendable>(_: T.Type) where T.Element == UInt8 {}
    need(Data.Iterator.self)
    let next: (inout Data.Iterator) -> UInt8? = { $0.next() }
    _ = next
    r.record("compiles", true)
}
