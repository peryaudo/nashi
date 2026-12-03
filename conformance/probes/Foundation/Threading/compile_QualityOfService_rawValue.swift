// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QualityOfService_rawValue(_ r: Recorder) {
    let path: KeyPath<QualityOfService, Int> = \QualityOfService.rawValue
    _ = path
    r.record("compiled", true)
}
