// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_identity_test_3(_ r: Recorder) {
    r.record("identity", CGAffineTransform(1, 0, .nan, 1, 0, 0).isIdentity)
}
