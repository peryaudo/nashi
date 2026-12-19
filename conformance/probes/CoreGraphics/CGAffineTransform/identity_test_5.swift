// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_identity_test_5(_ r: Recorder) {
    r.record("identity", CGAffineTransform(scaleX: 3, y: 3).concatenating(CGAffineTransform(scaleX: 3, y: 3).inverted()).isIdentity)
}
