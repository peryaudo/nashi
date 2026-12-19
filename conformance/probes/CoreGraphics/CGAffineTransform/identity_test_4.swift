// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_identity_test_4(_ r: Recorder) {
    r.record("identity", CGAffineTransform(rotationAngle: 2 * .pi).isIdentity)
}
