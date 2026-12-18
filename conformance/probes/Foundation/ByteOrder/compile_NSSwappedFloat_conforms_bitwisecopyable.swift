// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_compile_NSSwappedFloat_conforms_bitwisecopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_: T.Type) {}
    require(NSSwappedFloat.self)
    r.record("compiled", true)
}
