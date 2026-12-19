// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_default_initializer_identity(_ r: Recorder) {
    r.record("identity", CGAffineTransform().isIdentity)
}
