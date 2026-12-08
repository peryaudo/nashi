// SPDX-License-Identifier: Apache-2.0
// Where description switches from plain digits to an exponent.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_large_integers(_ r: Recorder) {
    r.record("1e15", CGFloat(1e15).description)
    r.record("1e16", CGFloat(1e16).description)
    r.record("2pow53", CGFloat(9_007_199_254_740_992).description)
    r.record("intMax", CGFloat(Int.max).description)
    r.record("1e-4", CGFloat(0.0001).description)
    r.record("1e-5", CGFloat(0.00001).description)
}
