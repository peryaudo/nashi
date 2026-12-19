// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_identity_test_0(_ r: Recorder) {
    r.record("identity", CGAffineTransform.identity.isIdentity)
}
