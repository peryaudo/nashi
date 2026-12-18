// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_NSSwappedDouble_conforms_sendablemetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_: T.Type) {}
    require(NSSwappedDouble.self)
    r.record("compiled", true)
}
