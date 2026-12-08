// SPDX-License-Identifier: Apache-2.0
// The description of the limits of the type.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_extremes(_ r: Recorder) {
    r.record("greatest", CGFloat.greatestFiniteMagnitude.description)
    r.record("leastNormal", CGFloat.leastNormalMagnitude.description)
    r.record("leastNonzero", CGFloat.leastNonzeroMagnitude.description)
    r.record("pi", CGFloat.pi.description)
}
