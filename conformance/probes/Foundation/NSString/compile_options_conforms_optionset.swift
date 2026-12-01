// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_options_conforms_optionset(_ r: Recorder) {
    func require<T: OptionSet>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSString.CompareOptions.self))
}
