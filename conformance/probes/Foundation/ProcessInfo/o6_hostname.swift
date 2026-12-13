// SPDX-License-Identifier: Apache-2.0
// O6: hostName is non-empty and equals gethostname.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o6_hostname(_ r: Recorder) {
    var buf = [CChar](repeating: 0, count: 256)
    gethostname(&buf, 255)
    let h = String(cString: buf)
    r.record("nonempty", !ProcessInfo.processInfo.hostName.isEmpty)
    r.record("equals_gethostname", ProcessInfo.processInfo.hostName == h)
}
