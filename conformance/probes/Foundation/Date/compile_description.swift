// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_description(_ r: Recorder) {
    let path: KeyPath<Date, String> = \Date.description
    r.record("writable", path is WritableKeyPath<Date, String>)
}
