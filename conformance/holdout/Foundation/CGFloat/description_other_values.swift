// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_other_values(_ r: Recorder) {
    r.record("2.5", CGFloat(2.5).description)
    r.record("-3", CGFloat(-3).description)
    r.record("1e-7", CGFloat(1e-7).description)
    r.record("123456.789", CGFloat(123456.789).description)
}
