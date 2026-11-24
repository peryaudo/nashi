// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_timeZone_default_is_current(_ r: Recorder) {
    let f = DateFormatter()
    r.record("isNil", f.timeZone == nil)
    r.record("identifierEqualsCurrent", f.timeZone?.identifier == TimeZone.current.identifier)
}
