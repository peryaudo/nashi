// SPDX-License-Identifier: Apache-2.0
// native keeps a NaN payload.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_native_nan_payload(_ r: Recorder) {
    r.record("bits", CGFloat(nan: 7, signaling: false).native.bitPattern)
}
