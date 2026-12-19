// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_identity_test_1(_ r: Recorder) {
    r.record("identity", CGAffineTransform(1, -0.0, 0, 1, 0, 0).isIdentity)
}
