// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_component_raw_values(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let cases: [(String, CGComponent)] = [("unknown", CGComponent.unknown), ("integer8Bit", CGComponent.integer8Bit), ("integer10Bit", CGComponent.integer10Bit), ("integer16Bit", CGComponent.integer16Bit), ("integer32Bit", CGComponent.integer32Bit), ("float16Bit", CGComponent.float16Bit), ("float32Bit", CGComponent.float32Bit)]
        for (name, value) in cases {
            r.record(name, Int(value.rawValue))
        }
        r.record("fromRaw", (0...7).map { raw -> String? in
            guard let value = CGComponent(rawValue: UInt32(raw)) else { return nil }
            return cases.first { $0.1 == value }?.0 ?? "other"
        })
    }
}
