// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

private final class ReleaseCount {
    var released = 0
}

func probe_CoreGraphics_LayersAndConsumers_callbacks_without_writer_held(_ r: Recorder) {
    let releases = ReleaseCount()
    let info = Unmanaged.passRetained(releases).toOpaque()
    var releasing = CGDataConsumerCallbacks(putBytes: nil, releaseConsumer: { info in
        Unmanaged<ReleaseCount>.fromOpaque(info!).takeUnretainedValue().released += 1
    })
    var empty = CGDataConsumerCallbacks(putBytes: nil, releaseConsumer: nil)
    // The consumers are retained for good: this probe observes their creation only.
    func hold(_ name: String, _ consumer: CGDataConsumer?) {
        r.record(name, consumer != nil)
        if let consumer {
            _ = Unmanaged.passRetained(consumer)
        }
    }
    hold("withReleaseCreated", CGDataConsumer(info: info, cbks: &releasing))
    hold("withoutReleaseCreated", CGDataConsumer(info: info, cbks: &empty))
    r.record("releasedWhileHeld", releases.released)
}
