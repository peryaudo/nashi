// SPDX-License-Identifier: Apache-2.0
// B4: two empty Data values bridged: the same object or not.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_b4_two_empty(_ r: Recorder) {
    let a = Data() as NSData
    let b = Data() as NSData
    r.record("identical", a === b)
}
