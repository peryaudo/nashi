// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_NSSwappedFloat_conforms_sendablemetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_: T.Type) {}
    require(NSSwappedFloat.self)
    r.record("compiled", true)
}
