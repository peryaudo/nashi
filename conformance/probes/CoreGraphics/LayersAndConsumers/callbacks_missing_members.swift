// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

private final class ReleaseCount {
    var released = 0
}

func probe_CoreGraphics_LayersAndConsumers_callbacks_missing_members(_ r: Recorder) {
    let releases = ReleaseCount()
    let info = Unmanaged.passUnretained(releases).toOpaque()
    var silent = CGDataConsumerCallbacks(putBytes: nil, releaseConsumer: { info in
        Unmanaged<ReleaseCount>.fromOpaque(info!).takeUnretainedValue().released += 1
    })
    autoreleasepool {
        let consumer = CGDataConsumer(info: info, cbks: &silent)
        r.record("nilPutBytesCreated", consumer != nil)
        r.record("releasedWhileHeld", releases.released)
    }
    r.record("releasedAfter", releases.released)
    withExtendedLifetime(releases) {}
}
