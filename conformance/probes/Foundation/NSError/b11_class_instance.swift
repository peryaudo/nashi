// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_b11_class_instance_C: Error {
    let x: Int
    init(x: Int) { self.x = x }
}

func probe_Foundation_NSError_b11_class_instance(_ r: Recorder) {
    let c = PE_b11_class_instance_C(x: 1)
    let back = (((c as any Error) as NSError) as any Error) as? PE_b11_class_instance_C
    r.record("succeeds", back != nil)
    r.record("identical", back === c)
}
