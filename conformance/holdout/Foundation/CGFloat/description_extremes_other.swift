// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_extremes_other(_ r: Recorder) {
    r.record("minusGreatest", (-CGFloat.greatestFiniteMagnitude).description)
    r.record("minusLeastNonzero", (-CGFloat.leastNonzeroMagnitude).description)
}
