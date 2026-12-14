// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSSortDescriptor_conforms_customdebugstringconvertible(_ r: Recorder) {
    func accepts<T: CustomDebugStringConvertible>(_: T.Type) {}
    accepts(NSSortDescriptor.self)
    r.record("compiled", true)
}
