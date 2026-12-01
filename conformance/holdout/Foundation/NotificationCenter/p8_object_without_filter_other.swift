// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p8_object_without_filter_other(_ r: Recorder) {
    struct Payload {
        let field: Int
    }
    final class Log: @unchecked Sendable {
        var objects: [Any?] = []
    }
    let log = Log()
    let sender = NSMutableDictionary()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p8_object_without_filter_other.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in log.objects.append(note.object) }
    center.post(name: name, object: sender)
    center.post(name: name, object: Payload(field: -3))
    r.record("calls", log.objects.count)
    if log.objects.count == 2 {
        r.record("object_identical", log.objects[0].map { ($0 as AnyObject) === sender } ?? false)
        let payload = log.objects[1] as? Payload
        r.record("struct_cast_back", payload != nil)
        r.record("struct_field", payload?.field ?? -1)
    }
    center.removeObserver(token)
}
