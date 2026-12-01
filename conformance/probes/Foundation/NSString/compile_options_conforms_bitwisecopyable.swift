// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_options_conforms_bitwisecopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSString.CompareOptions.self))
}
