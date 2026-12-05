// SPDX-License-Identifier: Apache-2.0
// C9: the literal [] as NSArray: the count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_c9_literal_empty(_ r: Recorder) {
    let a = [] as NSArray
    r.record("count", a.count)
}
