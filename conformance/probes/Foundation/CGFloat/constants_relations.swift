// SPDX-License-Identifier: Apache-2.0
// The constants against each other.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_constants_relations(_ r: Recorder) {
    r.record("greatestNextUpIsInfinity", CGFloat.greatestFiniteMagnitude.nextUp == .infinity)
    r.record("leastNormalIsNormal", CGFloat.leastNormalMagnitude.isNormal)
    r.record("leastNormalPrevIsSubnormal", CGFloat.leastNormalMagnitude.nextDown.isSubnormal)
    r.record("leastNonzeroIsUlpOfZero", CGFloat.leastNonzeroMagnitude == CGFloat(0).ulp)
    r.record("piRoundedDown", CGFloat.pi < CGFloat(Double.pi).nextUp)
}
