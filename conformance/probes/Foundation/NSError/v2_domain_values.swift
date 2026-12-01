// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_v2_domain_values(_ r: Recorder) {
    r.record("NSCocoaErrorDomain", NSCocoaErrorDomain)
    r.record("NSPOSIXErrorDomain", NSPOSIXErrorDomain)
    r.record("NSOSStatusErrorDomain", NSOSStatusErrorDomain)
    r.record("NSMachErrorDomain", NSMachErrorDomain)
}
