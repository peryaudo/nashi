// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_ActivityOptions_optionset(_ r: Recorder) {
    func require<T: OptionSet>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(ProcessInfo.ActivityOptions.self))
    r.record("compiled", true)
}
