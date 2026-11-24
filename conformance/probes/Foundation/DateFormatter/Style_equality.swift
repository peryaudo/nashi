// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Style_equality(_ r: Recorder) {
    let a = DateFormatter.Style.medium
    let b = DateFormatter.Style.medium
    let c = DateFormatter.Style.long
    r.record("sameCase", a == b)
    r.record("otherCase", a == c)
    r.record("notEqual", a != c)
}
