// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class NSNumberProbeBoxV19: NSObject {}

func probe_Foundation_NSNumber_v19_getValue_nonretained_object(_ r: Recorder) {
    let object = NSNumberProbeBoxV19()
    withExtendedLifetime(object) {
        let v = NSValue(nonretainedObject: object)
        let expected = UnsafeRawPointer(Unmanaged.passUnretained(object).toOpaque())
        var plain: UnsafeRawPointer? = nil
        withUnsafeMutableBytes(of: &plain) { v.getValue($0.baseAddress!) }
        var sized: UnsafeRawPointer? = nil
        withUnsafeMutableBytes(of: &sized) { v.getValue($0.baseAddress!, size: $0.count) }
        r.record("same", plain == expected)
        r.record("sameAsSized", plain == sized)
    }
}
