// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_conforms_hashable(_ r: Recorder) {
    func accepts<T: Hashable>(_: T.Type) {}
    accepts(NSSortDescriptor.self)
    r.record("compiled", true)
}
