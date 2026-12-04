// SPDX-License-Identifier: Apache-2.0
// C8: whether two NSDictionary() made one after the other are the same object.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_c8_empty_identity(_ r: Recorder) {
    let a = NSDictionary()
    let b = NSDictionary()
    r.record("identical", a === b)
}
