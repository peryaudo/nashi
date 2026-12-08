// SPDX-License-Identifier: Apache-2.0
// The description of negative zero.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_negative_zero(_ r: Recorder) {
    r.record("description", CGFloat(-0.0).description)
    r.record("zero", CGFloat(0).description)
}
