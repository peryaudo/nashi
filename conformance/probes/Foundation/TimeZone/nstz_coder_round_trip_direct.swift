// SPDX-License-Identifier: Apache-2.0
// U32: encode(with:) and init(coder:) called directly.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_coder_round_trip_direct(_ r: Recorder) {
    let zone = NSTimeZone(name: "Europe/London")!
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    zone.encode(with: archiver)
    archiver.finishEncoding()
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
    unarchiver.requiresSecureCoding = false
    let back = NSTimeZone(coder: unarchiver)
    r.record("name", back?.name)
}
