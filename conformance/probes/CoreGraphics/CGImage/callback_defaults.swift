// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_callback_defaults(_ r: Recorder) {
    let a = CGDataProviderSequentialCallbacks()
    let b = CGDataProviderDirectCallbacks()
    r.record("versions", [a.version, b.version])
    r.record("sequentialNil", [a.getBytes == nil, a.skipForward == nil, a.rewind == nil, a.releaseInfo == nil])
    r.record("directNil", [b.getBytePointer == nil, b.releaseBytePointer == nil, b.getBytesAtPosition == nil, b.releaseInfo == nil])
}
