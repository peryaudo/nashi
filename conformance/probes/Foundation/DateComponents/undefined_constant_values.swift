// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_undefined_constant_values(_ r: Recorder) {
    r.record("undefined", NSDateComponentUndefined)
    r.record("undefinedIsIntMax", NSDateComponentUndefined == Int.max)
    r.record("old", NSUndefinedDateComponent)
    r.record("oldEqualsNew", NSUndefinedDateComponent == NSDateComponentUndefined)
}
