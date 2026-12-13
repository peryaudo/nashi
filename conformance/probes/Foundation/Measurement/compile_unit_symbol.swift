// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unit_symbol(_ r: Recorder) {
    let path: KeyPath<Unit, String> = \Unit.symbol
    r.record("writable", path is WritableKeyPath<Unit, String>)
}
