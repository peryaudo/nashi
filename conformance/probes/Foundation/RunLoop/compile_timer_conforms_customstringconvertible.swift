// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_timer_conforms_customstringconvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(Timer.self))
}
