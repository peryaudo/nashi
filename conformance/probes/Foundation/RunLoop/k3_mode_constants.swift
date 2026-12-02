// SPDX-License-Identifier: Apache-2.0
// K3: the two initializers of RunLoop.Mode build without unwrapping, `.default` and `.common` are
// accepted for a parameter of type RunLoop.Mode, and a mode declared as a static constant in an
// extension of RunLoop.Mode is accepted the same way and can be run.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

extension RunLoop.Mode {
    fileprivate static let probeK3 = RunLoop.Mode("probe.RunLoop.k3_mode_constants.A")
}

private func name(of mode: RunLoop.Mode) -> String { mode.rawValue }

func probe_Foundation_RunLoop_k3_mode_constants(_ r: Recorder) {
    let plain: RunLoop.Mode = RunLoop.Mode("probe.RunLoop.k3_mode_constants.B")
    let raw: RunLoop.Mode = RunLoop.Mode(rawValue: "probe.RunLoop.k3_mode_constants.B")
    r.record("initializers_equal", plain == raw)
    r.record("default_accepted", name(of: .default) == RunLoop.Mode.default.rawValue)
    r.record("common_accepted", name(of: .common) == RunLoop.Mode.common.rawValue)
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(timer, forMode: .probeK3)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: .probeK3)
    let end = Date().addingTimeInterval(0.5)
    while log.fired == 0 && Date() < end {
        _ = RunLoop.current.run(mode: .probeK3, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("extension_constant_fired", log.fired)
    timer.invalidate()
    keep.invalidate()
}
