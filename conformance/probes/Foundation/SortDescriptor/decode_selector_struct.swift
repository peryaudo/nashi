// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct Row {
    var key: Int = 0
}

func probe_Foundation_SortDescriptor_decode_selector_struct(_ r: Recorder) {
    let payloads = [
        ("with_key", #"{"comparison":{"rawValue":0},"keyString":"key","order":true}"#),
        ("without_key", #"{"comparison":{"rawValue":0},"order":true}"#)
    ]
    for (label, payload) in payloads {
        do {
            _ = try JSONDecoder().decode(SortDescriptor<Row>.self, from: Data(payload.utf8))
            r.record(label, "accepted")
        } catch DecodingError.dataCorrupted {
            r.record(label, "dataCorrupted")
        } catch DecodingError.typeMismatch {
            r.record(label, "typeMismatch")
        } catch DecodingError.keyNotFound {
            r.record(label, "keyNotFound")
        } catch DecodingError.valueNotFound {
            r.record(label, "valueNotFound")
        } catch {
            r.record(label, "other error")
        }
    }
}
