// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_conforms_cvararg(_ r: Recorder) {
    func require<T: CVarArg>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(RunLoop.self))
}
