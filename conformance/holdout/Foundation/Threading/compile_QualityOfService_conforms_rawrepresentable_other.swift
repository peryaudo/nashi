// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QualityOfService_conforms_rawrepresentable_other(_ r: Recorder) {
    func require<T: RawRepresentable>(_ value: T) -> Bool where T.RawValue == Int { true }
    r.record("conforms", require(QualityOfService.utility))
}
