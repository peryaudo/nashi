// SPDX-License-Identifier: Apache-2.0

// The data consumer that writes to mutable data, declared here because CoreGraphics lies below
// NSMutableData (docs/spec/CoreGraphics/LayersAndConsumers.md).
public import CoreGraphics

public typealias CFMutableData = NSMutableData

/// What a consumer of mutable data holds: the first write replaces the data's bytes and later ones
/// follow it (U13).
private final class DataSink {
    let data: NSMutableData
    var written = false
    init(_ data: NSMutableData) { self.data = data }
}

extension CGDataConsumer {
    public convenience init?(data: CFMutableData) {
        var callbacks = CGDataConsumerCallbacks(putBytes: { info, buffer, count in
            let sink = Unmanaged<DataSink>.fromOpaque(info!).takeUnretainedValue()
            if !sink.written {
                sink.written = true
                sink.data.length = 0
            }
            sink.data.append(buffer, length: count)
            return count
        }, releaseConsumer: { Unmanaged<DataSink>.fromOpaque($0!).release() })
        self.init(info: Unmanaged.passRetained(DataSink(data)).toOpaque(), cbks: &callbacks)
    }
}
