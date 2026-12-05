// SPDX-License-Identifier: Apache-2.0
// Self-check of the Linux probe runner: the locale and time zone a probe sees by default.
import Foundation
import ProbeKit

func probe_ProbeKitSelfTest_Host_environment(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("timezone", TimeZone.current.identifier)
}
