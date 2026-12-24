// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_domain_setting_enum_values(_ r: Recorder) {
    typealias S = AVAudioSession
    r.record("port_override", [S.PortOverride.none, .speaker].map { Int($0.rawValue) })
    r.record("io_type", [S.IOType.notSpecified, .aggregated].map { Int($0.rawValue) })
    r.record("prompt_style", [S.PromptStyle.none, .short, .normal].map { Int($0.rawValue) })
    r.record("record_permission", [S.RecordPermission.undetermined, .denied, .granted].map { Int($0.rawValue) })
    r.record("rendering_mode", [S.RenderingMode.notApplicable, .monoStereo, .surround, .spatialAudio, .dolbyAudio, .dolbyAtmos].map { $0.rawValue })
    r.record("route_selection", [S.RouteSelection.none, .local, .external].map { $0.rawValue })
    r.record("sharing_policy", [S.RouteSharingPolicy.default, .longFormAudio, .independent, .longFormVideo].map { Int($0.rawValue) })
    r.record("long_form_alias", Int(S.RouteSharingPolicy.longForm.rawValue))
    r.record("stereo_orientation", [S.StereoOrientation.none, .portrait, .portraitUpsideDown, .landscapeLeft, .landscapeRight].map { $0.rawValue })
    r.record("injection_mode", [S.MicrophoneInjectionMode.none, .spokenAudio].map { $0.rawValue })
}
