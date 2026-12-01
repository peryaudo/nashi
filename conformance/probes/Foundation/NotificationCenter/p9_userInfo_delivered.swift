// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p9_userInfo_delivered(_ r: Recorder) {
    struct Payload {
        let field: Int
    }
    final class Log: @unchecked Sendable {
        var infos: [[AnyHashable: Any]?] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p9_userInfo_delivered.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in log.infos.append(note.userInfo) }
    let info: [AnyHashable: Any] = ["s": 1, 2: "two", "p": Payload(field: 5), "a": [1, 2, 3]]
    center.post(name: name, object: nil, userInfo: info)
    r.record("calls", log.infos.count)
    if let received = log.infos.first ?? nil {
        r.record("count", received.count)
        r.record("s_is_Int", received["s"] is Int)
        r.record("s", received["s"] as? Int ?? -1)
        r.record("int_key_is_String", received[2] is String)
        r.record("int_key", received[2] as? String ?? "<none>")
        r.record("p_is_Payload", received["p"] is Payload)
        r.record("p_field", (received["p"] as? Payload)?.field ?? -1)
        r.record("a_is_Int_array", received["a"] is [Int])
        r.record("a", received["a"] as? [Int] ?? [])
    } else {
        r.record("received_nil", true)
    }
    center.removeObserver(token)
}
