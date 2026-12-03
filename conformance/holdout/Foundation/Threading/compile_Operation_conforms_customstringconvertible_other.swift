// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Operation_conforms_customstringconvertible_other(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_ value: T) -> Bool { true }
    r.record("conforms", require(Operation()))
}
