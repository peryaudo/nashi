// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_conforms_comparable(_ r: Recorder) {
    func require<T: Comparable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(Measurement<UnitLength>.self))
}
